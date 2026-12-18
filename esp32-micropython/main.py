# SANAD Smart Wheelchair — ESP32 MicroPython Wi-Fi Server
# Compatible directly with the SANAD Flutter Android App (Wi-Fi Mode).
#
# How to use:
# 1. Upload this file as `main.py` to your ESP32 running MicroPython.
# 2. Power on ESP32 -> it creates Wi-Fi AP:
#       SSID: SANAD-Wheelchair
#       PASS: 12345678
#       IP:   192.168.4.1
# 3. Connect your Android phone to `SANAD-Wheelchair`, open SANAD app ->
#    System tab -> select "Wi-Fi (ESP32)" -> tap "Connect / Test Wi-Fi".

import network
import socket
import json
import time
from machine import Pin, ADC, time_pulse_us

# ================== 1. PIN CONFIGURATION (adjust to your wiring) ==================
# Motor driver pins (e.g., TB6612FNG / L298N / BTS7960 direction pins)
IN1 = Pin(26, Pin.OUT, value=0)
IN2 = Pin(27, Pin.OUT, value=0)
IN3 = Pin(14, Pin.OUT, value=0)
IN4 = Pin(12, Pin.OUT, value=0)

# 3 Ultrasonic sensors (HC-SR04): Front, Left, Right
TRIG_F, ECHO_F = Pin(5, Pin.OUT, value=0), Pin(18, Pin.IN)
TRIG_L, ECHO_L = Pin(19, Pin.OUT, value=0), Pin(21, Pin.IN)
TRIG_R, ECHO_R = Pin(22, Pin.OUT, value=0), Pin(23, Pin.IN)

# Optional Battery Voltage Divider on GPIO 34 (set HAS_BATTERY_SENSOR = True when wired)
HAS_BATTERY_SENSOR = False
BATTERY_ADC_PIN = 34
# Example for 12V battery with R1=30k, R2=10k -> divider ratio = (30+10)/10 = 4.0
VOLTAGE_DIVIDER_RATIO = 4.0
BATTERY_MIN_V = 10.5
BATTERY_MAX_V = 12.6

battery_adc = ADC(Pin(BATTERY_ADC_PIN))
battery_adc.atten(ADC.ATTN_11DB)  # 0..3.3V range

OBSTACLE_STOP_CM = 30
WATCHDOG_MS = 1200  # Auto-stop if no request/heartbeat for 1.2s

current_status = "READY"
last_activity_ms = time.ticks_ms()


# ================== 2. MOTOR CONTROL ==================
def motors_stop():
    global current_status
    IN1.value(0); IN2.value(0); IN3.value(0); IN4.value(0)
    current_status = "READY"


def motors_forward():
    global current_status
    IN1.value(1); IN2.value(0); IN3.value(1); IN4.value(0)
    current_status = "ACTIVE"


def motors_backward():
    global current_status
    IN1.value(0); IN2.value(1); IN3.value(0); IN4.value(1)
    current_status = "ACTIVE"


def motors_left():
    global current_status
    IN1.value(0); IN2.value(1); IN3.value(1); IN4.value(0)
    current_status = "ACTIVE"


def motors_right():
    global current_status
    IN1.value(1); IN2.value(0); IN3.value(0); IN4.value(1)
    current_status = "ACTIVE"


# ================== 3. SENSORS & BATTERY ==================
def read_distance_cm(trig, echo):
    trig.value(0)
    time.sleep_us(2)
    trig.value(1)
    time.sleep_us(10)
    trig.value(0)
    duration = time_pulse_us(echo, 1, 20000)
    if duration <= 0:
        return 200
    return int((duration * 0.0343) / 2)


def read_battery_percent():
    if not HAS_BATTERY_SENSOR:
        return None
    raw = battery_adc.read()  # 0..4095
    pin_v = (raw / 4095.0) * 3.3
    batt_v = pin_v * VOLTAGE_DIVIDER_RATIO
    pct = int(((batt_v - BATTERY_MIN_V) / (BATTERY_MAX_V - BATTERY_MIN_V)) * 100)
    return max(0, min(100, pct))


# ================== 4. WI-FI ACCESS POINT ==================
ap = network.WLAN(network.AP_IF)
ap.active(True)
ap.config(essid="SANAD-Wheelchair", password="12345678", authmode=network.AUTH_WPA_WPA2_PSK)
while not ap.active():
    time.sleep_ms(100)
print("SANAD Wi-Fi AP ready:", ap.ifconfig())

server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
server.bind(("0.0.0.0", 80))
server.listen(4)
server.settimeout(0.2)


# ================== 5. MAIN LOOP (SAFETY + HTTP) ==================
while True:
    # Safety watchdog: auto-stop if phone disconnects
    if current_status == "ACTIVE" and time.ticks_diff(time.ticks_ms(), last_activity_ms) > WATCHDOG_MS:
        motors_stop()

    front = read_distance_cm(TRIG_F, ECHO_F)
    left = read_distance_cm(TRIG_L, ECHO_L)
    right = read_distance_cm(TRIG_R, ECHO_R)
    obstacle = min(front, left, right) < OBSTACLE_STOP_CM
    if obstacle and current_status == "ACTIVE":
        motors_stop()
        current_status = "STOPPED"

    try:
        conn, _ = server.accept()
    except OSError:
        continue

    try:
        req = conn.recv(512).decode("utf-8", "ignore")
        first_line = req.split("\r\n")[0] if req else ""
        path = first_line.split(" ")[1] if len(first_line.split(" ")) > 1 else "/"
        last_activity_ms = time.ticks_ms()

        if path == "/forward":
            if not obstacle:
                motors_forward()
        elif path == "/backward":
            motors_backward()
        elif path == "/left":
            motors_left()
        elif path == "/right":
            motors_right()
        elif path == "/stop":
            motors_stop()
            current_status = "STOPPED"

        payload = json.dumps({
            "battery": read_battery_percent(),
            "front": front,
            "left": left,
            "right": right,
            "status": current_status,
            "obstacle": obstacle,
        })
        response = (
            "HTTP/1.1 200 OK\r\n"
            "Content-Type: application/json\r\n"
            "Connection: close\r\n\r\n"
            + payload
        )
        conn.send(response.encode("utf-8"))
    except Exception as e:
        print("HTTP error:", e)
    finally:
        conn.close()
