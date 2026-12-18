import 'package:flutter/material.dart';
import '../models/wheelchair_state.dart';
import '../services/mock_wheelchair_controller.dart';
import '../theme/sanad_theme.dart';

/// Screen 4: System & Battery — Battery %, Wi-Fi ESP32 settings, heartbeat status, and alerts log.
class SystemScreen extends StatefulWidget {
  const SystemScreen({
    super.key,
    required this.controller,
  });

  final MockWheelchairController controller;

  @override
  State<SystemScreen> createState() => _SystemScreenState();
}

class _SystemScreenState extends State<SystemScreen> {
  late final TextEditingController _ipController;

  @override
  void initState() {
    super.initState();
    _ipController = TextEditingController(text: widget.controller.state.wifiHost);
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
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
                      state.batteryAvailable
                          ? '${state.batteryPercent}%'
                          : s.batteryNotAvailable,
                      style: TextStyle(
                        color: state.batteryAvailable
                            ? batteryColor
                            : SanadColors.textSecondary,
                        fontSize: state.batteryAvailable ? 28 : 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: state.batteryAvailable
                        ? state.batteryPercent / 100.0
                        : 0,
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
                const SizedBox(height: 12),
                // Connection Mode Toggle: Mock vs Wi-Fi (ESP32)
                SegmentedButton<ConnectionMode>(
                  segments: [
                    ButtonSegment<ConnectionMode>(
                      value: ConnectionMode.mock,
                      label: Text(s.modeMockLabel),
                      icon: const Icon(Icons.science_outlined, size: 18),
                    ),
                    ButtonSegment<ConnectionMode>(
                      value: ConnectionMode.wifi,
                      label: Text(s.modeWifiLabel),
                      icon: const Icon(Icons.wifi_rounded, size: 18),
                    ),
                  ],
                  selected: {state.connectionMode},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      controller.setConnectionMode(selection.first);
                    }
                  },
                ),
                const SizedBox(height: 12),
                if (state.isWifiMode) ...[
                  TextField(
                    controller: _ipController,
                    textDirection: TextDirection.ltr,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      labelText: s.esp32IpLabel,
                      hintText: '192.168.4.1',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: controller.setWifiHost,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: state.isConnectingWifi
                          ? null
                          : () {
                              controller.setWifiHost(_ipController.text);
                              controller.testWifiConnection();
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SanadColors.primaryBlue,
                        foregroundColor: SanadColors.textPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: state.isConnectingWifi
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: SanadColors.neonCyan,
                              ),
                            )
                          : const Icon(Icons.wifi_find_rounded),
                      label: Text(
                        state.isConnectingWifi
                            ? s.wifiConnectingTitle
                            : s.testWifiButton,
                      ),
                    ),
                  ),
                  if (state.isConnectingWifi) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: SanadColors.neonCyan.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: SanadColors.neonCyan),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 26,
                            height: 26,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: SanadColors.neonCyan,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${s.wifiConnectingTitle} (${state.wifiHost})',
                                  style: const TextStyle(
                                    color: SanadColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.wifiConnectingHint,
                                  style: const TextStyle(
                                    color: SanadColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (state.wifiStatusMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (state.usbConnected
                                ? SanadColors.readyGreen
                                : SanadColors.dangerRed)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: state.usbConnected
                              ? SanadColors.readyGreen
                              : SanadColors.dangerRed,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            state.usbConnected
                                ? Icons.check_circle_rounded
                                : Icons.error_outline_rounded,
                            color: state.usbConnected
                                ? SanadColors.readyGreen
                                : SanadColors.dangerRed,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              state.wifiStatusMessage!,
                              style: const TextStyle(
                                color: SanadColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ] else ...[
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
                ],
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
