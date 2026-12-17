import 'package:flutter/material.dart';
import '../services/mock_wheelchair_controller.dart';
import '../theme/sanad_theme.dart';
import '../widgets/warning_banner.dart';
import 'control_screen.dart';
import 'dashboard_screen.dart';
import 'sensors_screen.dart';
import 'system_screen.dart';

/// Main 4-tab shell with bilingual toggle (AR/EN) and persistent top warning bar.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
  });

  final MockWheelchairController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final s = widget.controller.strings;
        final state = widget.controller.state;

        final screens = [
          DashboardScreen(controller: widget.controller),
          ControlScreen(controller: widget.controller),
          SensorsScreen(controller: widget.controller),
          SystemScreen(controller: widget.controller),
        ];

        return Directionality(
          textDirection: s.textDirection,
          child: Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: SanadColors.primaryBlue.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: SanadColors.neonCyan),
                    ),
                    child: const Icon(
                      Icons.accessible_forward_rounded,
                      color: SanadColors.neonCyan,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.appName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        s.appSubtitle,
                        style: const TextStyle(
                          color: SanadColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: OutlinedButton.icon(
                    onPressed: widget.controller.toggleLanguage,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: SanadColors.neonCyan,
                      side: const BorderSide(color: SanadColors.neonCyan),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(56, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.translate_rounded, size: 16),
                    label: Text(
                      s.langToggleLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                WarningBanner(state: state, strings: s),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: screens,
                  ),
                ),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.dashboard_outlined),
                  selectedIcon: const Icon(Icons.dashboard_rounded),
                  label: s.navDashboard,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.gamepad_outlined),
                  selectedIcon: const Icon(Icons.gamepad_rounded),
                  label: s.navControl,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.sensors_outlined),
                  selectedIcon: const Icon(Icons.sensors_rounded),
                  label: s.navSensors,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings_rounded),
                  label: s.navSystem,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
