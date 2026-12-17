import 'package:flutter/material.dart';
import '../models/wheelchair_state.dart';
import '../services/mock_wheelchair_controller.dart';
import '../theme/sanad_theme.dart';
import '../widgets/wheelchair_radar.dart';

/// Screen 3: Sensors — Top-down wheelchair obstacle map with safety color zones + mock scenarios.
class SensorsScreen extends StatelessWidget {
  const SensorsScreen({
    super.key,
    required this.controller,
  });

  final MockWheelchairController controller;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final s = controller.strings;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          s.sensorsTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          s.sensorsSubtitle,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),

        // Top-down radar diagram
        WheelchairRadar(
          sensors: state.sensors,
          strings: s,
        ),
        const SizedBox(height: 14),

        // Obstacle Alert Card when danger threshold is breached
        if (state.obstacleDetected)
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: SanadColors.dangerRed.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SanadColors.dangerRed, width: 1.5),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: SanadColors.dangerRed, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    s.bannerObstacleDetected,
                    style: const TextStyle(
                      color: SanadColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Color Legend
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Wrap(
              spacing: 14,
              runSpacing: 8,
              alignment: WrapAlignment.spaceAround,
              children: [
                _LegendItem(
                    color: SanadColors.readyGreen, label: s.legendSafe),
                _LegendItem(
                    color: SanadColors.warningAmber, label: s.legendNear),
                _LegendItem(
                    color: SanadColors.dangerRed, label: s.legendDanger),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Mock scenario presets for testing UI states
        Text(
          s.mockScenarios,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _ScenarioButton(
              label: s.scenarioSafe,
              color: SanadColors.readyGreen,
              onPressed: () => controller.applySensorScenario(
                const SensorReadings(
                  frontCm: 140,
                  rearCm: 120,
                  leftCm: 95,
                  rightCm: 105,
                ),
                'مسار آمن',
                'All Clear',
              ),
            ),
            _ScenarioButton(
              label: s.scenarioFrontObstacle,
              color: SanadColors.dangerRed,
              onPressed: () => controller.applySensorScenario(
                const SensorReadings(
                  frontCm: 25,
                  rearCm: 110,
                  leftCm: 85,
                  rightCm: 90,
                ),
                'عائق أمامي (25 سم)',
                'Front Obstacle (25 cm)',
              ),
            ),
            _ScenarioButton(
              label: s.scenarioNarrow,
              color: SanadColors.warningAmber,
              onPressed: () => controller.applySensorScenario(
                const SensorReadings(
                  frontCm: 95,
                  rearCm: 90,
                  leftCm: 52,
                  rightCm: 48,
                ),
                'ممر ضيق',
                'Narrow Path',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: SanadColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ScenarioButton extends StatelessWidget {
  const _ScenarioButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}
