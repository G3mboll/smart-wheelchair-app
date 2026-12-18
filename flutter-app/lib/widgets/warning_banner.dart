import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/wheelchair_state.dart';
import '../theme/sanad_theme.dart';

/// Persistent top warning bar displayed across all 4 screens.
class WarningBanner extends StatelessWidget {
  const WarningBanner({
    super.key,
    required this.state,
    required this.strings,
  });

  final WheelchairState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color borderColor;
    IconData icon;
    String message;

    if (!state.usbConnected) {
      bgColor = SanadColors.dangerRed.withValues(alpha: 0.18);
      borderColor = SanadColors.dangerRed;
      icon = Icons.wifi_off_rounded;
      message = strings.bannerUsbDisconnected;
    } else if (state.status == SystemStatus.stopped) {
      bgColor = SanadColors.dangerRed.withValues(alpha: 0.18);
      borderColor = SanadColors.dangerRed;
      icon = Icons.pan_tool_rounded;
      message = strings.bannerEmergencyStopped;
    } else if (state.obstacleDetected) {
      bgColor = SanadColors.dangerRed.withValues(alpha: 0.18);
      borderColor = SanadColors.dangerRed;
      icon = Icons.warning_amber_rounded;
      message = strings.bannerObstacleDetected;
    } else if (state.isLowBattery) {
      bgColor = SanadColors.warningAmber.withValues(alpha: 0.18);
      borderColor = SanadColors.warningAmber;
      icon = Icons.battery_alert_rounded;
      message = strings.bannerLowBattery;
    } else if (state.isWifiMode) {
      bgColor = SanadColors.readyGreen.withValues(alpha: 0.14);
      borderColor = SanadColors.readyGreen;
      icon = Icons.wifi_rounded;
      message = '${strings.wifiConnectedBadge} (${state.wifiHost})';
    } else {
      bgColor = SanadColors.neonCyan.withValues(alpha: 0.10);
      borderColor = SanadColors.neonCyan.withValues(alpha: 0.45);
      icon = Icons.science_outlined;
      message = strings.mockModeBadge;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          bottom: BorderSide(color: borderColor, width: 1.5),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: borderColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: SanadColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
