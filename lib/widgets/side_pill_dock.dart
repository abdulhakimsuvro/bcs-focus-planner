import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Floating 5-icon pill dock modeled directly after the right-side rail in the reference layout.
/// Automatically renders vertically in landscape and horizontally in portrait.
class SidePillDock extends StatelessWidget {
  final int activeIndex;
  final FlipPalette palette;
  final bool vertical;
  final VoidCallback onSettings;
  final VoidCallback onRoutine;
  final VoidCallback onClock;
  final VoidCallback onGoalsReports;
  final VoidCallback onTheme;
  final List<String> tooltips;

  const SidePillDock({
    super.key,
    required this.activeIndex,
    required this.palette,
    required this.vertical,
    required this.onSettings,
    required this.onRoutine,
    required this.onClock,
    required this.onGoalsReports,
    required this.onTheme,
    required this.tooltips,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _DockButton(
        icon: Icons.tune_rounded,
        tooltip: tooltips[0],
        selected: false,
        palette: palette,
        onTap: onSettings,
      ),
      _DockButton(
        icon: Icons.grid_view_rounded,
        tooltip: tooltips[1],
        selected: activeIndex == 1,
        palette: palette,
        onTap: onRoutine,
      ),
      _DockButton(
        icon: Icons.alarm_rounded,
        tooltip: tooltips[2],
        selected: activeIndex == 0,
        palette: palette,
        onTap: onClock,
      ),
      _DockButton(
        icon: Icons.bar_chart_rounded,
        tooltip: tooltips[3],
        selected: activeIndex == 2 || activeIndex == 3,
        palette: palette,
        onTap: onGoalsReports,
      ),
      _DockButton(
        icon: Icons.checkroom_rounded,
        tooltip: tooltips[4],
        selected: false,
        palette: palette,
        onTap: onTheme,
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: vertical ? 7 : 10,
        vertical: vertical ? 10 : 7,
      ),
      decoration: BoxDecoration(
        color: palette.pillBg,
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: palette.brightness == Brightness.dark ? 0.3 : 0.07,
            ),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: _withSpacing(items, vertical: true),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _withSpacing(items, vertical: false),
            ),
    );
  }

  List<Widget> _withSpacing(List<Widget> widgets, {required bool vertical}) {
    final result = <Widget>[];
    for (var i = 0; i < widgets.length; i++) {
      result.add(widgets[i]);
      if (i != widgets.length - 1) {
        result.add(SizedBox(width: vertical ? 0 : 8, height: vertical ? 8 : 0));
      }
    }
    return result;
  }
}

class _DockButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool selected;
  final FlipPalette palette;
  final VoidCallback onTap;

  const _DockButton({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected ? palette.pillActiveBg : palette.pillItemBg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              icon,
              size: 21,
              color: selected ? palette.pillActiveIcon : palette.pillIcon,
            ),
          ),
        ),
      ),
    );
  }
}
