import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class RoutineScreen extends ConsumerWidget {
  final FlipPalette palette;
  const RoutineScreen({super.key, required this.palette});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appProvider);
    final notifier = ref.read(appProvider.notifier);
    final s = AppStrings(state.settings.language);
    final p = palette;
    final today = DateTime.now().weekday;

    // Order starting Saturday (6, 7, 1, 2, 3, 4, 5) just like the PDF table!
    const dayOrder = [6, 7, 1, 2, 3, 4, 5];

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      children: [
        Text(
          s.routineTitle,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: p.digit,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          s.routineSubtitle,
          style: TextStyle(fontSize: 13, color: p.subtleText),
        ),
        const SizedBox(height: 14),

        // Daily pre-study exercise tip card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.fitness_center_rounded, color: p.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  s.exerciseHint,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: p.digit,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        ...dayOrder.map((wd) {
          final shift = state.shiftForWeekday(wd);
          final isToday = wd == today;
          final badgeColor = _shiftColor(shift.type);
          final slots = shift.computedFreeSlots(state.settings.language);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: p.card,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => _showEditShiftSheet(context, shift, notifier, s, p),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: isToday
                        ? Border.all(color: p.accent, width: 1.8)
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            s.weekdayName(wd),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: p.digit,
                            ),
                          ),
                          if (isToday) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: p.accent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                s.isBn ? 'আজ' : 'TODAY',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              shift.type == ShiftType.dayOff
                                  ? s.shiftLabel(shift.type)
                                  : '${s.shiftLabel(shift.type)} • ${shift.startTime}-${shift.endTime}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        shift.plannedNote(state.settings.language),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: p.digit.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: slots
                            .map(
                              (slot) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: p.pillItemBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.schedule_rounded,
                                      size: 12.5,
                                      color: p.subtleText,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      slot,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: p.subtleText,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),

        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.cardSoft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            s.ntrcaTip,
            style: TextStyle(
              fontSize: 12.5,
              color: p.subtleText,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Color _shiftColor(ShiftType type) {
    switch (type) {
      case ShiftType.morning:
        return const Color(0xFF3F6694);
      case ShiftType.evening:
        return const Color(0xFF6B5B95);
      case ShiftType.doubleDuty:
        return const Color(0xFFB85D43);
      case ShiftType.dayOff:
        return const Color(0xFF2D8A68);
    }
  }

  void _showEditShiftSheet(
    BuildContext context,
    ShiftModel shift,
    AppNotifier notifier,
    AppStrings s,
    FlipPalette p,
  ) {
    var selectedType = shift.type;
    final startCtrl = TextEditingController(text: shift.startTime);
    final endCtrl = TextEditingController(text: shift.endTime);

    showModalBottomSheet(
      context: context,
      backgroundColor: p.card,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${s.editShift} • ${s.weekdayName(shift.weekday)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: p.digit,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ShiftType.values.map((t) {
                  final sel = t == selectedType;
                  return ChoiceChip(
                    label: Text(s.shiftLabel(t)),
                    selected: sel,
                    selectedColor: p.pillActiveBg,
                    backgroundColor: p.pillItemBg,
                    labelStyle: TextStyle(
                      color: sel ? p.pillActiveIcon : p.digit,
                      fontWeight: FontWeight.w700,
                    ),
                    side: BorderSide.none,
                    onSelected: (_) {
                      setSheetState(() {
                        selectedType = t;
                        if (t == ShiftType.morning) {
                          startCtrl.text = '07:00';
                          endCtrl.text = '15:00';
                        } else if (t == ShiftType.evening) {
                          startCtrl.text = '15:00';
                          endCtrl.text = '23:00';
                        } else if (t == ShiftType.doubleDuty) {
                          startCtrl.text = '07:00';
                          endCtrl.text = '21:00';
                        } else {
                          startCtrl.text = '';
                          endCtrl.text = '';
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              if (selectedType != ShiftType.dayOff) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: startCtrl,
                        decoration: InputDecoration(
                          labelText: s.isBn ? 'শুরু (HH:MM)' : 'Start (HH:MM)',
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
                        controller: endCtrl,
                        decoration: InputDecoration(
                          labelText: s.isBn ? 'শেষ (HH:MM)' : 'End (HH:MM)',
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
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: p.pillActiveBg,
                    foregroundColor: p.pillActiveIcon,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    notifier.updateShift(
                      shift.copyWith(
                        type: selectedType,
                        startTime: startCtrl.text.trim(),
                        endTime: endCtrl.text.trim(),
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: Text(s.save),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
