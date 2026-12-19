import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/wheelchair_state.dart';

class Esp32Telemetry {
  const Esp32Telemetry({
    this.batteryPercent,
    required this.frontCm,
    required this.leftCm,
    required this.rightCm,
    required this.status,
    required this.obstacle,
  });

  final int? batteryPercent;
  final int frontCm;
  final int leftCm;
  final int rightCm;
  final SystemStatus status;
  final bool obstacle;
}

/// Real local Wi-Fi HTTP transport to the ESP32 MicroPython server.
///
/// Endpoints:
/// - GET http://<host>/forward
/// - GET http://<host>/backward
/// - GET http://<host>/left
/// - GET http://<host>/right
/// - GET http://<host>/stop
/// - GET http://<host>/ping
/// - GET http://<host>/status  -> JSON {"front":120,"left":80,"right":95,"status":"READY","obstacle":false,"battery":null}
class WifiTransport {
  WifiTransport({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(milliseconds: 2500);

  Uri _uri(String host, String path) {
    final cleaned = host
        .trim()
        .replaceFirst(RegExp(r'^https?://'), '')
        .replaceAll(RegExp(r'/+$'), '');
    return Uri.parse('http://$cleaned$path');
  }

  Future<bool> sendCommand(String host, String path) async {
    try {
      final response = await _client.get(_uri(host, path)).timeout(_timeout);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<Esp32Telemetry?> fetchStatus(String host) async {
    try {
      final response =
          await _client.get(_uri(host, '/status')).timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;

      final rawBattery = decoded['battery'];
      final int? battery = rawBattery is num ? rawBattery.round().clamp(0, 100) : null;
      // Support both teammate's short keys (f, l, r) and draft keys (front, left, right).
      final front = _asInt(decoded['f'] ?? decoded['front'], 120);
      final left = _asInt(decoded['l'] ?? decoded['left'], 100);
      final right = _asInt(decoded['r'] ?? decoded['right'], 100);
      final obstacle = decoded['obstacle'] == true ||
          front < 20 ||
          left < 12 ||
          right < 12;
      final statusStr = (decoded['status'] ?? 'READY').toString().toUpperCase();

      final status = switch (statusStr) {
        'ACTIVE' => SystemStatus.active,
        'STOPPED' => SystemStatus.stopped,
        'ERROR' => SystemStatus.error,
        _ => SystemStatus.ready,
      };

      return Esp32Telemetry(
        batteryPercent: battery,
        frontCm: front,
        leftCm: left,
        rightCm: right,
        status: status,
        obstacle: obstacle,
      );
    } catch (_) {
      return null;
    }
  }

  int _asInt(Object? value, int fallback) {
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  void dispose() {
    _client.close();
  }
}
