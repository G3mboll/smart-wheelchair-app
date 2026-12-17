import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/wheelchair_state.dart';
import '../theme/sanad_theme.dart';

/// Top-down wheelchair diagram with 4 color-coded directional obstacle badges.
class WheelchairRadar extends StatelessWidget {
  const WheelchairRadar({
    super.key,
    required this.sensors,
    required this.strings,
  });

  final SensorReadings sensors;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: SanadColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SanadColors.cardBorder),
      ),
      child: Column(
        children: [
          _DistanceBadge(
            label: strings.front,
            distanceCm: sensors.frontCm,
            icon: Icons.arrow_upward_rounded,
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _DistanceBadge(
                label: strings.left,
                distanceCm: sensors.leftCm,
                icon: Icons.arrow_back_rounded,
              ),
              _WheelchairTopIcon(hasObstacle: sensors.hasObstacle),
              _DistanceBadge(
                label: strings.right,
                distanceCm: sensors.rightCm,
                icon: Icons.arrow_forward_rounded,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _DistanceBadge(
            label: strings.rear,
            distanceCm: sensors.rearCm,
            icon: Icons.arrow_downward_rounded,
          ),
        ],
      ),
    );
  }
}

class _WheelchairTopIcon extends StatelessWidget {
  const _WheelchairTopIcon({required this.hasObstacle});

  final bool hasObstacle;

  @override
  Widget build(BuildContext context) {
    final ringColor =
        hasObstacle ? SanadColors.dangerRed : SanadColors.neonCyan;

    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: SanadColors.navyBackground,
        border: Border.all(color: ringColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: ringColor.withValues(alpha: 0.25),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.accessible_forward_rounded,
            size: 46,
            color: ringColor,
          ),
          const SizedBox(height: 4),
          const Text(
            'SANAD',
            style: TextStyle(
              color: SanadColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _DistanceBadge extends StatelessWidget {
  const _DistanceBadge({
    required this.label,
    required this.distanceCm,
    required this.icon,
  });

  final String label;
  final int distanceCm;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final zoneColor = SensorReadings.colorFor(distanceCm);

    return Container(
      constraints: const BoxConstraints(minWidth: 100),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: zoneColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: zoneColor, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: zoneColor),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: zoneColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$distanceCm cm',
            style: const TextStyle(
              color: SanadColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
