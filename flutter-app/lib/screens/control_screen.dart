import 'package:flutter/material.dart';
import '../models/wheelchair_state.dart';
import '../services/mock_wheelchair_controller.dart';
import '../theme/sanad_theme.dart';

/// Screen 2: Control — Hold-to-move directional pad, huge red STOP, voice control UI (v1), fixed safe speed.
class ControlScreen extends StatelessWidget {
  const ControlScreen({
    super.key,
    required this.controller,
  });

  final MockWheelchairController controller;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final s = controller.strings;
    final canMove = state.usbConnected &&
        state.status != SystemStatus.stopped &&
        state.status != SystemStatus.error;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Fixed safe speed chip + Dead-man hint
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: SanadColors.cardSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SanadColors.cardBorder),
          ),
          child: Row(
            children: [
              const Icon(Icons.touch_app_rounded,
                  color: SanadColors.neonCyan, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.holdToMoveHint,
                      style: const TextStyle(
                        color: SanadColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${s.fixedSpeedTitle}: ${s.fixedSpeedValue}',
                      style: const TextStyle(
                        color: SanadColors.neonCyan,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Directional Pad (Hold-to-Move / Dead-man switch)
        Center(
          child: Column(
            children: [
              _HoldDirectionButton(
                label: s.dirForward,
                icon: Icons.keyboard_arrow_up_rounded,
                isActive: state.direction == MovementDirection.forward,
                enabled: canMove,
                onPressStart: () =>
                    controller.startMove(MovementDirection.forward),
                onPressEnd: controller.releaseMove,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _HoldDirectionButton(
                    label: s.dirLeft,
                    icon: Icons.keyboard_arrow_left_rounded,
                    isActive: state.direction == MovementDirection.left,
                    enabled: canMove,
                    onPressStart: () =>
                        controller.startMove(MovementDirection.left),
                    onPressEnd: controller.releaseMove,
                  ),
                  const SizedBox(width: 12),
                  // Center indicator
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: SanadColors.cardSurface,
                      border: Border.all(
                        color: state.direction == MovementDirection.stop
                            ? SanadColors.cardBorder
                            : SanadColors.neonCyan,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.accessible_forward_rounded,
                        size: 36,
                        color: state.direction == MovementDirection.stop
                            ? SanadColors.textSecondary
                            : SanadColors.neonCyan,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _HoldDirectionButton(
                    label: s.dirRight,
                    icon: Icons.keyboard_arrow_right_rounded,
                    isActive: state.direction == MovementDirection.right,
                    enabled: canMove,
                    onPressStart: () =>
                        controller.startMove(MovementDirection.right),
                    onPressEnd: controller.releaseMove,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _HoldDirectionButton(
                label: s.dirBackward,
                icon: Icons.keyboard_arrow_down_rounded,
                isActive: state.direction == MovementDirection.backward,
                enabled: canMove,
                onPressStart: () =>
                    controller.startMove(MovementDirection.backward),
                onPressEnd: controller.releaseMove,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Huge Red Emergency STOP button
        SizedBox(
          height: 76,
          child: ElevatedButton.icon(
            onPressed: controller.triggerEmergencyStop,
            style: ElevatedButton.styleFrom(
              backgroundColor: SanadColors.dangerRed,
              foregroundColor: SanadColors.textPrimary,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            icon: const Icon(Icons.pan_tool_rounded, size: 32),
            label: Text(
              s.stopButtonLabel,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ),

        // Resume button when in STOPPED state
        if (state.status == SystemStatus.stopped) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 54,
            child: OutlinedButton.icon(
              onPressed: controller.resumeFromStop,
              style: OutlinedButton.styleFrom(
                foregroundColor: SanadColors.readyGreen,
                side: const BorderSide(color: SanadColors.readyGreen, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 26),
              label: Text(
                s.resumeLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],

        const SizedBox(height: 16),

        // Voice Control Card (UI + Listening state + Mock simulation chips)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      state.isVoiceListening
                          ? Icons.graphic_eq_rounded
                          : Icons.mic_none_rounded,
                      color: state.isVoiceListening
                          ? SanadColors.neonCyan
                          : SanadColors.primaryBlue,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.voiceControlTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (state.lastVoiceTranscript != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: SanadColors.primaryBlue.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          state.lastVoiceTranscript!,
                          style: const TextStyle(
                            color: SanadColors.neonCyan,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 58,
                  child: ElevatedButton.icon(
                    onPressed: controller.toggleVoiceListening,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: state.isVoiceListening
                          ? SanadColors.neonCyan
                          : SanadColors.primaryBlue,
                      foregroundColor: state.isVoiceListening
                          ? SanadColors.navyBackground
                          : SanadColors.textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: Icon(
                      state.isVoiceListening
                          ? Icons.mic_rounded
                          : Icons.mic_none_rounded,
                      size: 26,
                    ),
                    label: Text(
                      state.isVoiceListening
                          ? s.voiceStopListening
                          : s.voiceTapToListen,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (state.voiceErrorMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    state.voiceErrorMessage!,
                    style: const TextStyle(
                      color: SanadColors.warningAmber,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (state.isVoiceListening) ...[
                  const SizedBox(height: 10),
                  Text(
                    s.voiceListening,
                    style: const TextStyle(
                      color: SanadColors.neonCyan,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.voiceSimulateHint,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _VoiceMockChip(
                        label: s.dirForward,
                        onTap: () => controller.simulateVoiceCommand(
                            MovementDirection.forward, s.dirForward),
                      ),
                      _VoiceMockChip(
                        label: s.dirBackward,
                        onTap: () => controller.simulateVoiceCommand(
                            MovementDirection.backward, s.dirBackward),
                      ),
                      _VoiceMockChip(
                        label: s.dirLeft,
                        onTap: () => controller.simulateVoiceCommand(
                            MovementDirection.left, s.dirLeft),
                      ),
                      _VoiceMockChip(
                        label: s.dirRight,
                        onTap: () => controller.simulateVoiceCommand(
                            MovementDirection.right, s.dirRight),
                      ),
                      _VoiceMockChip(
                        label: s.dirStop,
                        isDanger: true,
                        onTap: () => controller.simulateVoiceCommand(
                            MovementDirection.stop, s.dirStop),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Draft protocol TX preview
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: SanadColors.cardSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SanadColors.cardBorder),
          ),
          child: Row(
            children: [
              Text(
                '${s.lastCommandLabel}:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Spacer(),
              Text(
                'TX: ${state.lastCommand}',
                style: const TextStyle(
                  color: SanadColors.neonCyan,
                  fontFamily: 'monospace',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HoldDirectionButton extends StatelessWidget {
  const _HoldDirectionButton({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.enabled,
    required this.onPressStart,
    required this.onPressEnd,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final bool enabled;
  final VoidCallback onPressStart;
  final VoidCallback onPressEnd;

  @override
  Widget build(BuildContext context) {
    final bgColor = !enabled
        ? SanadColors.cardSurface.withValues(alpha: 0.5)
        : (isActive ? SanadColors.neonCyan : SanadColors.primaryBlue);
    final fgColor = !enabled
        ? SanadColors.textSecondary.withValues(alpha: 0.5)
        : (isActive ? SanadColors.navyBackground : SanadColors.textPrimary);

    return Listener(
      onPointerDown: (_) => onPressStart(),
      onPointerUp: (_) => onPressEnd(),
      onPointerCancel: (_) => onPressEnd(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: 96,
        height: 82,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isActive ? SanadColors.textPrimary : SanadColors.neonCyan.withValues(alpha: 0.4),
            width: isActive ? 2.5 : 1.5,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: SanadColors.neonCyan.withValues(alpha: 0.45),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ]
              : const [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: fgColor, size: 36),
            Text(
              label,
              style: TextStyle(
                color: fgColor,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceMockChip extends StatelessWidget {
  const _VoiceMockChip({
    required this.label,
    required this.onTap,
    this.isDanger = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          color: isDanger ? SanadColors.dangerRed : SanadColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      backgroundColor: isDanger
          ? SanadColors.dangerRed.withValues(alpha: 0.16)
          : SanadColors.navyBackground,
      side: BorderSide(
        color: isDanger ? SanadColors.dangerRed : SanadColors.primaryBlue,
      ),
      onPressed: onTap,
    );
  }
}
