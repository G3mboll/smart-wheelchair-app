import 'package:flutter/material.dart';
import '../services/location_service.dart';
import '../theme/sanad_theme.dart';

enum SystemStatus { ready, active, stopped, error }

enum ConnectionMode { mock, wifi }

enum MovementDirection { stop, forward, backward, left, right }

enum SensorZone { safe, near, danger }

/// Distance readings (cm) matching docs/PROTOCOL-DRAFT.md JSON structure.
class SensorReadings {
  const SensorReadings({
    required this.frontCm,
    required this.rearCm,
    required this.leftCm,
    required this.rightCm,
  });

  final int frontCm;
  final int rearCm;
  final int leftCm;
  final int rightCm;

  static const int dangerThresholdCm = 40;
  static const int nearThresholdCm = 80;

  int get minDistanceCm {
    var minVal = frontCm;
    if (leftCm < minVal) minVal = leftCm;
    if (rightCm < minVal) minVal = rightCm;
    return minVal;
  }

  bool get hasObstacle => minDistanceCm < dangerThresholdCm;

  static SensorZone zoneFor(int distanceCm) {
    if (distanceCm < dangerThresholdCm) return SensorZone.danger;
    if (distanceCm < nearThresholdCm) return SensorZone.near;
    return SensorZone.safe;
  }

  static Color colorFor(int distanceCm) {
    switch (zoneFor(distanceCm)) {
      case SensorZone.safe:
        return SanadColors.readyGreen;
      case SensorZone.near:
        return SanadColors.warningAmber;
      case SensorZone.danger:
        return SanadColors.dangerRed;
    }
  }
}

class AlertEntry {
  const AlertEntry({
    required this.timestamp,
    required this.messageAr,
    required this.messageEn,
    this.isWarning = false,
  });

  final DateTime timestamp;
  final String messageAr;
  final String messageEn;
  final bool isWarning;

  String get formattedTime {
    final hh = timestamp.hour.toString().padLeft(2, '0');
    final mm = timestamp.minute.toString().padLeft(2, '0');
    final ss = timestamp.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }
}

class WheelchairState {
  const WheelchairState({
    required this.connectionMode,
    required this.wifiHost,
    required this.usbConnected,
    required this.status,
    required this.batteryPercent,
    this.batteryAvailable = true,
    required this.direction,
    required this.sensors,
    required this.isVoiceListening,
    required this.lastCommand,
    required this.lastVoiceTranscript,
    this.voiceErrorMessage,
    this.location,
    this.isLoadingLocation = false,
    this.locationErrorMessage,
    this.isConnectingWifi = false,
    this.wifiStatusMessage,
    required this.heartbeatCount,
    required this.logs,
  });

  final ConnectionMode connectionMode;
  final String wifiHost;
  final bool usbConnected;
  final SystemStatus status;
  final int batteryPercent;
  final bool batteryAvailable;
  final MovementDirection direction;
  final SensorReadings sensors;
  final bool isVoiceListening;
  final String lastCommand;
  final String? lastVoiceTranscript;
  final String? voiceErrorMessage;
  final WheelchairLocation? location;
  final bool isLoadingLocation;
  final String? locationErrorMessage;
  final bool isConnectingWifi;
  final String? wifiStatusMessage;
  final int heartbeatCount;
  final List<AlertEntry> logs;

  bool get isWifiMode => connectionMode == ConnectionMode.wifi;
  bool get obstacleDetected => sensors.hasObstacle;
  bool get isLowBattery => batteryAvailable && batteryPercent <= 20;

  /// Draft JSON payload preview (3 ultrasonic sensors: front, left, right).
  String get mockJsonPreview {
    final statusStr = status.name.toUpperCase();
    return '{"battery":$batteryPercent,"front":${sensors.frontCm},'
        '"left":${sensors.leftCm},"right":${sensors.rightCm},'
        '"status":"$statusStr","obstacle":$obstacleDetected}';
  }

  WheelchairState copyWith({
    ConnectionMode? connectionMode,
    String? wifiHost,
    bool? usbConnected,
    SystemStatus? status,
    int? batteryPercent,
    bool? batteryAvailable,
    MovementDirection? direction,
    SensorReadings? sensors,
    bool? isVoiceListening,
    String? lastCommand,
    String? lastVoiceTranscript,
    bool clearVoiceTranscript = false,
    String? voiceErrorMessage,
    bool clearVoiceError = false,
    WheelchairLocation? location,
    bool? isLoadingLocation,
    String? locationErrorMessage,
    bool clearLocationError = false,
    bool? isConnectingWifi,
    String? wifiStatusMessage,
    bool clearWifiStatus = false,
    int? heartbeatCount,
    List<AlertEntry>? logs,
  }) {
    return WheelchairState(
      connectionMode: connectionMode ?? this.connectionMode,
      wifiHost: wifiHost ?? this.wifiHost,
      usbConnected: usbConnected ?? this.usbConnected,
      status: status ?? this.status,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      batteryAvailable: batteryAvailable ?? this.batteryAvailable,
      direction: direction ?? this.direction,
      sensors: sensors ?? this.sensors,
      isVoiceListening: isVoiceListening ?? this.isVoiceListening,
      lastCommand: lastCommand ?? this.lastCommand,
      lastVoiceTranscript: clearVoiceTranscript
          ? null
          : (lastVoiceTranscript ?? this.lastVoiceTranscript),
      voiceErrorMessage: clearVoiceError
          ? null
          : (voiceErrorMessage ?? this.voiceErrorMessage),
      location: location ?? this.location,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      locationErrorMessage: clearLocationError
          ? null
          : (locationErrorMessage ?? this.locationErrorMessage),
      isConnectingWifi: isConnectingWifi ?? this.isConnectingWifi,
      wifiStatusMessage: clearWifiStatus
          ? null
          : (wifiStatusMessage ?? this.wifiStatusMessage),
      heartbeatCount: heartbeatCount ?? this.heartbeatCount,
      logs: logs ?? this.logs,
    );
  }
}
