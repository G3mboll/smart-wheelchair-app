import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_strings.dart';
import '../models/wheelchair_state.dart';
import '../services/mock_wheelchair_controller.dart';
import '../theme/sanad_theme.dart';

/// Screen 1: Dashboard — USB status, system status, battery %, direction, speed & sensors summary.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
  });

  final MockWheelchairController controller;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final s = controller.strings;

    final statusColor = _statusColor(state.status);
    final statusLabel = _statusLabel(state.status, s);
    final directionLabel = _directionLabel(state.direction, s);
    final batteryColor = _batteryColor(state.batteryPercent);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Row 1: USB + System Status
        Row(
          children: [
            Expanded(
              child: _InfoCard(
                title: s.usbConnection,
                value: state.usbConnected
                    ? (state.isWifiMode ? 'Wi-Fi ✓' : '${s.connected} (Mock)')
                    : s.disconnected,
                icon: state.usbConnected
                    ? Icons.wifi_rounded
                    : Icons.wifi_off_rounded,
                accentColor: state.usbConnected
                    ? SanadColors.readyGreen
                    : SanadColors.dangerRed,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _InfoCard(
                title: s.systemStatus,
                value: statusLabel,
                icon: Icons.shield_outlined,
                accentColor: statusColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Battery Card (%)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.battery_charging_full_rounded,
                        color: batteryColor, size: 24),
                    const SizedBox(width: 8),
                    Text(s.battery,
                        style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    Text(
                      state.batteryAvailable
                          ? '${state.batteryPercent}%'
                          : s.batteryNotAvailable,
                      style: TextStyle(
                        color: state.batteryAvailable
                            ? batteryColor
                            : SanadColors.textSecondary,
                        fontSize: state.batteryAvailable ? 24 : 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: state.batteryAvailable
                        ? state.batteryPercent / 100.0
                        : 0,
                    minHeight: 12,
                    backgroundColor: SanadColors.navyBackground,
                    valueColor: AlwaysStoppedAnimation<Color>(batteryColor),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Row 2: Current Movement + Fixed Safe Speed
        Row(
          children: [
            Expanded(
              child: _InfoCard(
                title: s.currentMovement,
                value: directionLabel,
                icon: Icons.open_with_rounded,
                accentColor: state.direction == MovementDirection.stop
                    ? SanadColors.textSecondary
                    : SanadColors.neonCyan,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _InfoCard(
                title: s.fixedSpeedTitle,
                value: s.fixedSpeedValue,
                icon: Icons.speed_rounded,
                accentColor: SanadColors.primaryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Sensors Overview Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: SensorReadings.colorFor(state.sensors.minDistanceCm)
                        .withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.sensors_rounded,
                    color: SensorReadings.colorFor(state.sensors.minDistanceCm),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.sensorsOverview,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        state.obstacleDetected
                            ? s.dangerObstacle
                            : (state.sensors.minDistanceCm <
                                    SensorReadings.nearThresholdCm
                                ? s.cautionNear
                                : s.safeClear),
                        style: TextStyle(
                          color: SensorReadings.colorFor(
                              state.sensors.minDistanceCm),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      s.closestObstacle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      '${state.sensors.minDistanceCm} cm',
                      style: const TextStyle(
                        color: SanadColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Wheelchair GPS Location Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        color: SanadColors.neonCyan, size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.locationTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (state.isLoadingLocation)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (state.location != null) ...[
                  Text(
                    state.location!.coordinatesText,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: SanadColors.neonCyan,
                      fontFamily: 'monospace',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${s.locationAccuracy}: ±${state.location!.accuracyMeters.toStringAsFixed(0)} m',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ] else if (state.isLoadingLocation) ...[
                  Text(
                    s.locationLoading,
                    style: const TextStyle(color: SanadColors.neonCyan),
                  ),
                ] else ...[
                  Text(
                    s.locationNotFetched,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                if (state.locationErrorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    state.locationErrorMessage!,
                    style: const TextStyle(
                      color: SanadColors.warningAmber,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: state.isLoadingLocation
                          ? null
                          : controller.refreshLocation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SanadColors.primaryBlue,
                        foregroundColor: SanadColors.textPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.my_location_rounded, size: 18),
                      label: Text(s.locationRefresh),
                    ),
                    if (state.location != null)
                      OutlinedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: state.location!.googleMapsUrl),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(s.locationCopiedSnack)),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SanadColors.neonCyan,
                          side: const BorderSide(color: SanadColors.neonCyan),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: Text(s.locationCopyLink),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Quick Emergency STOP button
        SizedBox(
          height: 62,
          child: ElevatedButton.icon(
            onPressed: controller.triggerEmergencyStop,
            style: ElevatedButton.styleFrom(
              backgroundColor: SanadColors.dangerRed,
              foregroundColor: SanadColors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.stop_circle_rounded, size: 28),
            label: Text(
              s.quickEmergencyStop,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _statusColor(SystemStatus status) {
    switch (status) {
      case SystemStatus.ready:
        return SanadColors.readyGreen;
      case SystemStatus.active:
        return SanadColors.neonCyan;
      case SystemStatus.stopped:
        return SanadColors.warningAmber;
      case SystemStatus.error:
        return SanadColors.dangerRed;
    }
  }

  String _statusLabel(SystemStatus status, AppStrings s) {
    switch (status) {
      case SystemStatus.ready:
        return s.statusReady;
      case SystemStatus.active:
        return s.statusActive;
      case SystemStatus.stopped:
        return s.statusStopped;
      case SystemStatus.error:
        return s.statusError;
    }
  }

  String _directionLabel(MovementDirection dir, AppStrings s) {
    switch (dir) {
      case MovementDirection.stop:
        return s.dirStop;
      case MovementDirection.forward:
        return s.dirForward;
      case MovementDirection.backward:
        return s.dirBackward;
      case MovementDirection.left:
        return s.dirLeft;
      case MovementDirection.right:
        return s.dirRight;
    }
  }

  Color _batteryColor(int percent) {
    if (percent <= 20) return SanadColors.dangerRed;
    if (percent <= 45) return SanadColors.warningAmber;
    return SanadColors.readyGreen;
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accentColor, size: 22),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                color: accentColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
