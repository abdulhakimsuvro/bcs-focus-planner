import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../l10n/strings.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class GoalsReportsScreen extends ConsumerStatefulWidget {
  final FlipPalette palette;
  final int initialSegment; // 0 = Goals, 1 = Mock Tests, 2 = Reports
  const GoalsReportsScreen({
    super.key,
    required this.palette,
    this.initialSegment = 0,
  });

  @override
  ConsumerState<GoalsReportsScreen> createState() => _GoalsReportsScreenState();
}

class _GoalsReportsScreenState extends ConsumerState<GoalsReportsScreen> {
  late int _segment;

  @override
  void initState() {
    super.initState();
    _segment = widget.initialSegment;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appProvider);
    final notifier = ref.read(appProvider.notifier);
    final s = AppStrings(state.settings.language);
    final p = widget.palette;

    return Column(
      children: [
        // Top segmented pill bar
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                _SegBtn(
                  label: s.isBn ? 'লক্ষ্য' : 'Goals',
                  selected: _segment == 0,
                  palette: p,
                  onTap: () => setState(() => _segment = 0),
                ),
                _SegBtn(
                  label: s.isBn ? 'মক' : 'Mocks',
                  selected: _segment == 1,
                  palette: p,
                  onTap: () => setState(() => _segment = 1),
                ),
                _SegBtn(
                  label: s.syllabusTitle,
                  selected: _segment == 2,
                  palette: p,
                  onTap: () => setState(() => _segment = 2),
                ),
                _SegBtn(
                  label: s.isBn ? 'রিপোর্ট' : 'Reports',
                  selected: _segment == 3,
                  palette: p,
                  onTap: () => setState(() => _segment = 3),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _segment,
            children: [
              _GoalsTab(state: state, notifier: notifier, s: s, p: p),
              _MockTestsTab(state: state, notifier: notifier, s: s, p: p),
              _SyllabusTab(state: state, notifier: notifier, s: s, p: p),
              _ReportsTab(state: state, s: s, p: p),
            ],
          ),
        ),
      ],
    );
  }
}

class _SegBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final FlipPalette palette;
  final VoidCallback onTap;

  const _SegBtn({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? palette.pillActiveBg : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: selected ? palette.pillActiveIcon : palette.subtleText,
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalsTab extends StatelessWidget {
  final AppState state;
  final AppNotifier notifier;
  final AppStrings s;
  final FlipPalette p;

  const _GoalsTab({
    required this.state,
    required this.notifier,
    required this.s,
    required this.p,
  });

  @override
  Widget build(BuildContext context) {
    final dailyDone = state.todayStudyMinutes;
    final dailyTarget = state.goal.dailyMinutes;
    final dailyPct =
        dailyTarget > 0 ? (dailyDone / dailyTarget).clamp(0.0, 1.0) : 0.0;

    final weeklyDone = state.thisWeekStudyMinutes;
    final weeklyTarget = state.goal.weeklyMinutes;
    final weeklyPct =
        weeklyTarget > 0 ? (weeklyDone / weeklyTarget).clamp(0.0, 1.0) : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        _GoalCard(
          palette: p,
          title: s.todayTarget,
          subtitle:
              '${(dailyDone / 60).toStringAsFixed(1)} / ${(dailyTarget / 60).toStringAsFixed(1)} ${s.hoursUnit} ($dailyDone/$dailyTarget ${s.minutesUnit})',
          progress: dailyPct,
          color: p.accent,
        ),
        const SizedBox(height: 12),
        _GoalCard(
          palette: p,
          title: s.weeklyTarget,
          subtitle:
              '${(weeklyDone / 60).toStringAsFixed(1)} / ${(weeklyTarget / 60).toStringAsFixed(1)} ${s.hoursUnit}',
          progress: weeklyPct,
          color: const Color(0xFF3F6694),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: p.pillActiveBg,
              foregroundColor: p.pillActiveIcon,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: () => _showEditGoals(context),
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: Text(s.editGoals),
          ),
        ),
      ],
    );
  }

  void _showEditGoals(BuildContext context) {
    final dailyCtrl =
        TextEditingController(text: (state.goal.dailyMinutes ~/ 60).toString());
    final weeklyCtrl =
        TextEditingController(text: (state.goal.weeklyMinutes ~/ 60).toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.card,
        title: Text(s.editGoals, style: TextStyle(color: p.digit)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: dailyCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '${s.todayTarget} (${s.hoursUnit})',
                filled: true,
                fillColor: p.pillItemBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: weeklyCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '${s.weeklyTarget} (${s.hoursUnit})',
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
              final d = (int.tryParse(dailyCtrl.text.trim()) ?? 3).clamp(1, 16);
              final w =
                  (int.tryParse(weeklyCtrl.text.trim()) ?? 18).clamp(1, 100);
              notifier.updateGoal(
                GoalModel(dailyMinutes: d * 60, weeklyMinutes: w * 60),
              );
              Navigator.pop(ctx);
            },
            child: Text(s.save),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final FlipPalette palette;
  final String title;
  final String subtitle;
  final double progress;
  final Color color;

  const _GoalCard({
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).round();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: palette.digit,
                ),
              ),
              const Spacer(),
              Text(
                '$pct%',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: palette.subtleText,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: palette.pillItemBg,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _MockTestsTab extends StatelessWidget {
  final AppState state;
  final AppNotifier notifier;
  final AppStrings s;
  final FlipPalette p;

  const _MockTestsTab({
    required this.state,
    required this.notifier,
    required this.s,
    required this.p,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: p.pillActiveBg,
              foregroundColor: p.pillActiveIcon,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: () => _showAddMockDialog(context),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(s.addMockTest),
          ),
        ),
        const SizedBox(height: 14),
        if (state.mockTests.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              s.noMockTests,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.subtleText, fontSize: 14),
            ),
          )
        else
          ...state.mockTests.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: p.card,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: (m.category == 'BCS'
                                    ? const Color(0xFF3D6B59)
                                    : const Color(0xFF6B5B95))
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            m.category,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: m.category == 'BCS'
                                  ? const Color(0xFF3D6B59)
                                  : const Color(0xFF6B5B95),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('dd MMM yyyy').format(m.date),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: p.subtleText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${m.score.toStringAsFixed(m.score % 1 == 0 ? 0 : 1)} / ${m.totalMarks.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: p.digit,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline_rounded,
                              size: 19, color: p.subtleText),
                          onPressed: () => notifier.deleteMockTest(m.id),
                        ),
                      ],
                    ),
                    if (m.weakTopics.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${s.weakTopics}: ${m.weakTopics}',
                        style: TextStyle(
                          fontSize: 13,
                          color: p.digit.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _showAddMockDialog(BuildContext context) {
    var category = 'BCS';
    final scoreCtrl = TextEditingController();
    final totalCtrl = TextEditingController(text: '200');
    final weakCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: p.card,
          title: Text(s.addMockTest, style: TextStyle(color: p.digit)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: ['BCS', 'NTRCA'].map((cat) {
                    final sel = category == cat;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Center(child: Text(cat)),
                          selected: sel,
                          selectedColor: p.pillActiveBg,
                          backgroundColor: p.pillItemBg,
                          labelStyle: TextStyle(
                            color: sel ? p.pillActiveIcon : p.digit,
                            fontWeight: FontWeight.w700,
                          ),
                          side: BorderSide.none,
                          onSelected: (_) => setD(() {
                            category = cat;
                            totalCtrl.text = cat == 'BCS' ? '200' : '100';
                          }),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: scoreCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: s.score,
                          filled: true,
                          fillColor: p.pillItemBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: totalCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: s.totalMarks,
                          filled: true,
                          fillColor: p.pillItemBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: weakCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: s.weakTopics,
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
                final sc = double.tryParse(scoreCtrl.text.trim()) ?? 0;
                final tot = double.tryParse(totalCtrl.text.trim()) ?? 100;
                notifier.addMockTest(
                  MockTestModel(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    date: DateTime.now(),
                    category: category,
                    score: sc,
                    totalMarks: tot,
                    weakTopics: weakCtrl.text.trim(),
                  ),
                );
                Navigator.pop(ctx);
              },
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportsTab extends StatelessWidget {
  final AppState state;
  final AppStrings s;
  final FlipPalette p;

  const _ReportsTab({
    required this.state,
    required this.s,
    required this.p,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final studySessions =
        state.sessions.where((e) => !e.isExercise && e.completed).toList();

    // Last 7 days minutes
    final dayLabels = <String>[];
    final dayMinutes = <int>[];
    for (var i = 6; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      dayLabels.add(s.weekdayShort(d.weekday));
      final mins = studySessions
          .where((sess) =>
              sess.startedAt.year == d.year &&
              sess.startedAt.month == d.month &&
              sess.startedAt.day == d.day)
          .fold(0, (sum, sess) => sum + sess.durationMinutes);
      dayMinutes.add(mins);
    }

    // Subject breakdown (last 7 days)
    final cutoff = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 6));
    final bySubject = <String, int>{};
    for (final sess in studySessions) {
      if (!sess.startedAt.isBefore(cutoff)) {
        bySubject[sess.subjectId] =
            (bySubject[sess.subjectId] ?? 0) + sess.durationMinutes;
      }
    }
    final total7d = bySubject.values.fold(0, (a, b) => a + b);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: _StatTile(
                palette: p,
                icon: Icons.local_fire_department_rounded,
                iconColor: const Color(0xFFD96B3A),
                value: '${state.currentStreakDays} ${s.daysUnit}',
                label: s.streakLabel,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatTile(
                palette: p,
                icon: Icons.schedule_rounded,
                iconColor: p.accent,
                value: '${(total7d / 60).toStringAsFixed(1)} ${s.hoursUnit}',
                label: s.totalStudy,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatTile(
                palette: p,
                icon: Icons.check_circle_outline_rounded,
                iconColor: const Color(0xFF3F6694),
                value: '${studySessions.length}',
                label: s.sessionsCount,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 7-day bar chart
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.last7Days,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: p.digit,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 150,
                child: CustomPaint(
                  painter: _BarChartPainter(
                    values: dayMinutes,
                    labels: dayLabels,
                    barColor: p.accent,
                    bgColor: p.pillItemBg,
                    textColor: p.subtleText,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Subject breakdown
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.bySubject,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: p.digit,
                ),
              ),
              const SizedBox(height: 12),
              if (bySubject.isEmpty)
                Text(
                  s.noSessions,
                  style: TextStyle(fontSize: 13.5, color: p.subtleText),
                )
              else
                ...state.subjects
                    .where((subj) => (bySubject[subj.id] ?? 0) > 0)
                    .map((subj) {
                  final mins = bySubject[subj.id] ?? 0;
                  final ratio = total7d > 0 ? mins / total7d : 0.0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: subj.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              subj.displayName(state.settings.language),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: p.digit,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '$mins ${s.minutesUnit}',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: p.subtleText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 7,
                            backgroundColor: p.pillItemBg,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(subj.color),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final FlipPalette palette;
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatTile({
    required this.palette,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: palette.digit,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: palette.subtleText),
          ),
        ],
      ),
    );
  }
}

class _SyllabusTab extends StatefulWidget {
  final AppState state;
  final AppNotifier notifier;
  final AppStrings s;
  final FlipPalette p;

  const _SyllabusTab({
    required this.state,
    required this.notifier,
    required this.s,
    required this.p,
  });

  @override
  State<_SyllabusTab> createState() => _SyllabusTabState();
}

class _SyllabusTabState extends State<_SyllabusTab> {
  String? _filterSubjectId;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final s = widget.s;
    final p = widget.p;

    final total = state.syllabusItems.length;
    final done = state.completedSyllabusCount;
    final ratio = total > 0 ? done / total : 0.0;

    final filtered = _filterSubjectId == null
        ? state.syllabusItems
        : state.syllabusItems
            .where((item) => item.subjectId == _filterSubjectId)
            .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        // Progress Summary Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    s.submitChecklistTitle,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: p.digit,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$done/$total',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: p.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: p.pillItemBg,
                  valueColor: AlwaysStoppedAnimation<Color>(p.accent),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Add Topic Button
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: p.pillActiveBg,
              foregroundColor: p.pillActiveIcon,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: () => _showAddTopicDialog(context),
            icon: const Icon(Icons.add_rounded, size: 19),
            label: Text(s.addSyllabusTopic),
          ),
        ),
        const SizedBox(height: 10),

        // Subject filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(s.isBn ? 'সব' : 'All'),
                  selected: _filterSubjectId == null,
                  selectedColor: p.pillActiveBg,
                  backgroundColor: p.card,
                  labelStyle: TextStyle(
                    color: _filterSubjectId == null ? p.pillActiveIcon : p.digit,
                    fontWeight: FontWeight.w700,
                  ),
                  side: BorderSide.none,
                  onSelected: (_) => setState(() => _filterSubjectId = null),
                ),
              ),
              ...state.subjects.map((subj) {
                final sel = _filterSubjectId == subj.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(subj.displayName(state.settings.language)),
                    selected: sel,
                    avatar: CircleAvatar(backgroundColor: subj.color, radius: 5),
                    selectedColor: p.pillActiveBg,
                    backgroundColor: p.card,
                    labelStyle: TextStyle(
                      color: sel ? p.pillActiveIcon : p.digit,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide.none,
                    onSelected: (_) => setState(() => _filterSubjectId = subj.id),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Checklist items
        ...filtered.map((item) {
          final subj = state.subjects.firstWhere(
            (x) => x.id == item.subjectId,
            orElse: () => state.subjects.first,
          );
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(18),
              ),
              child: CheckboxListTile(
                value: item.completed,
                activeColor: subj.color,
                onChanged: (_) => widget.notifier.toggleSyllabusItem(item.id),
                title: Text(
                  item.title(state.settings.language),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: p.digit,
                    decoration:
                        item.completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: subj.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      subj.displayName(state.settings.language),
                      style: TextStyle(fontSize: 11.5, color: p.subtleText),
                    ),
                  ],
                ),
                secondary: IconButton(
                  icon: Icon(Icons.delete_outline_rounded,
                      size: 18, color: p.subtleText),
                  onPressed: () => widget.notifier.deleteSyllabusItem(item.id),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showAddTopicDialog(BuildContext context) {
    final s = widget.s;
    final p = widget.p;
    final ctrl = TextEditingController();
    var subjId = _filterSubjectId ?? widget.state.selectedSubjectId;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: p.card,
          title: Text(s.addSyllabusTopic, style: TextStyle(color: p.digit)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: subjId,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: p.pillItemBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: widget.state.subjects
                    .map(
                      (subj) => DropdownMenuItem(
                        value: subj.id,
                        child: Text(
                            subj.displayName(widget.state.settings.language)),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setD(() => subjId = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                decoration: InputDecoration(
                  labelText: s.isBn ? 'টপিকের নাম' : 'Topic Title',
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
                widget.notifier.addSyllabusItem(
                  subjectId: subjId,
                  title: ctrl.text,
                );
                Navigator.pop(ctx);
              },
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  final List<int> values;
  final List<String> labels;
  final Color barColor;
  final Color bgColor;
  final Color textColor;

  _BarChartPainter({
    required this.values,
    required this.labels,
    required this.barColor,
    required this.bgColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = values.fold<int>(60, (m, v) => v > m ? v : m).toDouble();
    final count = values.length;
    final slotW = size.width / count;
    final barW = (slotW * 0.48).clamp(14.0, 32.0);
    final chartH = size.height - 26;

    final bgPaint = Paint()..color = bgColor;
    final barPaint = Paint()..color = barColor;

    for (var i = 0; i < count; i++) {
      final cx = slotW * i + slotW / 2;
      final left = cx - barW / 2;

      // Track pill
      final track = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, 4, barW, chartH - 8),
        const Radius.circular(8),
      );
      canvas.drawRRect(track, bgPaint);

      // Value bar
      final h = ((values[i] / maxVal) * (chartH - 8)).clamp(0.0, chartH - 8);
      if (h > 2) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(left, chartH - 4 - h, barW, h),
          const Radius.circular(8),
        );
        canvas.drawRRect(rect, barPaint);
      }

      // Day label
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, chartH + 4));
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter old) =>
      old.values != values || old.barColor != barColor;
}
