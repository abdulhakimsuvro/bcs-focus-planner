import '../models/models.dart';

class AppStrings {
  final AppLanguage lang;
  const AppStrings(this.lang);

  bool get isBn => lang == AppLanguage.bn;

  String get appTitle => isBn ? 'ফোকাস প্লানার' : 'Focus Planner';
  String get subtitle =>
      isBn ? 'বিসিএস ও এনটিআরসিএ স্টাডি অ্যাপ' : 'BCS & NTRCA Study App';

  // Nav / Dock tooltips
  String get navClock => isBn ? 'ঘড়ি ও ফোকাস' : 'Clock & Focus';
  String get navRoutine => isBn ? 'রুটিন ও শিফট' : 'Routine & Shifts';
  String get navGoals => isBn ? 'লক্ষ্য ও মক টেস্ট' : 'Goals & Mock';
  String get navReports => isBn ? 'রিপোর্ট ও স্ট্রিক' : 'Reports & Streak';
  String get navSettings => isBn ? 'সেটিংস' : 'Settings';
  String get navTheme => isBn ? 'থিম বদলান' : 'Switch Theme';

  // Timer modes
  String get modeClock => isBn ? 'ঘড়ি' : 'CLOCK';
  String get modeFocus => isBn ? 'ফোকাস' : 'FOCUS';
  String get modeShortBreak => isBn ? 'বিরতি' : 'BREAK';
  String get modeLongBreak => isBn ? 'বড় বিরতি' : 'LONG BREAK';
  String get modeExercise => isBn ? 'ব্যায়াম' : 'EXERCISE';

  String get startFocus => isBn ? 'ফোকাস শুরু' : 'Start Focus';
  String get pause => isBn ? 'বিরতি' : 'Pause';
  String get resume => isBn ? 'চালিয়ে যান' : 'Resume';
  String get reset => isBn ? 'রিসেট' : 'Reset';
  String get completeNow => isBn ? 'সম্পন্ন' : 'Done';
  String get customMinutes => isBn ? 'কাস্টম সময়' : 'Custom';
  String get exercise15 => isBn ? '১৫ মি. ব্যায়াম' : '15m Exercise';
  String get exerciseHint => isBn
      ? 'পড়ার আগে ১৫ মিনিট হালকা স্ট্রেচ, দ্রুত হাঁটা বা স্কিপিং করুন।'
      : 'Do 15 min light stretch, brisk walk, or skipping before studying.';

  String get selectSubject => isBn ? 'বিষয় বেছে নিন' : 'Select Subject';
  String get todayTarget => isBn ? 'আজকের লক্ষ্য' : 'Today';
  String get weeklyTarget => isBn ? 'সাপ্তাহিক লক্ষ্য' : 'This Week';
  String get roundLabel => isBn ? 'রাউন্ড' : 'Round';
  String get streakLabel => isBn ? 'স্ট্রিক' : 'Streak';
  String get daysUnit => isBn ? 'দিন' : 'days';
  String get hoursUnit => isBn ? 'ঘণ্টা' : 'hrs';
  String get minutesUnit => isBn ? 'মিনিট' : 'min';

  // Routine & Shift
  String get routineTitle => isBn ? 'সাপ্তাহিক শিফট ও রুটিন' : 'Weekly Shifts & Routine';
  String get routineSubtitle => isBn
      ? 'জানুয়ারি ২০২৭ • শিফট অনুযায়ী অ্যাপ নিজেই পড়ার খালি সময় দেখাবে'
      : 'Jan 2027 • Free study slots auto-calculated from your shift';
  String get freeSlots => isBn ? 'প্রস্তাবিত পড়ার সময়' : 'Suggested Free Slots';
  String get editShift => isBn ? 'শিফট পরিবর্তন' : 'Edit Shift';
  String get ntrcaTip => isBn
      ? 'এনটিআরসিএ টিপ: প্রতি বুধবার বিকেলে নিজের বিষয়ভিত্তিক (ইংরেজি) পড়া এবং আলাদা প্রশ্নব্যাংক অনুশীলন করুন।'
      : 'NTRCA Tip: Every Wednesday afternoon, study your subject-specific topic (English) & separate question bank.';

  String shiftLabel(ShiftType type) {
    switch (type) {
      case ShiftType.morning:
        return isBn ? 'সকাল শিফট' : 'Morning Shift';
      case ShiftType.evening:
        return isBn ? 'সন্ধ্যা শিফট' : 'Evening Shift';
      case ShiftType.doubleDuty:
        return isBn ? 'ডাবল ডিউটি' : 'Double Duty';
      case ShiftType.dayOff:
        return isBn ? 'ছুটি' : 'Day Off';
    }
  }

  String weekdayName(int weekday) {
    if (isBn) {
      const names = [
        'সোমবার',
        'মঙ্গলবার',
        'বুধবার',
        'বৃহস্পতিবার',
        'শুক্রবার',
        'শনিবার',
        'রবিবার',
      ];
      return names[(weekday - 1) % 7];
    }
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[(weekday - 1) % 7];
  }

  String weekdayShort(int weekday) {
    if (isBn) {
      const names = ['সোম', 'মঙ্গল', 'বুধ', 'বৃহ', 'শুক্র', 'শনি', 'রবি'];
      return names[(weekday - 1) % 7];
    }
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(weekday - 1) % 7];
  }

  // Goals & Mock Tests
  String get goalsTitle => isBn ? 'লক্ষ্য ও মক টেস্ট' : 'Goals & Mock Tests';
  String get editGoals => isBn ? 'লক্ষ্য সেট করুন' : 'Edit Goals';
  String get mockTests => isBn ? 'মক টেস্ট লগ' : 'Mock Test Log';
  String get addMockTest => isBn ? 'নতুন মক টেস্ট' : 'Log Mock Test';
  String get noMockTests =>
      isBn ? 'এখনও কোনো মক টেস্ট যোগ করা হয়নি।' : 'No mock tests logged yet.';
  String get weakTopics => isBn ? 'দুর্বল টপিক' : 'Weak Topics';
  String get score => isBn ? 'স্কোর' : 'Score';
  String get totalMarks => isBn ? 'মোট নম্বর' : 'Total Marks';
  String get save => isBn ? 'সংরক্ষণ' : 'Save';
  String get cancel => isBn ? 'বাতিল' : 'Cancel';
  String get delete => isBn ? 'মুছুন' : 'Delete';

  // Reports
  String get reportsTitle => isBn ? 'রিপোর্ট ও স্ট্রিক' : 'Reports & Streak';
  String get last7Days => isBn ? 'গত ৭ দিনের পড়া' : 'Last 7 Days';
  String get bySubject => isBn ? 'বিষয়ভিত্তিক সময়' : 'Time by Subject';
  String get noSessions => isBn
      ? 'এই সপ্তাহে এখনও কোনো সেশন নেই। ফোকাস টাইমার শুরু করুন!'
      : 'No study sessions this week yet. Start the focus timer!';
  String get totalStudy => isBn ? 'মোট পড়া' : 'Total Study';
  String get sessionsCount => isBn ? 'সেশন' : 'Sessions';

  // Settings
  String get settingsTitle => isBn ? 'সেটিংস ও থিম' : 'Settings & Theme';
  String get themeLabel => isBn ? 'অ্যাপের থিম' : 'Theme Preset';
  String get languageLabel => isBn ? 'ভাষা' : 'Language';
  String get clock24Label => isBn ? '২৪-ঘণ্টা ঘড়ি' : '24-Hour Clock';
  String get pomodoroSettings => isBn ? 'পোমোডোরো সময় (মিনিট)' : 'Pomodoro Durations (min)';
  String get focusDuration => isBn ? 'ফোকাস' : 'Focus';
  String get shortBreakDuration => isBn ? 'ছোট বিরতি' : 'Short Break';
  String get longBreakDuration => isBn ? 'বড় বিরতি (৪ রাউন্ড পর)' : 'Long Break (after 4)';
  String get exerciseReminder => isBn ? 'পড়ার আগে ১৫ মিনিট ব্যায়াম অ্যালার্ম' : '15-min pre-study exercise alarm';
  String get studyAlarmLabel => isBn ? 'পড়ার সময়ের অ্যালার্ম (শিফট অনুযায়ী)' : 'Study time alarm (shift-aware)';
  String get testAlarmBtn => isBn ? 'অ্যালার্ম টেস্ট করুন' : 'Test Alarm Now';
  String get testAlarmSent => isBn ? 'টেস্ট নোটিফিকেশন পাঠানো হয়েছে!' : 'Test alarm notification sent!';
  String get syllabusTitle => isBn ? 'সিলেবাস' : 'Syllabus';
  String get addSyllabusTopic => isBn ? 'নতুন টপিক যোগ করুন' : 'Add Topic';
  String get submitChecklistTitle => isBn ? 'পড়া শেষে সিলেবাস চেকলিস্ট সাবমিট করুন' : 'Submit Syllabus Checklist';
  String get submitChecklistBtn => isBn ? 'চেকলিস্ট সাবমিট' : 'Submit Checklist';
  String get checklistSaved => isBn ? 'সিলেবাস চেকলিস্ট সংরক্ষিত হয়েছে!' : 'Syllabus checklist saved!';
  String get hapticsLabel => isBn ? 'ভাইব্রেশন অ্যালার্ট' : 'Haptic Alerts';
  String get resetDemoData => isBn ? 'ডিফল্ট রুটিন রিসেট' : 'Reset Default Routine';

  String themeName(AppThemePreset preset) {
    switch (preset) {
      case AppThemePreset.cream:
        return isBn ? 'ক্রিম (ডিফল্ট)' : 'Cream';
      case AppThemePreset.charcoal:
        return isBn ? 'ডার্ক চারকোল' : 'Charcoal';
      case AppThemePreset.sage:
        return isBn ? 'সেজ ফরেস্ট' : 'Sage';
      case AppThemePreset.sepia:
        return isBn ? 'সেপিয়া' : 'Sepia';
    }
  }
}
