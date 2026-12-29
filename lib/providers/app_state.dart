import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/seed_data.dart';
import '../data/storage_service.dart';
import '../models/models.dart';
import '../services/notification_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('StorageService must be overridden in main()');
});

class AppState {
  final List<SubjectModel> subjects;
  final List<ShiftModel> shifts;
  final List<StudySessionModel> sessions;
  final GoalModel goal;
  final List<MockTestModel> mockTests;
  final List<SyllabusItem> syllabusItems;
  final AppSettings settings;
  final String selectedSubjectId;

  // Timer state
  final TimerPhase phase;
  final bool isRunning;
  final int remainingSeconds;
  final int totalPhaseSeconds;
  final int completedRoundsInCycle; // 0..4
  final DateTime? currentPhaseStartedAt;

  // Set when a focus session finishes so UI prompts the syllabus checklist submit sheet
  final String? pendingChecklistSubjectId;

  // Navigation: 0 = Clock/Focus, 1 = Routine, 2 = Goals/Mock/Syllabus/Reports, 3 = Reports
  final int activeTab;

  const AppState({
    required this.subjects,
    required this.shifts,
    required this.sessions,
    required this.goal,
    required this.mockTests,
    required this.syllabusItems,
    required this.settings,
    required this.selectedSubjectId,
    this.phase = TimerPhase.idle,
    this.isRunning = false,
    this.remainingSeconds = 25 * 60,
    this.totalPhaseSeconds = 25 * 60,
    this.completedRoundsInCycle = 0,
    this.currentPhaseStartedAt,
    this.pendingChecklistSubjectId,
    this.activeTab = 0,
  });

  SubjectModel get selectedSubject => subjects.firstWhere(
        (s) => s.id == selectedSubjectId,
        orElse: () => subjects.first,
      );

  ShiftModel shiftForWeekday(int weekday) => shifts.firstWhere(
        (s) => s.weekday == weekday,
        orElse: () => shifts.first,
      );

  ShiftModel get todayShift => shiftForWeekday(DateTime.now().weekday);

  int get completedSyllabusCount =>
      syllabusItems.where((e) => e.completed).length;

  int get todayStudyMinutes {
    final now = DateTime.now();
    return sessions
        .where((s) =>
            !s.isExercise &&
            s.completed &&
            s.startedAt.year == now.year &&
            s.startedAt.month == now.month &&
            s.startedAt.day == now.day)
        .fold(0, (sum, s) => sum + s.durationMinutes);
  }

  int get thisWeekStudyMinutes {
    final now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    return sessions
        .where((s) =>
            !s.isExercise &&
            s.completed &&
            !s.startedAt.isBefore(weekStart))
        .fold(0, (sum, s) => sum + s.durationMinutes);
  }

  int get currentStreakDays {
    if (sessions.isEmpty) return 0;
    final studyDays = <String>{};
    for (final s in sessions) {
      if (!s.isExercise && s.completed && s.durationMinutes > 0) {
        studyDays
            .add('${s.startedAt.year}-${s.startedAt.month}-${s.startedAt.day}');
      }
    }
    var streak = 0;
    var day = DateTime.now();
    final todayKey = '${day.year}-${day.month}-${day.day}';
    if (!studyDays.contains(todayKey)) {
      day = day.subtract(const Duration(days: 1));
    }
    while (true) {
      final key = '${day.year}-${day.month}-${day.day}';
      if (studyDays.contains(key)) {
        streak++;
        day = day.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  AppState copyWith({
    List<SubjectModel>? subjects,
    List<ShiftModel>? shifts,
    List<StudySessionModel>? sessions,
    GoalModel? goal,
    List<MockTestModel>? mockTests,
    List<SyllabusItem>? syllabusItems,
    AppSettings? settings,
    String? selectedSubjectId,
    TimerPhase? phase,
    bool? isRunning,
    int? remainingSeconds,
    int? totalPhaseSeconds,
    int? completedRoundsInCycle,
    DateTime? currentPhaseStartedAt,
    bool clearPhaseStart = false,
    String? pendingChecklistSubjectId,
    bool clearPendingChecklist = false,
    int? activeTab,
  }) =>
      AppState(
        subjects: subjects ?? this.subjects,
        shifts: shifts ?? this.shifts,
        sessions: sessions ?? this.sessions,
        goal: goal ?? this.goal,
        mockTests: mockTests ?? this.mockTests,
        syllabusItems: syllabusItems ?? this.syllabusItems,
        settings: settings ?? this.settings,
        selectedSubjectId: selectedSubjectId ?? this.selectedSubjectId,
        phase: phase ?? this.phase,
        isRunning: isRunning ?? this.isRunning,
        remainingSeconds: remainingSeconds ?? this.remainingSeconds,
        totalPhaseSeconds: totalPhaseSeconds ?? this.totalPhaseSeconds,
        completedRoundsInCycle:
            completedRoundsInCycle ?? this.completedRoundsInCycle,
        currentPhaseStartedAt: clearPhaseStart
            ? null
            : (currentPhaseStartedAt ?? this.currentPhaseStartedAt),
        pendingChecklistSubjectId: clearPendingChecklist
            ? null
            : (pendingChecklistSubjectId ?? this.pendingChecklistSubjectId),
        activeTab: activeTab ?? this.activeTab,
      );
}

class AppNotifier extends Notifier<AppState> {
  Timer? _ticker;

  StorageService get _storage => ref.read(storageServiceProvider);

  @override
  AppState build() {
    ref.onDispose(() {
      _ticker?.cancel();
    });
    final storage = ref.read(storageServiceProvider);
    final subjects = storage.loadSubjects();
    final settings = storage.loadSettings();
    return AppState(
      subjects: subjects,
      shifts: storage.loadShifts(),
      sessions: storage.loadSessions(),
      goal: storage.loadGoal(),
      mockTests: storage.loadMockTests(),
      syllabusItems: storage.loadSyllabus(),
      settings: settings,
      selectedSubjectId: subjects.first.id,
      remainingSeconds: settings.focusMinutes * 60,
      totalPhaseSeconds: settings.focusMinutes * 60,
    );
  }

  void setTab(int index) {
    state = state.copyWith(activeTab: index);
  }

  void selectSubject(String subjectId) {
    state = state.copyWith(selectedSubjectId: subjectId);
  }

  void clearPendingChecklist() {
    state = state.copyWith(clearPendingChecklist: true);
  }

  Future<void> cycleTheme() async {
    const order = AppThemePreset.values;
    final next =
        order[(order.indexOf(state.settings.themePreset) + 1) % order.length];
    await updateSettings(state.settings.copyWith(themePreset: next));
  }

  Future<void> updateSettings(AppSettings updated) async {
    final resetIdleTimer = state.phase == TimerPhase.idle &&
        updated.focusMinutes != state.settings.focusMinutes;
    final alarmsChanged =
        updated.studyAlarmEnabled != state.settings.studyAlarmEnabled ||
            updated.exerciseReminderEnabled !=
                state.settings.exerciseReminderEnabled ||
            updated.exerciseMinutes != state.settings.exerciseMinutes ||
            updated.language != state.settings.language;

    state = state.copyWith(
      settings: updated,
      remainingSeconds: resetIdleTimer
          ? updated.focusMinutes * 60
          : state.remainingSeconds,
      totalPhaseSeconds: resetIdleTimer
          ? updated.focusMinutes * 60
          : state.totalPhaseSeconds,
    );
    await _storage.saveSettings(updated);
    if (alarmsChanged) {
      await NotificationService.instance.rescheduleAllAlarms(
        shifts: state.shifts,
        settings: updated,
      );
    }
  }

  Future<void> updateShift(ShiftModel updatedShift) async {
    final updated = state.shifts
        .map((s) => s.weekday == updatedShift.weekday ? updatedShift : s)
        .toList();
    state = state.copyWith(shifts: updated);
    await _storage.saveShifts(updated);
    await NotificationService.instance.rescheduleAllAlarms(
      shifts: updated,
      settings: state.settings,
    );
  }

  Future<void> resetShiftsToDefault() async {
    final defaults = SeedData.shifts();
    state = state.copyWith(shifts: defaults);
    await _storage.saveShifts(defaults);
    await NotificationService.instance.rescheduleAllAlarms(
      shifts: defaults,
      settings: state.settings,
    );
  }

  Future<void> updateGoal(GoalModel goal) async {
    state = state.copyWith(goal: goal);
    await _storage.saveGoal(goal);
  }

  Future<void> addMockTest(MockTestModel test) async {
    final updated = [test, ...state.mockTests];
    state = state.copyWith(mockTests: updated);
    await _storage.saveMockTests(updated);
  }

  Future<void> deleteMockTest(String id) async {
    final updated = state.mockTests.where((m) => m.id != id).toList();
    state = state.copyWith(mockTests: updated);
    await _storage.saveMockTests(updated);
  }

  // --- Syllabus Checklist ---
  Future<void> toggleSyllabusItem(String id) async {
    final updated = state.syllabusItems.map((item) {
      if (item.id != id) return item;
      final nowDone = !item.completed;
      return item.copyWith(
        completed: nowDone,
        completedAt: nowDone ? DateTime.now() : null,
        clearCompletedAt: !nowDone,
      );
    }).toList();
    state = state.copyWith(syllabusItems: updated);
    await _storage.saveSyllabus(updated);
  }

  Future<void> submitSyllabusSelections(Set<String> completedIds) async {
    final updated = state.syllabusItems.map((item) {
      final isDone = completedIds.contains(item.id);
      if (isDone == item.completed) return item;
      return item.copyWith(
        completed: isDone,
        completedAt: isDone ? DateTime.now() : null,
        clearCompletedAt: !isDone,
      );
    }).toList();
    state = state.copyWith(
      syllabusItems: updated,
      clearPendingChecklist: true,
    );
    await _storage.saveSyllabus(updated);
  }

  Future<void> addSyllabusItem({
    required String subjectId,
    required String title,
  }) async {
    final clean = title.trim();
    if (clean.isEmpty) return;
    final item = SyllabusItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      subjectId: subjectId,
      titleBn: clean,
      titleEn: clean,
    );
    final updated = [item, ...state.syllabusItems];
    state = state.copyWith(syllabusItems: updated);
    await _storage.saveSyllabus(updated);
  }

  Future<void> deleteSyllabusItem(String id) async {
    final updated = state.syllabusItems.where((i) => i.id != id).toList();
    state = state.copyWith(syllabusItems: updated);
    await _storage.saveSyllabus(updated);
  }

  // --- Timer controls ---
  void startFocus({int? customMinutes}) {
    final mins = customMinutes ?? state.settings.focusMinutes;
    _startPhase(TimerPhase.focus, mins * 60);
  }

  void startExercise() {
    _startPhase(TimerPhase.exercise, state.settings.exerciseMinutes * 60);
  }

  void startBreak({bool isLong = false}) {
    final mins = isLong
        ? state.settings.longBreakMinutes
        : state.settings.shortBreakMinutes;
    _startPhase(isLong ? TimerPhase.longBreak : TimerPhase.shortBreak, mins * 60);
  }

  void _startPhase(TimerPhase phase, int seconds) {
    _ticker?.cancel();
    state = state.copyWith(
      phase: phase,
      isRunning: true,
      remainingSeconds: seconds,
      totalPhaseSeconds: seconds,
      currentPhaseStartedAt: DateTime.now(),
      clearPendingChecklist: true,
      activeTab: 0,
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void togglePause() {
    if (state.phase == TimerPhase.idle) {
      startFocus();
      return;
    }
    if (state.isRunning) {
      _ticker?.cancel();
      state = state.copyWith(isRunning: false);
    } else {
      state = state.copyWith(isRunning: true);
      _ticker?.cancel();
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    }
  }

  void resetToClock() {
    _ticker?.cancel();
    state = state.copyWith(
      phase: TimerPhase.idle,
      isRunning: false,
      remainingSeconds: state.settings.focusMinutes * 60,
      totalPhaseSeconds: state.settings.focusMinutes * 60,
      clearPhaseStart: true,
    );
  }

  Future<void> completeCurrentPhaseNow() async {
    _ticker?.cancel();
    await _finishCurrentPhase(manualEarly: true);
  }

  void _onTick() {
    if (!state.isRunning) return;
    if (state.remainingSeconds <= 1) {
      _ticker?.cancel();
      _finishCurrentPhase(manualEarly: false);
    } else {
      state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
    }
  }

  Future<void> _finishCurrentPhase({required bool manualEarly}) async {
    if (state.settings.hapticsEnabled) {
      HapticFeedback.heavyImpact();
    }
    final finishedPhase = state.phase;
    final elapsedSeconds = state.totalPhaseSeconds - state.remainingSeconds;
    final loggedMinutes = manualEarly
        ? (elapsedSeconds / 60).ceil().clamp(1, 300)
        : (state.totalPhaseSeconds / 60).round().clamp(1, 300);

    if (finishedPhase == TimerPhase.focus ||
        finishedPhase == TimerPhase.exercise) {
      final isExercise = finishedPhase == TimerPhase.exercise;
      final session = StudySessionModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        subjectId: state.selectedSubjectId,
        startedAt: state.currentPhaseStartedAt ?? DateTime.now(),
        durationMinutes: loggedMinutes,
        completed: true,
        isExercise: isExercise,
      );
      final updatedSessions = [session, ...state.sessions];
      await _storage.saveSessions(updatedSessions);

      await NotificationService.instance.showFocusCompleteNotification(
        lang: state.settings.language,
        isExercise: isExercise,
        subjectName: state.selectedSubject.displayName(state.settings.language),
      );

      if (!isExercise) {
        final nextRound = state.completedRoundsInCycle + 1;
        final isLongBreak = nextRound >= 4;
        state = state.copyWith(
          sessions: updatedSessions,
          completedRoundsInCycle: isLongBreak ? 0 : nextRound,
          isRunning: false,
          phase: isLongBreak ? TimerPhase.longBreak : TimerPhase.shortBreak,
          remainingSeconds: (isLongBreak
                  ? state.settings.longBreakMinutes
                  : state.settings.shortBreakMinutes) *
              60,
          totalPhaseSeconds: (isLongBreak
                  ? state.settings.longBreakMinutes
                  : state.settings.shortBreakMinutes) *
              60,
          clearPhaseStart: true,
          pendingChecklistSubjectId: state.selectedSubjectId,
        );
      } else {
        state = state.copyWith(
          sessions: updatedSessions,
          isRunning: false,
          phase: TimerPhase.focus,
          remainingSeconds: state.settings.focusMinutes * 60,
          totalPhaseSeconds: state.settings.focusMinutes * 60,
          clearPhaseStart: true,
        );
      }
    } else {
      state = state.copyWith(
        isRunning: false,
        phase: TimerPhase.focus,
        remainingSeconds: state.settings.focusMinutes * 60,
        totalPhaseSeconds: state.settings.focusMinutes * 60,
        clearPhaseStart: true,
      );
    }
  }
}

final appProvider = NotifierProvider<AppNotifier, AppState>(AppNotifier.new);
