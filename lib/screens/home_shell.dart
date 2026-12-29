import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/strings.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/side_pill_dock.dart';
import 'clock_focus_screen.dart';
import 'goals_mock_screen.dart';
import 'routine_screen.dart';
import 'settings_sheet.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appProvider);
    final notifier = ref.read(appProvider.notifier);
    final p = FlipPalette.of(state.settings.themePreset);
    final s = AppStrings(state.settings.language);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final body = _buildTab(state.activeTab, p);
    final dock = SidePillDock(
      activeIndex: state.activeTab,
      palette: p,
      vertical: isLandscape,
      tooltips: [
        s.navSettings,
        s.navRoutine,
        s.navClock,
        s.navGoals,
        s.navTheme,
      ],
      onSettings: () => showSettingsSheet(context),
      onRoutine: () => notifier.setTab(1),
      onClock: () => notifier.setTab(0),
      onGoalsReports: () => notifier.setTab(2),
      onTheme: notifier.cycleTheme,
    );

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: isLandscape
            ? Row(
                children: [
                  Expanded(child: body),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Center(child: dock),
                  ),
                ],
              )
            : Column(
                children: [
                  Expanded(child: body),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12, top: 4),
                    child: Center(child: dock),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildTab(int tab, FlipPalette p) {
    switch (tab) {
      case 1:
        return RoutineScreen(palette: p);
      case 2:
        return GoalsReportsScreen(
          key: const ValueKey('goals'),
          palette: p,
          initialSegment: 0,
        );
      case 3:
        return GoalsReportsScreen(
          key: const ValueKey('reports'),
          palette: p,
          initialSegment: 3,
        );
      default:
        return ClockFocusScreen(palette: p);
    }
  }
}
