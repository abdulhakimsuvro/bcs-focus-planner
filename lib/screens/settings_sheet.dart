import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

void showSettingsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appProvider);
    final notifier = ref.read(appProvider.notifier);
    final settings = state.settings;
    final p = FlipPalette.of(settings.themePreset);
    final s = AppStrings(settings.language);

    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
                s.settingsTitle,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: p.digit,
                ),
              ),
              const SizedBox(height: 16),

              // Theme selector
              Text(
                s.themeLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: p.subtleText,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppThemePreset.values.map((preset) {
                  final pp = FlipPalette.of(preset);
                  final selected = settings.themePreset == preset;
                  return ChoiceChip(
                    selected: selected,
                    onSelected: (_) => notifier.updateSettings(
                      settings.copyWith(themePreset: preset),
                    ),
                    avatar: CircleAvatar(
                      backgroundColor: pp.background,
                      radius: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: pp.digit,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    label: Text(s.themeName(preset)),
                    selectedColor: p.pillActiveBg,
                    backgroundColor: p.pillItemBg,
                    labelStyle: TextStyle(
                      color: selected ? p.pillActiveIcon : p.digit,
                      fontWeight: FontWeight.w700,
                    ),
                    side: BorderSide.none,
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // Language toggle
              Text(
                s.languageLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: p.subtleText,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('বাংলা')),
                      selected: settings.language == AppLanguage.bn,
                      selectedColor: p.pillActiveBg,
                      backgroundColor: p.pillItemBg,
                      labelStyle: TextStyle(
                        color: settings.language == AppLanguage.bn
                            ? p.pillActiveIcon
                            : p.digit,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide.none,
                      onSelected: (_) => notifier.updateSettings(
                        settings.copyWith(language: AppLanguage.bn),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('English')),
                      selected: settings.language == AppLanguage.en,
                      selectedColor: p.pillActiveBg,
                      backgroundColor: p.pillItemBg,
                      labelStyle: TextStyle(
                        color: settings.language == AppLanguage.en
                            ? p.pillActiveIcon
                            : p.digit,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide.none,
                      onSelected: (_) => notifier.updateSettings(
                        settings.copyWith(language: AppLanguage.en),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Pomodoro durations
              Text(
                s.pomodoroSettings,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: p.subtleText,
                ),
              ),
              const SizedBox(height: 8),
              _DurationSlider(
                label: s.focusDuration,
                value: settings.focusMinutes,
                min: 10,
                max: 90,
                unit: s.minutesUnit,
                palette: p,
                onChanged: (v) => notifier.updateSettings(
                  settings.copyWith(focusMinutes: v),
                ),
              ),
              _DurationSlider(
                label: s.shortBreakDuration,
                value: settings.shortBreakMinutes,
                min: 3,
                max: 15,
                unit: s.minutesUnit,
                palette: p,
                onChanged: (v) => notifier.updateSettings(
                  settings.copyWith(shortBreakMinutes: v),
                ),
              ),
              _DurationSlider(
                label: s.longBreakDuration,
                value: settings.longBreakMinutes,
                min: 10,
                max: 30,
                unit: s.minutesUnit,
                palette: p,
                onChanged: (v) => notifier.updateSettings(
                  settings.copyWith(longBreakMinutes: v),
                ),
              ),
              const SizedBox(height: 6),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.clock24Label,
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: p.digit)),
                value: settings.use24HourClock,
                activeThumbColor: p.accent,
                onChanged: (v) => notifier.updateSettings(
                  settings.copyWith(use24HourClock: v),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.studyAlarmLabel,
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: p.digit)),
                value: settings.studyAlarmEnabled,
                activeThumbColor: p.accent,
                onChanged: (v) => notifier.updateSettings(
                  settings.copyWith(studyAlarmEnabled: v),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.exerciseReminder,
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: p.digit)),
                value: settings.exerciseReminderEnabled,
                activeThumbColor: p.accent,
                onChanged: (v) => notifier.updateSettings(
                  settings.copyWith(exerciseReminderEnabled: v),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.hapticsLabel,
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: p.digit)),
                value: settings.hapticsEnabled,
                activeThumbColor: p.accent,
                onChanged: (v) => notifier.updateSettings(
                  settings.copyWith(hapticsEnabled: v),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: p.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    await NotificationService.instance
                        .showTestNotification(settings.language);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.testAlarmSent)),
                      );
                    }
                  },
                  icon: const Icon(Icons.notifications_active_rounded, size: 18),
                  label: Text(s.testAlarmBtn),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: p.digit,
                    side: BorderSide(color: p.subtleText.withValues(alpha: 0.3)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    notifier.resetShiftsToDefault();
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.restore_rounded, size: 18),
                  label: Text(s.resetDemoData),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DurationSlider extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final String unit;
  final FlipPalette palette;
  final ValueChanged<int> onChanged;

  const _DurationSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.palette,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: palette.digit,
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            activeColor: palette.accent,
            inactiveColor: palette.pillItemBg,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            '$value $unit',
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: palette.subtleText,
            ),
          ),
        ),
      ],
    );
  }
}
