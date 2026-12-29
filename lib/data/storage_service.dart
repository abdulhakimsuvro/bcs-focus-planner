import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'seed_data.dart';

class StorageService {
  static const _kShifts = 'bcs_shifts_v1';
  static const _kSessions = 'bcs_sessions_v1';
  static const _kGoal = 'bcs_goal_v1';
  static const _kMockTests = 'bcs_mock_tests_v1';
  static const _kSettings = 'bcs_settings_v1';
  static const _kSubjects = 'bcs_subjects_v1';
  static const _kSyllabus = 'bcs_syllabus_v1';

  final SharedPreferences _prefs;
  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  List<SubjectModel> loadSubjects() {
    final raw = _prefs.getString(_kSubjects);
    if (raw == null) return SeedData.subjects();
    try {
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => SubjectModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return list.isEmpty ? SeedData.subjects() : list;
    } catch (_) {
      return SeedData.subjects();
    }
  }

  List<ShiftModel> loadShifts() {
    final raw = _prefs.getString(_kShifts);
    if (raw == null) return SeedData.shifts();
    try {
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => ShiftModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return list.length == 7 ? list : SeedData.shifts();
    } catch (_) {
      return SeedData.shifts();
    }
  }

  Future<void> saveShifts(List<ShiftModel> shifts) async {
    await _prefs.setString(
      _kShifts,
      jsonEncode(shifts.map((e) => e.toJson()).toList()),
    );
  }

  List<StudySessionModel> loadSessions() {
    final raw = _prefs.getString(_kSessions);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((e) => StudySessionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSessions(List<StudySessionModel> sessions) async {
    await _prefs.setString(
      _kSessions,
      jsonEncode(sessions.map((e) => e.toJson()).toList()),
    );
  }

  GoalModel loadGoal() {
    final raw = _prefs.getString(_kGoal);
    if (raw == null) return SeedData.defaultGoal();
    try {
      return GoalModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return SeedData.defaultGoal();
    }
  }

  Future<void> saveGoal(GoalModel goal) async {
    await _prefs.setString(_kGoal, jsonEncode(goal.toJson()));
  }

  List<MockTestModel> loadMockTests() {
    final raw = _prefs.getString(_kMockTests);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((e) => MockTestModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMockTests(List<MockTestModel> tests) async {
    await _prefs.setString(
      _kMockTests,
      jsonEncode(tests.map((e) => e.toJson()).toList()),
    );
  }

  List<SyllabusItem> loadSyllabus() {
    final raw = _prefs.getString(_kSyllabus);
    if (raw == null) return SeedData.syllabus();
    try {
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => SyllabusItem.fromJson(e as Map<String, dynamic>))
          .toList();
      return list.isEmpty ? SeedData.syllabus() : list;
    } catch (_) {
      return SeedData.syllabus();
    }
  }

  Future<void> saveSyllabus(List<SyllabusItem> items) async {
    await _prefs.setString(
      _kSyllabus,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  AppSettings loadSettings() {
    final raw = _prefs.getString(_kSettings);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_kSettings, jsonEncode(settings.toJson()));
  }
}
