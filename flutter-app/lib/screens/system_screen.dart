import 'package:flutter/material.dart';
import '../services/mock_wheelchair_controller.dart';
import '../theme/sanad_theme.dart';

/// Screen 4: System & Battery — Battery %, USB/ESP32/Heartbeat mock status, and alerts log.
class SystemScreen extends StatelessWidget {
  const SystemScreen({
    super.key,
    required this.controller,
  });

  final MockWheelchairController controller;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final s = controller.strings;

    final batteryColor = state.batteryPercent <= 20
        ? SanadColors.dangerRed
        : (state.batteryPercent <= 45
            ? SanadColors.warningAmber
            : SanadColors.readyGreen);

    final batteryHealthLabel = state.batteryPercent <= 20
        ? s.batteryLow
        : (state.batteryPercent <= 45 ? s.batteryMedium : s.batteryHealthy);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Battery Section
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.battery_full_rounded,
                        color: batteryColor, size: 28),
                    const SizedBox(width: 8),
                    Text(
                      s.batteryStatusTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    Text(
                      '${state.batteryPercent}%',
                      style: TextStyle(
                        color: batteryColor,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: state.batteryPercent / 100.0,
                    minHeight: 14,
                    backgroundColor: SanadColors.navyBackground,
                    valueColor: AlwaysStoppedAnimation<Color>(batteryColor),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      batteryHealthLabel,
                      style: TextStyle(
                        color: batteryColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    // Quick mock battery presets
                    TextButton(
                      onPressed: () => controller.setMockBattery(85),
                      child: const Text('85%'),
                    ),
                    TextButton(
                      onPressed: () => controller.setMockBattery(15),
                      child: const Text('15%'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Hardware & Link Status Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.hardwareStatusTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: SanadColors.readyGreen,
                  title: Text(
                    s.simulateUsbToggle,
                    style: const TextStyle(
                      color: SanadColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    state.usbConnected ? s.connected : s.disconnected,
                    style: TextStyle(
                      color: state.usbConnected
                          ? SanadColors.readyGreen
                          : SanadColors.dangerRed,
                    ),
                  ),
                  value: state.usbConnected,
                  onChanged: controller.setUsbConnected,
                ),
                const Divider(color: SanadColors.cardBorder),
                _StatusRow(
                  icon: Icons.memory_rounded,
                  label: s.controllerLabel,
                  value: s.controllerValue,
                ),
                _StatusRow(
                  icon: Icons.favorite_rounded,
                  label: s.heartbeatLabel,
                  value: state.usbConnected
                      ? '${s.heartbeatActive} (#${state.heartbeatCount})'
                      : s.heartbeatInactive,
                  valueColor: state.usbConnected
                      ? SanadColors.neonCyan
                      : SanadColors.dangerRed,
                ),
                _StatusRow(
                  icon: Icons.sports_esports_rounded,
                  label: s.joystickLabel,
                  value: s.joystickValue,
                ),
                _StatusRow(
                  icon: Icons.emergency_rounded,
                  label: s.physicalEstopLabel,
                  value: s.physicalEstopValue,
                  valueColor: SanadColors.warningAmber,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Draft Telemetry JSON Preview
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mock Telemetry JSON (PROTOCOL-DRAFT)',
                  style: TextStyle(
                    color: SanadColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                SelectableText(
                  state.mockJsonPreview,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: SanadColors.neonCyan,
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Recent Alerts & Log
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      s.recentAlertsTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    if (state.logs.isNotEmpty)
                      TextButton(
                        onPressed: controller.clearLogs,
                        child: Text(s.clearLog),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (state.logs.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      s.emptyLog,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                else
                  ...state.logs.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            entry.isWarning
                                ? Icons.warning_amber_rounded
                                : Icons.info_outline_rounded,
                            size: 18,
                            color: entry.isWarning
                                ? SanadColors.warningAmber
                                : SanadColors.neonCyan,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.isArabic ? entry.messageAr : entry.messageEn,
                              style: const TextStyle(
                                color: SanadColors.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            entry.formattedTime,
                            style: const TextStyle(
                              color: SanadColors.textSecondary,
                              fontFamily: 'monospace',
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: SanadColors.primaryBlue, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? SanadColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
