import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/flip_clock_card.dart';
import '../widgets/syllabus_submit_sheet.dart';

class ClockFocusScreen extends ConsumerStatefulWidget {
  final FlipPalette palette;
  const ClockFocusScreen({super.key, required this.palette});

  @override
  ConsumerState<ClockFocusScreen> createState() => _ClockFocusScreenState();
}

class _ClockFocusScreenState extends ConsumerState<ClockFocusScreen> {
  late DateTime _now;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String?>(
      appProvider.select((st) => st.pendingChecklistSubjectId),
      (prev, next) {
        if (next != null && next != prev && mounted) {
          showSyllabusSubmitSheet(context, subjectId: next);
        }
      },
    );
    final state = ref.watch(appProvider);
    final notifier = ref.read(appProvider.notifier);
    final s = AppStrings(state.settings.language);
    final p = widget.palette;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final isTimerMode = state.phase != TimerPhase.idle;
    final subject = state.selectedSubject;
    final todayShift = state.todayShift;

    // Prepare flip card text values
    String leftValue;
    String rightValue;
    String leftTop;
    String rightTop;
    String leftBottom;
    String rightBottom;
    Color? accentBar;

    if (!isTimerMode) {
      final hour24 = _now.hour;
      final displayHour = state.settings.use24HourClock
          ? hour24
          : (hour24 % 12 == 0 ? 12 : hour24 % 12);
      leftValue = displayHour.toString().padLeft(2, '0');
      rightValue = _now.minute.toString().padLeft(2, '0');
      leftTop = DateFormat('MM/dd/yy').format(_now);
      rightTop = s.weekdayName(_now.weekday);
      leftBottom = state.settings.use24HourClock
          ? '24H'
          : (hour24 >= 12 ? 'PM' : 'AM');
      rightBottom = _now.second.toString().padLeft(2, '0');
      accentBar = null;
    } else {
      final mins = (state.remainingSeconds ~/ 60).clamp(0, 999);
      final secs = state.remainingSeconds % 60;
      leftValue = mins.toString().padLeft(2, '0');
      rightValue = secs.toString().padLeft(2, '0');
      leftTop = _phaseLabel(state.phase, s);
      rightTop = state.phase == TimerPhase.exercise
          ? s.modeExercise
          : subject.displayName(state.settings.language);
      leftBottom = state.isRunning ? 'RUN' : 'PAUSE';
      rightBottom = '${state.completedRoundsInCycle}/4';
      accentBar = state.phase == TimerPhase.focus
          ? subject.color
          : (state.phase == TimerPhase.exercise
              ? const Color(0xFFC28B37)
              : p.accent);
    }

    final todayPct = state.goal.dailyMinutes > 0
        ? (state.todayStudyMinutes / state.goal.dailyMinutes).clamp(0.0, 1.0)
        : 0.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isLandscape ? 20 : 16,
        isLandscape ? 14 : 16,
        isLandscape ? 10 : 16,
        isLandscape ? 12 : 10,
      ),
      child: Column(
        children: [
          // Top compact status bar (minimal, unobtrusive)
          Row(
            children: [
              _InfoChip(
                palette: p,
                icon: Icons.work_outline_rounded,
                text: s.shiftLabel(todayShift.type),
                onTap: () => notifier.setTab(1),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _GoalMiniPill(
                  palette: p,
                  label:
                      '${state.todayStudyMinutes}/${state.goal.dailyMinutes} ${s.minutesUnit}',
                  progress: todayPct,
                  accent: subject.color,
                  onTap: () => notifier.setTab(2),
                ),
              ),
              if (state.currentStreakDays > 0) ...[
                const SizedBox(width: 8),
                _InfoChip(
                  palette: p,
                  icon: Icons.local_fire_department_rounded,
                  iconColor: const Color(0xFFD96B3A),
                  text: '${state.currentStreakDays}',
                  onTap: () => notifier.setTab(3),
                ),
              ],
            ],
          ),
          SizedBox(height: isLandscape ? 12 : 16),

          // Main Flip Clock Cards (exact 2-card layout from reference image!)
          Expanded(
            child: isLandscape
                ? Row(
                    children: [
                      Expanded(
                        child: FlipClockCard(
                          value: leftValue,
                          topLabel: leftTop,
                          bottomLeftLabel: leftBottom,
                          palette: p,
                          accentIndicator: accentBar,
                          onTap: isTimerMode
                              ? notifier.togglePause
                              : () => notifier.startFocus(),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: FlipClockCard(
                          value: rightValue,
                          topLabel: rightTop,
                          bottomRightLabel: rightBottom,
                          palette: p,
                          accentIndicator: accentBar,
                          onTap: isTimerMode
                              ? notifier.togglePause
                              : () => notifier.startFocus(),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Expanded(
                        child: FlipClockCard(
                          value: leftValue,
                          topLabel: leftTop,
                          bottomLeftLabel: leftBottom,
                          palette: p,
                          accentIndicator: accentBar,
                          onTap: isTimerMode
                              ? notifier.togglePause
                              : () => notifier.startFocus(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: FlipClockCard(
                          value: rightValue,
                          topLabel: rightTop,
                          bottomRightLabel: rightBottom,
                          palette: p,
                          accentIndicator: accentBar,
                          onTap: isTimerMode
                              ? notifier.togglePause
                              : () => notifier.startFocus(),
                        ),
                      ),
                    ],
                  ),
          ),

          SizedBox(height: isLandscape ? 10 : 14),

          // Compact Control Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Subject Selector Pill
                _ActionPill(
                  palette: p,
                  icon: Icons.menu_book_rounded,
                  dotColor: subject.color,
                  label: subject.displayName(state.settings.language),
                  onTap: () => _showSubjectPicker(context, state, notifier, s, p),
                ),
                const SizedBox(width: 8),

                // Primary Start / Pause / Resume Pill
                _ActionPill(
                  palette: p,
                  primary: true,
                  icon: state.isRunning
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  label: !isTimerMode
                      ? '${s.startFocus} (${state.settings.focusMinutes}m)'
                      : (state.isRunning ? s.pause : s.resume),
                  onTap: notifier.togglePause,
                ),
                const SizedBox(width: 8),

                if (!isTimerMode) ...[
                  // Exercise 15 min Pill
                  if (state.settings.exerciseReminderEnabled)
                    _ActionPill(
                      palette: p,
                      icon: Icons.fitness_center_rounded,
                      label: s.exercise15,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(s.exerciseHint),
                            duration: const Duration(seconds: 3),
                          ),
                        );
                        notifier.startExercise();
                      },
                    ),
                  if (state.settings.exerciseReminderEnabled)
                    const SizedBox(width: 8),

                  // Custom timer Pill
                  _ActionPill(
                    palette: p,
                    icon: Icons.timer_outlined,
                    label: s.customMinutes,
                    onTap: () => _showCustomTimerDialog(context, notifier, s, p),
                  ),
                  const SizedBox(width: 8),
                  // Quick Syllabus Checklist Submit Pill
                  _ActionPill(
                    palette: p,
                    icon: Icons.checklist_rounded,
                    label: s.syllabusTitle,
                    onTap: () => showSyllabusSubmitSheet(
                      context,
                      subjectId: state.selectedSubjectId,
                    ),
                  ),
                ] else ...[
                  // Complete early
                  _ActionPill(
                    palette: p,
                    icon: Icons.check_rounded,
                    label: s.completeNow,
                    onTap: notifier.completeCurrentPhaseNow,
                  ),
                  const SizedBox(width: 8),
                  // Reset back to Clock
                  _ActionPill(
                    palette: p,
                    icon: Icons.refresh_rounded,
                    label: s.reset,
                    onTap: notifier.resetToClock,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _phaseLabel(TimerPhase phase, AppStrings s) {
    switch (phase) {
      case TimerPhase.idle:
        return s.modeClock;
      case TimerPhase.focus:
        return s.modeFocus;
      case TimerPhase.shortBreak:
        return s.modeShortBreak;
      case TimerPhase.longBreak:
        return s.modeLongBreak;
      case TimerPhase.exercise:
        return s.modeExercise;
    }
  }

  void _showSubjectPicker(
    BuildContext context,
    AppState state,
    AppNotifier notifier,
    AppStrings s,
    FlipPalette p,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: p.card,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.subtleText.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                s.selectSubject,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: p.digit,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: state.subjects.map((subj) {
                  final selected = subj.id == state.selectedSubjectId;
                  return ChoiceChip(
                    selected: selected,
                    onSelected: (_) {
                      notifier.selectSubject(subj.id);
                      Navigator.pop(ctx);
                    },
                    avatar: CircleAvatar(
                      backgroundColor: subj.color,
                      radius: 6,
                    ),
                    label: Text(subj.displayName(state.settings.language)),
                    selectedColor: p.pillActiveBg,
                    backgroundColor: p.pillItemBg,
                    labelStyle: TextStyle(
                      color: selected ? p.pillActiveIcon : p.digit,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide.none,
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCustomTimerDialog(
    BuildContext context,
    AppNotifier notifier,
    AppStrings s,
    FlipPalette p,
  ) {
    final presets = [15, 25, 45, 50, 60, 90];
    final controller = TextEditingController(text: '45');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.card,
        title: Text(s.customMinutes, style: TextStyle(color: p.digit)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: presets
                  .map(
                    (m) => ActionChip(
                      label: Text('$m ${s.minutesUnit}'),
                      backgroundColor: p.pillItemBg,
                      labelStyle: TextStyle(
                        color: p.digit,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                      onPressed: () {
                        Navigator.pop(ctx);
                        notifier.startFocus(customMinutes: m);
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: s.minutesUnit,
                filled: true,
                fillColor: p.pillItemBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: p.pillActiveBg,
              foregroundColor: p.pillActiveIcon,
            ),
            onPressed: () {
              final mins = int.tryParse(controller.text.trim()) ?? 25;
              Navigator.pop(ctx);
              notifier.startFocus(customMinutes: mins.clamp(1, 180));
            },
            child: Text(s.startFocus),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final FlipPalette palette;
  final IconData icon;
  final Color? iconColor;
  final String text;
  final VoidCallback onTap;

  const _InfoChip({
    required this.palette,
    required this.icon,
    this.iconColor,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: iconColor ?? palette.subtleText),
              const SizedBox(width: 5),
              Text(
                text,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.digit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalMiniPill extends StatelessWidget {
  final FlipPalette palette;
  final String label;
  final double progress;
  final Color accent;
  final VoidCallback onTap;

  const _GoalMiniPill({
    required this.palette,
    required this.label,
    required this.progress,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: palette.pillItemBg,
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: palette.digit,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  final FlipPalette palette;
  final IconData icon;
  final String label;
  final Color? dotColor;
  final bool primary;
  final VoidCallback onTap;

  const _ActionPill({
    required this.palette,
    required this.icon,
    required this.label,
    this.dotColor,
    this.primary = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = primary ? palette.pillActiveBg : palette.card;
    final fg = primary ? palette.pillActiveIcon : palette.digit;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(24),
      elevation: primary ? 1 : 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
              ] else ...[
                Icon(icon, size: 17, color: fg),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
