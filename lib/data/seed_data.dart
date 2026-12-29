import '../models/models.dart';

class SeedData {
  static List<SubjectModel> subjects() => const [
        SubjectModel(
          id: 'english',
          nameBn: 'ইংরেজি',
          nameEn: 'English',
          colorValue: 0xFF3D6B59,
        ),
        SubjectModel(
          id: 'bangla',
          nameBn: 'বাংলা',
          nameEn: 'Bangla',
          colorValue: 0xFFB85D43,
        ),
        SubjectModel(
          id: 'math',
          nameBn: 'গণিত',
          nameEn: 'Math',
          colorValue: 0xFF3F6694,
        ),
        SubjectModel(
          id: 'science_ict',
          nameBn: 'বিজ্ঞান ও আইসিটি',
          nameEn: 'Science & ICT',
          colorValue: 0xFF6B5B95,
        ),
        SubjectModel(
          id: 'bd_affairs',
          nameBn: 'বাংলাদেশ বিষয়াবলি',
          nameEn: 'Bangladesh Affairs',
          colorValue: 0xFF2D8A68,
        ),
        SubjectModel(
          id: 'intl_affairs',
          nameBn: 'আন্তর্জাতিক বিষয়াবলি',
          nameEn: 'International Affairs',
          colorValue: 0xFF4A7C9B,
        ),
        SubjectModel(
          id: 'mental_ability',
          nameBn: 'মানসিক দক্ষতা',
          nameEn: 'Mental Ability',
          colorValue: 0xFFC28B37,
        ),
        SubjectModel(
          id: 'geography',
          nameBn: 'ভূগোল',
          nameEn: 'Geography',
          colorValue: 0xFF5D8A4B,
        ),
        SubjectModel(
          id: 'ethics',
          nameBn: 'নীতিবিদ্যা',
          nameEn: 'Ethics & Governance',
          colorValue: 0xFF8E5B6B,
        ),
        SubjectModel(
          id: 'ntrca',
          nameBn: 'এনটিআরসিএ বিষয়ভিত্তিক',
          nameEn: 'NTRCA Subject',
          colorValue: 0xFF4D5E6D,
        ),
      ];

  /// Exact January 2027 shifts and routine from the attached PDF plan.
  /// ISO weekday: 1 = Monday ... 7 = Sunday
  static List<ShiftModel> shifts() => const [
        ShiftModel(
          weekday: 6, // Saturday
          type: ShiftType.evening,
          startTime: '15:00',
          endTime: '23:00',
          plannedNoteBn: 'ইংরেজি ২ ঘণ্টা, বাংলা ১.৫ ঘণ্টা, ১০ মিনিট ব্রেক',
          plannedNoteEn: 'English 2h, Bangla 1.5h, 10m break',
        ),
        ShiftModel(
          weekday: 7, // Sunday
          type: ShiftType.evening,
          startTime: '15:00',
          endTime: '23:00',
          plannedNoteBn:
              'বাংলাদেশ বিষয়াবলি ২ ঘণ্টা, আন্তর্জাতিক বিষয়াবলি ১.৫ ঘণ্টা',
          plannedNoteEn: 'Bangladesh Affairs 2h, International Affairs 1.5h',
        ),
        ShiftModel(
          weekday: 1, // Monday
          type: ShiftType.doubleDuty,
          startTime: '07:00',
          endTime: '21:00',
          plannedNoteBn: 'চলতি ঘটনা ও দ্রুত রিভিশন (হালকা দিন)',
          plannedNoteEn: 'Current Affairs & quick revision (light day)',
        ),
        ShiftModel(
          weekday: 2, // Tuesday
          type: ShiftType.morning,
          startTime: '07:00',
          endTime: '15:00',
          plannedNoteBn:
              'সকালে বাংলা ব্যাকরণ ১ ঘণ্টা, বিকেলে গণিত ১.৫ ঘণ্টা ও মানসিক দক্ষতা ১.৫ ঘণ্টা',
          plannedNoteEn:
              'Morning: Bangla grammar 1h; Afternoon: Math 1.5h & Mental Ability 1.5h',
        ),
        ShiftModel(
          weekday: 3, // Wednesday (Off)
          type: ShiftType.dayOff,
          startTime: '',
          endTime: '',
          plannedNoteBn:
              'সকালে ৩ ঘণ্টার মক টেস্ট ও ভুল বিশ্লেষণ; বিকেলে দুর্বল টপিক, বিজ্ঞান/আইসিটি ও এনটিআরসিএ প্রশ্নব্যাংক',
          plannedNoteEn:
              'Morning: 3h Mock test & review; Afternoon: Weak topics, Science/ICT & NTRCA bank',
        ),
        ShiftModel(
          weekday: 4, // Thursday
          type: ShiftType.evening,
          startTime: '15:00',
          endTime: '23:00',
          plannedNoteBn:
              'সাধারণ বিজ্ঞান ও আইসিটি ২ ঘণ্টা, ভূগোল ও নীতিবিদ্যা ১.৫ ঘণ্টা',
          plannedNoteEn: 'Science & ICT 2h, Geography & Ethics 1.5h',
        ),
        ShiftModel(
          weekday: 5, // Friday
          type: ShiftType.morning,
          startTime: '07:00',
          endTime: '15:00',
          plannedNoteBn:
              'সকালে ইংরেজি ১ ঘণ্টা, বিকেলে গণিত ১.৫ ঘণ্টা ও সপ্তাহের দুর্বল বিষয় ১.৫ ঘণ্টা',
          plannedNoteEn:
              'Morning: English 1h; Afternoon: Math 1.5h & weak topic 1.5h',
        ),
      ];

  static GoalModel defaultGoal() => const GoalModel(
        dailyMinutes: 180, // 3 hours
        weeklyMinutes: 1080, // 18 hours
      );

  static List<SyllabusItem> syllabus() => const [
        // English
        SyllabusItem(id: 'eng_1', subjectId: 'english', titleBn: 'Parts of Speech ও Tense', titleEn: 'Parts of Speech & Tense'),
        SyllabusItem(id: 'eng_2', subjectId: 'english', titleBn: 'Voice, Narration ও Preposition', titleEn: 'Voice, Narration & Prepositions'),
        SyllabusItem(id: 'eng_3', subjectId: 'english', titleBn: 'English Literature (Elizabethan–Modern)', titleEn: 'English Literature (Elizabethan–Modern)'),
        // Bangla
        SyllabusItem(id: 'ban_1', subjectId: 'bangla', titleBn: 'বাংলা ব্যাকরণ: সমাস, সন্ধি ও কারক', titleEn: 'Bangla Grammar: Samas, Sandhi & Karok'),
        SyllabusItem(id: 'ban_2', subjectId: 'bangla', titleBn: 'শব্দভান্ডার, বানান ও বাক্য শুদ্ধি', titleEn: 'Vocabulary, Spelling & Corrections'),
        SyllabusItem(id: 'ban_3', subjectId: 'bangla', titleBn: 'বাংলা সাহিত্য: প্রাচীন, মধ্য ও আধুনিক যুগ', titleEn: 'Bangla Literature (All Periods)'),
        // Math
        SyllabusItem(id: 'math_1', subjectId: 'math', titleBn: 'পাটিগণিত: শতকরা, লাভ-ক্ষতি ও সুদ', titleEn: 'Arithmetic: Percentage, Profit-Loss & Interest'),
        SyllabusItem(id: 'math_2', subjectId: 'math', titleBn: 'বীজগণিত ও সূচক-লগারিদম', titleEn: 'Algebra, Exponents & Logarithms'),
        SyllabusItem(id: 'math_3', subjectId: 'math', titleBn: 'জ্যামিতি ও পরিমিতি', titleEn: 'Geometry & Mensuration'),
        // Science & ICT
        SyllabusItem(id: 'sci_1', subjectId: 'science_ict', titleBn: 'ভৌত ও জীববিজ্ঞান মূল ধারণা', titleEn: 'Core Physics & Biology'),
        SyllabusItem(id: 'sci_2', subjectId: 'science_ict', titleBn: 'কম্পিউটার হার্ডওয়্যার, সফটওয়্যার ও নেটওয়ার্ক', titleEn: 'Computer Hardware, Software & Networking'),
        // Bangladesh Affairs
        SyllabusItem(id: 'bd_1', subjectId: 'bd_affairs', titleBn: 'মুক্তিযুদ্ধ ও বাংলাদেশের ইতিহাস', titleEn: 'Liberation War & History of Bangladesh'),
        SyllabusItem(id: 'bd_2', subjectId: 'bd_affairs', titleBn: 'সংবিধান, সরকার ও অর্থনীতি', titleEn: 'Constitution, Governance & Economy'),
        // International Affairs
        SyllabusItem(id: 'intl_1', subjectId: 'intl_affairs', titleBn: 'জাতিসংঘ ও আন্তর্জাতিক সংস্থা', titleEn: 'UN & International Organizations'),
        SyllabusItem(id: 'intl_2', subjectId: 'intl_affairs', titleBn: 'বৈশ্বিক রাজনীতি, চুক্তি ও সাম্প্রতিক ঘটনা', titleEn: 'Global Politics, Treaties & Current Affairs'),
        // Mental Ability
        SyllabusItem(id: 'ma_1', subjectId: 'mental_ability', titleBn: 'ভাষাগত যৌক্তিক বিচার ও সংখ্যাগত ক্ষমতা', titleEn: 'Verbal Reasoning & Numerical Ability'),
        // Geography & Ethics
        SyllabusItem(id: 'geo_1', subjectId: 'geography', titleBn: 'বাংলাদেশের ভূগোল, পরিবেশ ও দুর্যোগ ব্যবস্থাপনা', titleEn: 'Geography, Environment & Disaster Mgmt'),
        SyllabusItem(id: 'eth_1', subjectId: 'ethics', titleBn: 'মূল্যবোধ, নৈতিকতা ও সুশাসন', titleEn: 'Values, Ethics & Good Governance'),
        // NTRCA
        SyllabusItem(id: 'ntrca_1', subjectId: 'ntrca', titleBn: 'এনটিআরসিএ বিষয়ভিত্তিক (ইংরেজি) মূল অধ্যায়', titleEn: 'NTRCA Subject-Specific (English) Core Topics'),
        SyllabusItem(id: 'ntrca_2', subjectId: 'ntrca', titleBn: 'এনটিআরসিএ বিগত প্রশ্নব্যাংক সমাধান', titleEn: 'NTRCA Previous Question Bank'),
      ];
}
