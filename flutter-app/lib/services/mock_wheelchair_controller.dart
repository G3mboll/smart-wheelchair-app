import 'dart:async';
import 'package:flutter/foundation.dart';
import '../l10n/app_strings.dart';
import '../models/wheelchair_state.dart';
import 'location_service.dart';
import 'voice_command_service.dart';
import 'wifi_transport.dart';

/// Mock controller simulating the SANAD wheelchair over USB Serial (OTG).
///
/// No real hardware/USB driver is connected in v1.
/// Commands mirror docs/PROTOCOL-DRAFT.md:
/// FORWARD, BACKWARD, LEFT, RIGHT, STOP, GET_STATUS, PING (500ms).
class MockWheelchairController extends ChangeNotifier {
  MockWheelchairController({
    bool startHeartbeat = true,
    this.enableRealSpeech = true,
    this.enableRealLocation = true,
  }) : _language = AppLanguage.ar,
        _state = WheelchairState(
          connectionMode: ConnectionMode.mock,
          wifiHost: '192.168.4.1',
          usbConnected: true,
          status: SystemStatus.ready,
          batteryPercent: 85,
          batteryAvailable: true,
          direction: MovementDirection.stop,
          sensors: const SensorReadings(
            frontCm: 120,
            rearCm: 100,
            leftCm: 80,
            rightCm: 95,
          ),
          isVoiceListening: false,
          lastCommand: 'GET_STATUS',
          lastVoiceTranscript: null,
          heartbeatCount: 0,
          logs: [
            AlertEntry(
              timestamp: DateTime.now(),
              messageAr: 'تشغيل الوضع التجريبي (Mock Data) — بانتظار تأكيد الهاردوير',
              messageEn: 'Mock mode initialized — awaiting hardware confirmation',
            ),
            AlertEntry(
              timestamp: DateTime.now(),
              messageAr: 'اتصال USB Serial (OTG) تجريبي نشط (115200 baud draft)',
              messageEn: 'Simulated USB Serial (OTG) link active (115200 baud draft)',
            ),
          ],
        ) {
    if (startHeartbeat) {
      _heartbeatTimer = Timer.periodic(
        const Duration(milliseconds: 500),
        (_) => _onHeartbeatTick(),
      );
    }
  }

  final bool enableRealSpeech;
  final bool enableRealLocation;
  final VoiceCommandService _voiceService = VoiceCommandService();
  final LocationService _locationService = LocationService();
  final WifiTransport _wifiTransport = WifiTransport();
  Timer? _wifiCommandTimer;
  bool _wifiPollInFlight = false;
  int _wifiTickCounter = 0;
  int _consecutiveWifiFailures = 0;
  bool _manualEmergencyStop = false;
  static const int _maxWifiFailuresBeforeDisconnect = 4;
  AppLanguage _language;
  WheelchairState _state;
  Timer? _heartbeatTimer;

  AppLanguage get language => _language;
  AppStrings get strings => AppStrings(_language);
  WheelchairState get state => _state;

  void toggleLanguage() {
    _language =
        _language == AppLanguage.ar ? AppLanguage.en : AppLanguage.ar;
    notifyListeners();
  }

  void _onHeartbeatTick() {
    if (_state.isWifiMode) {
      if (!_state.usbConnected || _wifiPollInFlight) return;
      _wifiTickCounter++;
      // Poll ESP32 every 1.5s (3 x 500ms) so single-threaded MicroPython isn't flooded.
      if (_wifiTickCounter % 3 != 0) return;
      unawaited(_pollWifiStatus());
      return;
    }
    if (!_state.usbConnected) return;
    _state = _state.copyWith(heartbeatCount: _state.heartbeatCount + 1);
    notifyListeners();
  }

  Future<void> _pollWifiStatus() async {
    _wifiPollInFlight = true;
    try {
      final telemetry = await _wifiTransport.fetchStatus(_state.wifiHost);
      if (telemetry == null) {
        _consecutiveWifiFailures++;
        if (_consecutiveWifiFailures >= _maxWifiFailuresBeforeDisconnect &&
            _state.usbConnected) {
          _state = _state.copyWith(
            usbConnected: false,
            status: SystemStatus.error,
            direction: MovementDirection.stop,
            lastCommand: 'STOP',
          );
          _addLog(
            ar: 'انقطع اتصال Wi-Fi مع الـ ESP32 — إيقاف أمان تلقائي',
            en: 'ESP32 Wi-Fi link lost — automatic safety STOP',
            isWarning: true,
          );
        }
        return;
      }

      _consecutiveWifiFailures = 0;
      final nextStatus = _manualEmergencyStop
          ? SystemStatus.stopped
          : (_state.direction != MovementDirection.stop
              ? SystemStatus.active
              : SystemStatus.ready);
      _state = _state.copyWith(
        usbConnected: true,
        heartbeatCount: _state.heartbeatCount + 1,
        batteryAvailable: telemetry.batteryPercent != null,
        batteryPercent: telemetry.batteryPercent ?? _state.batteryPercent,
        sensors: SensorReadings(
          frontCm: telemetry.frontCm,
          rearCm: _state.sensors.rearCm,
          leftCm: telemetry.leftCm,
          rightCm: telemetry.rightCm,
        ),
        status: nextStatus,
      );
      notifyListeners();
    } finally {
      _wifiPollInFlight = false;
    }
  }

  /// Switch between Mock Mode and real ESP32 Wi-Fi Mode.
  Future<void> setConnectionMode(ConnectionMode mode) async {
    if (_state.connectionMode == mode) return;
    if (mode == ConnectionMode.mock) {
      _state = _state.copyWith(
        connectionMode: ConnectionMode.mock,
        usbConnected: true,
        status: SystemStatus.ready,
        batteryAvailable: true,
        batteryPercent: 85,
        direction: MovementDirection.stop,
        lastCommand: 'GET_STATUS',
      );
      _addLog(
        ar: 'التبديل إلى الوضع التجريبي (Mock)',
        en: 'Switched to Mock Mode',
      );
      return;
    }

    _state = _state.copyWith(
      connectionMode: ConnectionMode.wifi,
      usbConnected: false,
      status: SystemStatus.stopped,
      direction: MovementDirection.stop,
      lastCommand: 'CONNECT_WIFI',
    );
    _addLog(
      ar: 'محاولة الاتصال بالـ ESP32 عبر Wi-Fi (${_state.wifiHost})...',
      en: 'Connecting to ESP32 over Wi-Fi (${_state.wifiHost})...',
    );
    await testWifiConnection();
  }

  void setWifiHost(String host) {
    final trimmed = host.trim();
    if (trimmed.isEmpty) return;
    _state = _state.copyWith(wifiHost: trimmed);
    notifyListeners();
  }

  /// Tests / connects to the ESP32 HTTP server over Wi-Fi with clear loading state.
  Future<bool> testWifiConnection() async {
    _state = _state.copyWith(
      connectionMode: ConnectionMode.wifi,
      isConnectingWifi: true,
      clearWifiStatus: true,
    );
    notifyListeners();

    // Give the ESP32 up to 2 attempts so the user sees clear progress.
    Esp32Telemetry? telemetry = await _wifiTransport.fetchStatus(_state.wifiHost);
    if (telemetry == null) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      telemetry = await _wifiTransport.fetchStatus(_state.wifiHost);
    }

    if (telemetry != null) {
      _consecutiveWifiFailures = 0;
      _wifiTickCounter = 0;
      _manualEmergencyStop = false;
      _state = _state.copyWith(
        connectionMode: ConnectionMode.wifi,
        isConnectingWifi: false,
        usbConnected: true,
        status: SystemStatus.ready,
        direction: MovementDirection.stop,
        batteryAvailable: telemetry.batteryPercent != null,
        batteryPercent: telemetry.batteryPercent ?? 0,
        sensors: SensorReadings(
          frontCm: telemetry.frontCm,
          rearCm: _state.sensors.rearCm,
          leftCm: telemetry.leftCm,
          rightCm: telemetry.rightCm,
        ),
        wifiStatusMessage: strings.t(
          'تم الاتصال بنجاح بالـ ESP32 (${_state.wifiHost}) ✓',
          'Connected to ESP32 (${_state.wifiHost}) ✓',
        ),
        lastCommand: 'WIFI_OK',
      );
      _addLog(
        ar: 'تم الاتصال بالـ ESP32 عبر Wi-Fi (${_state.wifiHost})',
        en: 'Connected to ESP32 via Wi-Fi (${_state.wifiHost})',
      );
      return true;
    }

    _state = _state.copyWith(
      connectionMode: ConnectionMode.wifi,
      isConnectingWifi: false,
      usbConnected: false,
      status: SystemStatus.error,
      direction: MovementDirection.stop,
      wifiStatusMessage: strings.t(
        'تعذر الوصول إلى ${_state.wifiHost} — تأكد إن الموبايل على شبكة SANAD-Wheelchair واقفل بيانات الهاتف (4G)',
        'Cannot reach ${_state.wifiHost} — join SANAD-Wheelchair Wi-Fi and turn off Mobile Data',
      ),
      lastCommand: 'WIFI_ERR',
    );
    _addLog(
      ar: 'تعذر الوصول إلى ${_state.wifiHost} — تأكد إن الموبايل متصل بشبكة Wi-Fi الخاصة بالكرسي',
      en: 'Cannot reach ${_state.wifiHost} — connect phone to SANAD Wi-Fi',
      isWarning: true,
    );
    return false;
  }

  void _sendWifiIfActive(String path) {
    if (_state.isWifiMode && _state.usbConnected) {
      unawaited(_wifiTransport.sendCommand(_state.wifiHost, path));
    }
  }

  String _esp32CmdPath(MovementDirection direction) {
    switch (direction) {
      case MovementDirection.forward:
        return '/cmd?d=f';
      case MovementDirection.backward:
        return '/cmd?d=b';
      case MovementDirection.left:
        return '/cmd?d=l';
      case MovementDirection.right:
        return '/cmd?d=r';
      case MovementDirection.stop:
        return '/cmd?d=s';
    }
  }

  /// ESP32 has WEB_TIMEOUT = 700ms, so we repeat `/cmd?d=...` every 200ms while moving.
  void _startWifiMoveKeepalive(MovementDirection direction) {
    _wifiCommandTimer?.cancel();
    final path = _esp32CmdPath(direction);
    _sendWifiIfActive(path);
    if (_state.isWifiMode &&
        _state.usbConnected &&
        direction != MovementDirection.stop) {
      _wifiCommandTimer = Timer.periodic(
        const Duration(milliseconds: 200),
        (_) {
          if (!_state.isWifiMode ||
              !_state.usbConnected ||
              _state.direction != direction) {
            _wifiCommandTimer?.cancel();
            return;
          }
          _sendWifiIfActive(path);
        },
      );
    }
  }

  void _stopWifiMoveKeepalive() {
    _wifiCommandTimer?.cancel();
    _wifiCommandTimer = null;
    _sendWifiIfActive('/cmd?d=s');
  }

  /// Hold-to-move: starts moving while button is held down.
  void startMove(MovementDirection direction) {
    if (direction == MovementDirection.stop) {
      stopMovement();
      return;
    }

    if (!_state.usbConnected) {
      _addLog(
        ar: 'رُفض أمر الحركة: كابل USB غير متصل',
        en: 'Move blocked: USB OTG cable disconnected',
        isWarning: true,
      );
      return;
    }

    if (_state.status == SystemStatus.stopped ||
        _state.status == SystemStatus.error) {
      _addLog(
        ar: 'الحركة موقوفة (طوارئ) — اضغط «استئناف» أولًا',
        en: 'Emergency stop active — tap Resume first',
        isWarning: true,
      );
      return;
    }

    if (!_state.isWifiMode &&
        direction == MovementDirection.forward &&
        _state.sensors.frontCm < SensorReadings.dangerThresholdCm) {
      _state = _state.copyWith(
        direction: MovementDirection.stop,
        lastCommand: 'STOP',
      );
      _addLog(
        ar: 'إيقاف أمان: عائق أمامي على بعد ${_state.sensors.frontCm} سم',
        en: 'Safety stop: Front obstacle at ${_state.sensors.frontCm} cm',
        isWarning: true,
      );
      return;
    }

    final cmd = _protocolCommandFor(direction);
    _state = _state.copyWith(
      status: SystemStatus.active,
      direction: direction,
      lastCommand: cmd,
    );
    _startWifiMoveKeepalive(direction);
    notifyListeners();
  }

  /// Dead-man release: immediately stops movement when finger is lifted.
  void releaseMove() {
    if (_state.direction == MovementDirection.stop) return;
    _state = _state.copyWith(
      status: _state.usbConnected ? SystemStatus.ready : SystemStatus.error,
      direction: MovementDirection.stop,
      lastCommand: 'STOP',
    );
    _stopWifiMoveKeepalive();
    notifyListeners();
  }

  /// Stops movement without locking into emergency stop.
  void stopMovement() {
    _state = _state.copyWith(
      status: _state.usbConnected ? SystemStatus.ready : SystemStatus.error,
      direction: MovementDirection.stop,
      lastCommand: 'STOP',
    );
    _stopWifiMoveKeepalive();
    notifyListeners();
  }

  /// Emergency STOP button: halts movement and locks status to STOPPED.
  void triggerEmergencyStop() {
    _manualEmergencyStop = true;
    if (enableRealSpeech) {
      unawaited(_voiceService.stopListening());
    }
    _stopWifiMoveKeepalive();
    _state = _state.copyWith(
      status: SystemStatus.stopped,
      direction: MovementDirection.stop,
      isVoiceListening: false,
      lastCommand: 'STOP',
    );
    _addLog(
      ar: 'تم تفعيل إيقاف الطوارئ (STOP)',
      en: 'Emergency STOP triggered',
      isWarning: true,
    );
  }

  /// Resumes from STOPPED to READY when USB is connected.
  void resumeFromStop() {
    if (!_state.usbConnected) {
      _addLog(
        ar: 'لا يمكن الاستئناف وكابل USB مفصول',
        en: 'Cannot resume while USB is disconnected',
        isWarning: true,
      );
      return;
    }
    _manualEmergencyStop = false;
    _state = _state.copyWith(
      status: SystemStatus.ready,
      direction: MovementDirection.stop,
      lastCommand: 'GET_STATUS',
    );
    _addLog(
      ar: 'تم استئناف حالة الجاهزية (READY)',
      en: 'System resumed to READY',
    );
  }

  /// Toggle Voice Control listening state (real microphone via speech_to_text).
  Future<void> toggleVoiceListening() async {
    if (_state.isVoiceListening) {
      if (enableRealSpeech) {
        await _voiceService.stopListening();
      }
      _state = _state.copyWith(
        isVoiceListening: false,
        clearVoiceError: true,
      );
      _addLog(
        ar: 'إيقاف الاستماع الصوتي',
        en: 'Voice listening stopped',
      );
      return;
    }

    _state = _state.copyWith(
      isVoiceListening: true,
      clearVoiceTranscript: true,
      clearVoiceError: true,
    );
    _addLog(
      ar: 'بدء الاستماع الصوتي عبر الميكروفون',
      en: 'Microphone voice listening started',
    );

    if (!enableRealSpeech) return;

    final started = await _voiceService.startListening(
      language: _language,
      onResult: (words, isFinal) {
        if (words.trim().isEmpty) return;
        _state = _state.copyWith(lastVoiceTranscript: words.trim());
        final cmd = parseVoiceCommand(words);
        if (cmd != null) {
          unawaited(_voiceService.stopListening());
          _state = _state.copyWith(isVoiceListening: false);
          if (cmd == MovementDirection.stop) {
            triggerEmergencyStop();
          } else {
            _addLog(
              ar: 'أمر صوتي: «${words.trim()}» ← ${_protocolCommandFor(cmd)}',
              en: 'Voice command: "${words.trim()}" -> ${_protocolCommandFor(cmd)}',
            );
            startMove(cmd);
          }
        } else if (isFinal) {
          _state = _state.copyWith(isVoiceListening: false);
          _addLog(
            ar: 'لم يُعرف الأمر الصوتي: «${words.trim()}»',
            en: 'Unrecognized voice command: "${words.trim()}"',
            isWarning: true,
          );
        } else {
          notifyListeners();
        }
      },
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (_state.isVoiceListening) {
            _state = _state.copyWith(isVoiceListening: false);
            notifyListeners();
          }
        }
      },
      onError: (errMsg) {
        final friendly = errMsg == 'mic_unavailable'
            ? strings.t(
                'تعذر الوصول للميكروفون أو خدمة التعرف على الصوت — تأكد من إعطاء إذن المايك',
                'Microphone or speech service unavailable — please allow mic permission',
              )
            : strings.t(
                'خطأ في الاستماع الصوتي ($errMsg)',
                'Voice recognition error ($errMsg)',
              );
        _state = _state.copyWith(
          isVoiceListening: false,
          voiceErrorMessage: friendly,
        );
        _addLog(
          ar: 'خطأ في التحكم الصوتي: $errMsg',
          en: 'Voice control error: $errMsg',
          isWarning: true,
        );
      },
    );

    if (!started && _state.isVoiceListening) {
      _state = _state.copyWith(isVoiceListening: false);
      notifyListeners();
    }
  }

  /// Simulates receiving a recognized voice command in Mock mode.
  void simulateVoiceCommand(MovementDirection direction, String spokenLabel) {
    _state = _state.copyWith(
      isVoiceListening: false,
      lastVoiceTranscript: spokenLabel,
    );
    if (direction == MovementDirection.stop) {
      triggerEmergencyStop();
      return;
    }
    _addLog(
      ar: 'أمر صوتي تجريبي: «$spokenLabel» ← ${_protocolCommandFor(direction)}',
      en: 'Mock voice command: "$spokenLabel" -> ${_protocolCommandFor(direction)}',
    );
    startMove(direction);
  }

  /// Simulate USB cable connect/disconnect (demonstrates auto-stop safety).
  void setUsbConnected(bool connected) {
    if (connected) {
      _state = _state.copyWith(
        usbConnected: true,
        status: SystemStatus.ready,
        direction: MovementDirection.stop,
        lastCommand: 'GET_STATUS',
      );
      _addLog(
        ar: 'تم توصيل كابل USB Serial (OTG) التجريبي',
        en: 'Simulated USB Serial (OTG) connected',
      );
    } else {
      _state = _state.copyWith(
        usbConnected: false,
        status: SystemStatus.error,
        direction: MovementDirection.stop,
        isVoiceListening: false,
        lastCommand: 'STOP',
      );
      _addLog(
        ar: 'انقطاع كابل USB — تم إيقاف الحركة تلقائيًا',
        en: 'USB cable disconnected — automatic safety STOP',
        isWarning: true,
      );
    }
  }

  /// Simulate battery level for testing UI thresholds.
  void setMockBattery(int percent) {
    final clamped = percent.clamp(0, 100);
    _state = _state.copyWith(batteryPercent: clamped);
    if (clamped <= 20) {
      _addLog(
        ar: 'تنبيه: البطارية منخفضة ($clamped%)',
        en: 'Warning: Battery low ($clamped%)',
        isWarning: true,
      );
    } else {
      notifyListeners();
    }
  }

  /// Apply predefined mock obstacle scenarios on the Sensors screen.
  void applySensorScenario(SensorReadings readings, String labelAr, String labelEn) {
    var nextDirection = _state.direction;
    var nextStatus = _state.status;
    var nextCmd = _state.lastCommand;

    if (readings.hasObstacle && _state.direction != MovementDirection.stop) {
      nextDirection = MovementDirection.stop;
      nextStatus = SystemStatus.stopped;
      nextCmd = 'STOP';
    }

    _state = _state.copyWith(
      sensors: readings,
      direction: nextDirection,
      status: nextStatus,
      lastCommand: nextCmd,
    );
    _addLog(
      ar: 'تحديث الحساسات (Mock): $labelAr',
      en: 'Sensor scenario (Mock): $labelEn',
      isWarning: readings.hasObstacle,
    );
  }

  void clearLogs() {
    _state = _state.copyWith(logs: const []);
    notifyListeners();
  }

  /// Fetch real GPS coordinates from the Android phone (mounted on the wheelchair).
  Future<void> refreshLocation() async {
    _state = _state.copyWith(
      isLoadingLocation: true,
      clearLocationError: true,
    );
    notifyListeners();

    if (!enableRealLocation) {
      _state = _state.copyWith(
        isLoadingLocation: false,
        location: WheelchairLocation(
          latitude: 30.04442,
          longitude: 31.23571,
          accuracyMeters: 12.0,
          updatedAt: DateTime.now(),
        ),
      );
      _addLog(
        ar: 'تحديث موقع تجريبي (Mock GPS)',
        en: 'Mock GPS location updated',
      );
      return;
    }

    final result = await _locationService.fetchCurrentLocation();
    if (result.location != null) {
      _state = _state.copyWith(
        isLoadingLocation: false,
        location: result.location,
        clearLocationError: true,
      );
      _addLog(
        ar: 'تم تحديد موقع الكرسي (GPS): ${result.location!.coordinatesText}',
        en: 'GPS location updated: ${result.location!.coordinatesText}',
      );
      return;
    }

    final errorMsg = switch (result.failure) {
      LocationFailure.serviceDisabled => strings.t(
          'خدمة الموقع (GPS) مقفولة — فعّل الـ Location في الموبايل',
          'GPS Location service is off — please enable Location on your phone',
        ),
      LocationFailure.permissionDenied => strings.t(
          'تم رفض إذن الموقع — وافق على الإذن لتحديد مكان الكرسي',
          'Location permission denied — please allow Location access',
        ),
      LocationFailure.permissionDeniedForever => strings.t(
          'إذن الموقع محظور نهائيًا — فعّله من إعدادات التطبيق',
          'Location permission permanently denied — enable it in App Settings',
        ),
      _ => strings.t(
          'تعذر تحديد الموقع حاليًا — تأكد من تفعيل GPS وحاول تاني',
          'Could not fetch GPS location — please try again',
        ),
    };

    _state = _state.copyWith(
      isLoadingLocation: false,
      locationErrorMessage: errorMsg,
    );
    _addLog(
      ar: 'تعذر تحديث موقع GPS',
      en: 'Failed to update GPS location',
      isWarning: true,
    );
  }

  String _protocolCommandFor(MovementDirection direction) {
    switch (direction) {
      case MovementDirection.forward:
        return 'FORWARD';
      case MovementDirection.backward:
        return 'BACKWARD';
      case MovementDirection.left:
        return 'LEFT';
      case MovementDirection.right:
        return 'RIGHT';
      case MovementDirection.stop:
        return 'STOP';
    }
  }

  void _addLog({
    required String ar,
    required String en,
    bool isWarning = false,
  }) {
    final updated = [
      AlertEntry(
        timestamp: DateTime.now(),
        messageAr: ar,
        messageEn: en,
        isWarning: isWarning,
      ),
      ..._state.logs.take(19),
    ];
    _state = _state.copyWith(logs: updated);
    notifyListeners();
  }

  @override
  void dispose() {
    _heartbeatTimer?.cancel();
    _wifiCommandTimer?.cancel();
    _wifiTransport.dispose();
    if (enableRealSpeech) {
      unawaited(_voiceService.stopListening());
    }
    super.dispose();
  }
}
