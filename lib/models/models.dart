import 'package:flutter/material.dart';

enum ShiftType {
  morning,
  evening,
  doubleDuty,
  dayOff,
}

extension ShiftTypeX on ShiftType {
  String get key => name;

  static ShiftType fromKey(String key) {
    return ShiftType.values.firstWhere(
      (e) => e.name == key,
      orElse: () => ShiftType.evening,
    );
  }
}

enum AppThemePreset {
  cream,
  charcoal,
  sage,
  sepia,
}

enum AppLanguage {
  bn,
  en,
}

enum TimerPhase {
  idle,
  focus,
  shortBreak,
  longBreak,
  exercise,
}

class SubjectModel {
  final String id;
  final String nameBn;
  final String nameEn;
  final int colorValue;

  const SubjectModel({
    required this.id,
    required this.nameBn,
    required this.nameEn,
    required this.colorValue,
  });

  Color get color => Color(colorValue);

  String displayName(AppLanguage lang) =>
      lang == AppLanguage.bn ? nameBn : nameEn;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameBn': nameBn,
        'nameEn': nameEn,
        'colorValue': colorValue,
      };

  factory SubjectModel.fromJson(Map<String, dynamic> json) => SubjectModel(
        id: json['id'] as String,
        nameBn: json['nameBn'] as String,
        nameEn: json['nameEn'] as String,
        colorValue: json['colorValue'] as int,
      );
}

class ShiftModel {
  /// ISO weekday: 1 = Monday ... 7 = Sunday
  final int weekday;
  final ShiftType type;
  final String startTime; // "07:00" or "" for dayOff
  final String endTime; // "15:00" or "" for dayOff
  final String plannedNoteBn;
  final String plannedNoteEn;

  const ShiftModel({
    required this.weekday,
    required this.type,
    required this.startTime,
    required this.endTime,
    required this.plannedNoteBn,
    required this.plannedNoteEn,
  });

  ShiftModel copyWith({
    int? weekday,
    ShiftType? type,
    String? startTime,
    String? endTime,
    String? plannedNoteBn,
    String? plannedNoteEn,
  }) =>
      ShiftModel(
        weekday: weekday ?? this.weekday,
        type: type ?? this.type,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
        plannedNoteBn: plannedNoteBn ?? this.plannedNoteBn,
        plannedNoteEn: plannedNoteEn ?? this.plannedNoteEn,
      );

  /// Computes recommended free study slots automatically from shift type and hours.
  List<String> computedFreeSlots(AppLanguage lang) {
    final isBn = lang == AppLanguage.bn;
    switch (type) {
      case ShiftType.evening:
        return isBn
            ? ['সকাল ৮:০০–১২:০০ (প্রধান স্লট)', 'রাত ১১:৩০–১২:০০ (হালকা রিভিশন)']
            : ['08:00–12:00 AM (Main Slot)', '11:30–12:00 AM (Light Review)'];
      case ShiftType.morning:
        return isBn
            ? ['ভোর ৪:৪৫–৫:৪৫ (সকালের স্লট)', 'বিকেল ৪:৩০–৭:৩০ (প্রধান স্লট)']
            : ['04:45–05:45 AM (Early Slot)', '04:30–07:30 PM (Main Slot)'];
      case ShiftType.doubleDuty:
        return isBn
            ? ['ভোর ৫:০০–৬:০০ (চলতি ঘটনা)', 'রাত ১০:০০–১০:৩০ (দ্রুত রিভিশন)']
            : ['05:00–06:00 AM (Current Affairs)', '10:00–10:30 PM (Quick Review)'];
      case ShiftType.dayOff:
        return isBn
            ? ['সকাল ৮:০০–১:০০ (মক টেস্ট ও বিশ্লেষণ)', 'বিকেল ৩:০০–৬:০০ (দুর্বল টপিক ও NTRCA)']
            : ['08:00 AM–01:00 PM (Mock Test & Review)', '03:00–06:00 PM (Weak Topics & NTRCA)'];
    }
  }

  String plannedNote(AppLanguage lang) =>
      lang == AppLanguage.bn ? plannedNoteBn : plannedNoteEn;

  Map<String, dynamic> toJson() => {
        'weekday': weekday,
        'type': type.key,
        'startTime': startTime,
        'endTime': endTime,
        'plannedNoteBn': plannedNoteBn,
        'plannedNoteEn': plannedNoteEn,
      };

  factory ShiftModel.fromJson(Map<String, dynamic> json) => ShiftModel(
        weekday: json['weekday'] as int,
        type: ShiftTypeX.fromKey(json['type'] as String),
        startTime: json['startTime'] as String? ?? '',
        endTime: json['endTime'] as String? ?? '',
        plannedNoteBn: json['plannedNoteBn'] as String? ?? '',
        plannedNoteEn: json['plannedNoteEn'] as String? ?? '',
      );
}

class StudySessionModel {
  final String id;
  final String subjectId;
  final DateTime startedAt;
  final int durationMinutes;
  final bool completed;
  final bool isExercise;

  const StudySessionModel({
    required this.id,
    required this.subjectId,
    required this.startedAt,
    required this.durationMinutes,
    required this.completed,
    this.isExercise = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'startedAt': startedAt.toIso8601String(),
        'durationMinutes': durationMinutes,
        'completed': completed,
        'isExercise': isExercise,
      };

  factory StudySessionModel.fromJson(Map<String, dynamic> json) =>
      StudySessionModel(
        id: json['id'] as String,
        subjectId: json['subjectId'] as String,
        startedAt: DateTime.parse(json['startedAt'] as String),
        durationMinutes: json['durationMinutes'] as int,
        completed: json['completed'] as bool? ?? true,
        isExercise: json['isExercise'] as bool? ?? false,
      );
}

class GoalModel {
  final int dailyMinutes;
  final int weeklyMinutes;

  const GoalModel({
    required this.dailyMinutes,
    required this.weeklyMinutes,
  });

  GoalModel copyWith({
    int? dailyMinutes,
    int? weeklyMinutes,
  }) =>
      GoalModel(
        dailyMinutes: dailyMinutes ?? this.dailyMinutes,
        weeklyMinutes: weeklyMinutes ?? this.weeklyMinutes,
      );

  Map<String, dynamic> toJson() => {
        'dailyMinutes': dailyMinutes,
        'weeklyMinutes': weeklyMinutes,
      };

  factory GoalModel.fromJson(Map<String, dynamic> json) => GoalModel(
        dailyMinutes: json['dailyMinutes'] as int? ?? 180,
        weeklyMinutes: json['weeklyMinutes'] as int? ?? 1080,
      );
}

class MockTestModel {
  final String id;
  final DateTime date;
  final String category; // "BCS" or "NTRCA"
  final double score;
  final double totalMarks;
  final String weakTopics;
  final String note;

  const MockTestModel({
    required this.id,
    required this.date,
    required this.category,
    required this.score,
    required this.totalMarks,
    required this.weakTopics,
    this.note = '',
  });

  double get percentage => totalMarks > 0 ? (score / totalMarks) * 100 : 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'category': category,
        'score': score,
        'totalMarks': totalMarks,
        'weakTopics': weakTopics,
        'note': note,
      };

  factory MockTestModel.fromJson(Map<String, dynamic> json) => MockTestModel(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        category: json['category'] as String? ?? 'BCS',
        score: (json['score'] as num).toDouble(),
        totalMarks: (json['totalMarks'] as num).toDouble(),
        weakTopics: json['weakTopics'] as String? ?? '',
        note: json['note'] as String? ?? '',
      );
}

class SyllabusItem {
  final String id;
  final String subjectId;
  final String titleBn;
  final String titleEn;
  final bool completed;
  final DateTime? completedAt;

  const SyllabusItem({
    required this.id,
    required this.subjectId,
    required this.titleBn,
    required this.titleEn,
    this.completed = false,
    this.completedAt,
  });

  String title(AppLanguage lang) => lang == AppLanguage.bn ? titleBn : titleEn;

  SyllabusItem copyWith({
    String? id,
    String? subjectId,
    String? titleBn,
    String? titleEn,
    bool? completed,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) =>
      SyllabusItem(
        id: id ?? this.id,
        subjectId: subjectId ?? this.subjectId,
        titleBn: titleBn ?? this.titleBn,
        titleEn: titleEn ?? this.titleEn,
        completed: completed ?? this.completed,
        completedAt:
            clearCompletedAt ? null : (completedAt ?? this.completedAt),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'titleBn': titleBn,
        'titleEn': titleEn,
        'completed': completed,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory SyllabusItem.fromJson(Map<String, dynamic> json) => SyllabusItem(
        id: json['id'] as String,
        subjectId: json['subjectId'] as String,
        titleBn: json['titleBn'] as String,
        titleEn: json['titleEn'] as String? ?? json['titleBn'] as String,
        completed: json['completed'] as bool? ?? false,
        completedAt: json['completedAt'] != null
            ? DateTime.tryParse(json['completedAt'] as String)
            : null,
      );
}

class AppSettings {
  final AppThemePreset themePreset;
  final AppLanguage language;
  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int exerciseMinutes;
  final bool studyAlarmEnabled;
  final bool exerciseReminderEnabled;
  final bool hapticsEnabled;
  final bool use24HourClock;

  const AppSettings({
    this.themePreset = AppThemePreset.cream,
    this.language = AppLanguage.bn,
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.exerciseMinutes = 15,
    this.studyAlarmEnabled = true,
    this.exerciseReminderEnabled = true,
    this.hapticsEnabled = true,
    this.use24HourClock = false,
  });

  AppSettings copyWith({
    AppThemePreset? themePreset,
    AppLanguage? language,
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? exerciseMinutes,
    bool? studyAlarmEnabled,
    bool? exerciseReminderEnabled,
    bool? hapticsEnabled,
    bool? use24HourClock,
  }) =>
      AppSettings(
        themePreset: themePreset ?? this.themePreset,
        language: language ?? this.language,
        focusMinutes: focusMinutes ?? this.focusMinutes,
        shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
        longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
        exerciseMinutes: exerciseMinutes ?? this.exerciseMinutes,
        studyAlarmEnabled: studyAlarmEnabled ?? this.studyAlarmEnabled,
        exerciseReminderEnabled:
            exerciseReminderEnabled ?? this.exerciseReminderEnabled,
        hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
        use24HourClock: use24HourClock ?? this.use24HourClock,
      );

  Map<String, dynamic> toJson() => {
        'themePreset': themePreset.name,
        'language': language.name,
        'focusMinutes': focusMinutes,
        'shortBreakMinutes': shortBreakMinutes,
        'longBreakMinutes': longBreakMinutes,
        'exerciseMinutes': exerciseMinutes,
        'studyAlarmEnabled': studyAlarmEnabled,
        'exerciseReminderEnabled': exerciseReminderEnabled,
        'hapticsEnabled': hapticsEnabled,
        'use24HourClock': use24HourClock,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themePreset: AppThemePreset.values.firstWhere(
          (e) => e.name == json['themePreset'],
          orElse: () => AppThemePreset.cream,
        ),
        language: AppLanguage.values.firstWhere(
          (e) => e.name == json['language'],
          orElse: () => AppLanguage.bn,
        ),
        focusMinutes: json['focusMinutes'] as int? ?? 25,
        shortBreakMinutes: json['shortBreakMinutes'] as int? ?? 5,
        longBreakMinutes: json['longBreakMinutes'] as int? ?? 15,
        exerciseMinutes: json['exerciseMinutes'] as int? ?? 15,
        studyAlarmEnabled: json['studyAlarmEnabled'] as bool? ?? true,
        exerciseReminderEnabled:
            json['exerciseReminderEnabled'] as bool? ?? true,
        hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
        use24HourClock: json['use24HourClock'] as bool? ?? false,
      );
}
