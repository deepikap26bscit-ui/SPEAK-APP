import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../data/practice_resources.dart';
import '../data/word_of_the_day_data.dart';
import '../models/practice_resource.dart';
import '../models/session_log.dart';
import '../models/user_account.dart';
import '../services/notification_service.dart';
import '../services/speech_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class SpeakoraStore extends ChangeNotifier {
  SpeakoraStore({StorageService? storage})
      : _storage = storage ?? StorageService() {
    _ensureDemoAccount();
    _syncSpeechService();
  }

  static const String demoEmail = 'learner@speakora.app';
  static const String demoPassword = 'Speakora123';
  static const String demoName = 'Alex Rivera';

  final StorageService _storage;

  ThemeMode _themeMode = ThemeMode.system;
  AppAccent _accentColor = AppAccent.indigo;
  bool _largeText = false;
  bool _soundEnabled = true;
  double _speechSpeed = 1.0;
  double _voicePitch = 1.0;
  String _voiceAccent = 'en-US';
  bool _autoPlayAudio = true;
  bool _hapticsEnabled = true;
  int _dailyGoal = 3;
  final Set<String> _bookmarkedIds = <String>{};
  final Map<String, Set<String>> _practicedWords = <String, Set<String>>{};
  final Map<String, ConfidenceLevel> _confidenceByResource =
      <String, ConfidenceLevel>{};
  final Map<String, String> _notesByResource = <String, String>{};
  final List<PracticeSessionLog> _sessions = <PracticeSessionLog>[];
  final List<QuizScoreLog> _quizHistory = <QuizScoreLog>[];
  final List<PracticeResource> _customResources = <PracticeResource>[];
  final Set<String> _learnedLetters = <String>{};
  final Set<String> _learnedVocabIds = <String>{};
  final Set<String> _bookmarkedVocabIds = <String>{};
  final Set<String> _learnedPronunciationIds = <String>{};
  final Set<String> _bookmarkedPronunciationIds = <String>{};
  final Set<String> _learnedDailyWordIds = <String>{};
  final Set<String> _bookmarkedDailyWordIds = <String>{};
  final Set<String> _completedListeningIds = <String>{};
  final Map<String, int> _speakingBestScores = <String, int>{};
  final Set<String> _completedGrammarIds = <String>{};
  final Set<String> _learnedDailySentenceIds = <String>{};
  final Set<String> _bookmarkedDailySentenceIds = <String>{};
  final Set<String> _completedActivityIds = <String>{};
  final List<NotificationLog> _notificationHistory = <NotificationLog>[];
  bool _dailyVocabEnabled = false;
  int _dailyVocabHour = 8;
  int _dailyVocabMinute = 30;
  bool _learningReminderEnabled = false;
  int _learningReminderHour = 19;
  int _learningReminderMinute = 0;
  bool _streakAlertEnabled = false;
  int _streakAlertHour = 20;
  int _streakAlertMinute = 30;
  final Set<int> _reminderDays = <int>{1, 2, 3, 4, 5, 6, 7};
  final List<UserAccount> _accounts = <UserAccount>[];
  String? _currentUserEmail;
  bool _rememberMe = true;
  String? _lastResourceId;
  int _quizBestScore = 0;
  int _quizAttempts = 0;
  int _quizTotalCorrect = 0;
  int _mcqBestPercent = 0;
  int _mcqAttempts = 0;
  bool _loaded = false;

  ThemeMode get themeMode => _themeMode;
  AppAccent get accentColor => _accentColor;
  bool get largeText => _largeText;
  bool get soundEnabled => _soundEnabled;
  double get speechSpeed => _speechSpeed;
  double get voicePitch => _voicePitch;
  String get voiceAccent => _voiceAccent;
  bool get autoPlayAudio => _autoPlayAudio;
  bool get hapticsEnabled => _hapticsEnabled;
  int get dailyGoal => _dailyGoal;
  bool get isLoaded => _loaded;
  String? get lastResourceId => _lastResourceId;
  int get quizBestScore => _quizBestScore;
  int get quizAttempts => _quizAttempts;
  int get quizTotalCorrect => _quizTotalCorrect;
  int get mcqBestPercent => _mcqBestPercent;
  int get mcqAttempts => _mcqAttempts;
  bool get rememberMe => _rememberMe;

  bool get dailyVocabEnabled => _dailyVocabEnabled;
  int get dailyVocabHour => _dailyVocabHour;
  int get dailyVocabMinute => _dailyVocabMinute;
  bool get learningReminderEnabled => _learningReminderEnabled;
  int get learningReminderHour => _learningReminderHour;
  int get learningReminderMinute => _learningReminderMinute;
  bool get streakAlertEnabled => _streakAlertEnabled;
  int get streakAlertHour => _streakAlertHour;
  int get streakAlertMinute => _streakAlertMinute;
  Set<int> get reminderDays => Set<int>.unmodifiable(_reminderDays);
  List<NotificationLog> get notificationHistory =>
      List<NotificationLog>.unmodifiable(_notificationHistory);

  int get activeRemindersCount =>
      (_dailyVocabEnabled ? 1 : 0) +
      (_learningReminderEnabled ? 1 : 0) +
      (_streakAlertEnabled ? 1 : 0);

  bool isReminderDayActive(int weekday) => _reminderDays.contains(weekday);

  UserAccount? get currentUser {
    final email = _currentUserEmail;
    if (email == null) return null;
    for (final account in _accounts) {
      if (account.email == email) return account;
    }
    return null;
  }

  bool get isSignedIn => currentUser != null;

  int get learnedLettersCount => _learnedLetters.length;

  bool isLetterLearned(String letter) =>
      _learnedLetters.contains(letter.toUpperCase());

  void toggleLetterLearned(String letter) {
    final key = letter.toUpperCase();
    if (_learnedLetters.contains(key)) {
      _learnedLetters.remove(key);
    } else {
      _learnedLetters.add(key);
    }
    notifyListeners();
    _persist();
  }

  void markLetterLearned(String letter) {
    final key = letter.toUpperCase();
    if (_learnedLetters.add(key)) {
      notifyListeners();
      _persist();
    }
  }

  int get learnedVocabCount => _learnedVocabIds.length;

  int get bookmarkedVocabCount => _bookmarkedVocabIds.length;

  bool isVocabLearned(String id) => _learnedVocabIds.contains(id);

  bool isVocabBookmarked(String id) => _bookmarkedVocabIds.contains(id);

  void toggleVocabLearned(String id) {
    if (_learnedVocabIds.contains(id)) {
      _learnedVocabIds.remove(id);
    } else {
      _learnedVocabIds.add(id);
    }
    notifyListeners();
    _persist();
  }

  void markVocabLearned(String id) {
    if (_learnedVocabIds.add(id)) {
      notifyListeners();
      _persist();
    }
  }

  void toggleVocabBookmark(String id) {
    if (_bookmarkedVocabIds.contains(id)) {
      _bookmarkedVocabIds.remove(id);
    } else {
      _bookmarkedVocabIds.add(id);
    }
    notifyListeners();
    _persist();
  }

  int get learnedPronunciationCount => _learnedPronunciationIds.length;

  bool isPronunciationLearned(String id) =>
      _learnedPronunciationIds.contains(id);

  bool isPronunciationBookmarked(String id) =>
      _bookmarkedPronunciationIds.contains(id);

  void togglePronunciationLearned(String id) {
    if (_learnedPronunciationIds.contains(id)) {
      _learnedPronunciationIds.remove(id);
    } else {
      _learnedPronunciationIds.add(id);
    }
    notifyListeners();
    _persist();
  }

  void markPronunciationLearned(String id) {
    if (_learnedPronunciationIds.add(id)) {
      notifyListeners();
      _persist();
    }
  }

  void togglePronunciationBookmark(String id) {
    if (_bookmarkedPronunciationIds.contains(id)) {
      _bookmarkedPronunciationIds.remove(id);
    } else {
      _bookmarkedPronunciationIds.add(id);
    }
    notifyListeners();
    _persist();
  }

  int get learnedDailyWordCount => _learnedDailyWordIds.length;

  bool isDailyWordLearned(String id) => _learnedDailyWordIds.contains(id);

  void toggleDailyWordLearned(String id) {
    if (_learnedDailyWordIds.contains(id)) {
      _learnedDailyWordIds.remove(id);
    } else {
      _learnedDailyWordIds.add(id);
    }
    notifyListeners();
    _persist();
  }

  void markDailyWordLearned(String id) {
    if (_learnedDailyWordIds.add(id)) {
      notifyListeners();
      _persist();
    }
  }

  bool isDailyWordBookmarked(String id) =>
      _bookmarkedDailyWordIds.contains(id);

  void toggleDailyWordBookmark(String id) {
    if (_bookmarkedDailyWordIds.contains(id)) {
      _bookmarkedDailyWordIds.remove(id);
    } else {
      _bookmarkedDailyWordIds.add(id);
    }
    notifyListeners();
    _persist();
  }

  List<String> get bookmarkedVocabIdList => _bookmarkedVocabIds.toList();

  List<String> get bookmarkedPronunciationIdList =>
      _bookmarkedPronunciationIds.toList();

  List<String> get bookmarkedDailyWordIdList =>
      _bookmarkedDailyWordIds.toList();

  List<String> get bookmarkedDailySentenceIdList =>
      _bookmarkedDailySentenceIds.toList();

  int get totalFavouritesCount =>
      bookmarkCount +
      _bookmarkedVocabIds.length +
      _bookmarkedPronunciationIds.length +
      _bookmarkedDailyWordIds.length +
      _bookmarkedDailySentenceIds.length;

  void clearAllFavourites() {
    _bookmarkedIds.clear();
    _bookmarkedVocabIds.clear();
    _bookmarkedPronunciationIds.clear();
    _bookmarkedDailyWordIds.clear();
    _bookmarkedDailySentenceIds.clear();
    notifyListeners();
    _persist();
  }

  int get completedListeningCount => _completedListeningIds.length;

  bool isListeningCompleted(String id) => _completedListeningIds.contains(id);

  void toggleListeningCompleted(String id) {
    if (_completedListeningIds.contains(id)) {
      _completedListeningIds.remove(id);
    } else {
      _completedListeningIds.add(id);
    }
    notifyListeners();
    _persist();
  }

  void markListeningCompleted(String id) {
    if (_completedListeningIds.add(id)) {
      notifyListeners();
      _persist();
    }
  }

  int get practicedSpeakingCount => _speakingBestScores.length;

  int get speakingMasteredCount =>
      _speakingBestScores.values.where((score) => score >= 80).length;

  int? speakingBestScore(String id) => _speakingBestScores[id];

  void recordSpeakingScore(String id, int accuracyPercent) {
    final clamped = accuracyPercent.clamp(0, 100);
    final prev = _speakingBestScores[id] ?? -1;
    if (clamped > prev) {
      _speakingBestScores[id] = clamped;
      notifyListeners();
      _persist();
    }
  }

  int get completedGrammarCount => _completedGrammarIds.length;

  bool isGrammarCompleted(String id) => _completedGrammarIds.contains(id);

  void toggleGrammarCompleted(String id) {
    if (_completedGrammarIds.contains(id)) {
      _completedGrammarIds.remove(id);
    } else {
      _completedGrammarIds.add(id);
    }
    notifyListeners();
    _persist();
  }

  void markGrammarCompleted(String id) {
    if (_completedGrammarIds.add(id)) {
      notifyListeners();
      _persist();
    }
  }

  int get learnedDailySentenceCount => _learnedDailySentenceIds.length;

  bool isDailySentenceLearned(String id) =>
      _learnedDailySentenceIds.contains(id);

  bool isDailySentenceBookmarked(String id) =>
      _bookmarkedDailySentenceIds.contains(id);

  void toggleDailySentenceLearned(String id) {
    if (_learnedDailySentenceIds.contains(id)) {
      _learnedDailySentenceIds.remove(id);
    } else {
      _learnedDailySentenceIds.add(id);
    }
    notifyListeners();
    _persist();
  }

  void markDailySentenceLearned(String id) {
    if (_learnedDailySentenceIds.add(id)) {
      notifyListeners();
      _persist();
    }
  }

  void toggleDailySentenceBookmark(String id) {
    if (_bookmarkedDailySentenceIds.contains(id)) {
      _bookmarkedDailySentenceIds.remove(id);
    } else {
      _bookmarkedDailySentenceIds.add(id);
    }
    notifyListeners();
    _persist();
  }

  int get completedActivityCount => _completedActivityIds.length;

  bool isActivityCompleted(String id) => _completedActivityIds.contains(id);

  void toggleActivityCompleted(String id) {
    if (_completedActivityIds.contains(id)) {
      _completedActivityIds.remove(id);
    } else {
      _completedActivityIds.add(id);
    }
    notifyListeners();
    _persist();
  }

  void markActivityCompleted(String id) {
    if (_completedActivityIds.add(id)) {
      notifyListeners();
      _persist();
    }
  }

  void _ensureDemoAccount() {
    final exists = _accounts.any((a) => a.email == demoEmail);
    if (!exists) {
      _accounts.add(
        UserAccount(
          name: demoName,
          email: demoEmail,
          passwordHash: UserAccount.hashPassword(demoEmail, demoPassword),
        ),
      );
    }
  }

  List<PracticeResource> get allResources =>
      <PracticeResource>[..._customResources, ...curatedResources];

  List<PracticeResource> get customResources =>
      List<PracticeResource>.unmodifiable(_customResources);

  List<PracticeResource> get bookmarkedResources => allResources
      .where((resource) => _bookmarkedIds.contains(resource.id))
      .toList();

  List<PracticeSessionLog> get recentSessions =>
      List<PracticeSessionLog>.unmodifiable(_sessions);

  List<QuizScoreLog> get recentQuizScores =>
      List<QuizScoreLog>.unmodifiable(_quizHistory);

  static const int totalLearningUnits = 26 + 20 + 20 + 31 + 15 + 15 + 12 + 20 + 4;

  int get completedLearningUnits =>
      learnedLettersCount +
      learnedVocabCount +
      learnedPronunciationCount +
      learnedDailyWordCount +
      completedListeningCount +
      practicedSpeakingCount +
      completedGrammarCount +
      learnedDailySentenceCount +
      completedActivityCount;

  double get overallCompletionProgress =>
      (completedLearningUnits / totalLearningUnits).clamp(0.0, 1.0);

  int get bookmarkCount =>
      allResources.where((r) => _bookmarkedIds.contains(r.id)).length;

  int get masteredCount => _confidenceByResource.values
      .where((c) => c == ConfidenceLevel.mastered)
      .length;

  int get totalWordsPracticed {
    var total = 0;
    for (final set in _practicedWords.values) {
      total += set.length;
    }
    return total;
  }

  int get totalXp =>
      (totalWordsPracticed * AppConstants.xpPerWord) +
      (completedLearningUnits * AppConstants.xpPerWord) +
      (_sessions.length * AppConstants.xpPerSession) +
      (_quizTotalCorrect * AppConstants.xpPerQuizCorrect);

  int get currentLevel => (totalXp ~/ AppConstants.xpPerLevel) + 1;

  double get levelProgress =>
      (totalXp % AppConstants.xpPerLevel) / AppConstants.xpPerLevel;

  int get todaySessionCount {
    final now = DateTime.now();
    return _sessions.where((s) => _isSameDay(s.completedAt, now)).length;
  }

  double get dailyGoalProgress =>
      _dailyGoal <= 0 ? 0 : (todaySessionCount / _dailyGoal).clamp(0.0, 1.0);

  int get streakDays {
    if (_sessions.isEmpty) return 0;
    final practiceDays = <DateTime>{
      for (final log in _sessions)
        DateTime(log.completedAt.year, log.completedAt.month, log.completedAt.day),
    };
    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!practiceDays.contains(cursor)) {
      final yesterday = cursor.subtract(const Duration(days: 1));
      if (!practiceDays.contains(yesterday)) {
        return 0;
      }
      cursor = yesterday;
    }
    var streak = 0;
    while (practiceDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<int> get last7DaysCounts {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List<int>.generate(7, (index) {
      final day = today.subtract(Duration(days: 6 - index));
      return _sessions.where((s) => _isSameDay(s.completedAt, day)).length;
    });
  }

  PracticeResource? resourceById(String? id) {
    if (id == null) return null;
    for (final item in allResources) {
      if (item.id == id) return item;
    }
    return null;
  }

  PracticeResource get continueResource =>
      resourceById(_lastResourceId) ?? curatedResources.first;

  bool isBookmarked(String resourceId) => _bookmarkedIds.contains(resourceId);

  bool isWordPracticed(String resourceId, String word) =>
      _practicedWords[resourceId]?.contains(word) ?? false;

  int practicedWordCount(String resourceId) =>
      _practicedWords[resourceId]?.length ?? 0;

  double resourceProgress(PracticeResource resource) {
    if (resource.words.isEmpty) {
      return confidenceFor(resource.id) == ConfidenceLevel.mastered ? 1.0 : 0.0;
    }
    return (practicedWordCount(resource.id) / resource.words.length)
        .clamp(0.0, 1.0);
  }

  ConfidenceLevel? confidenceFor(String resourceId) =>
      _confidenceByResource[resourceId];

  String noteFor(String resourceId) => _notesByResource[resourceId] ?? '';

  int completedCountInCategory(ResourceCategory category) {
    return allResources.where((resource) {
      if (resource.category != category) return false;
      final conf = confidenceFor(resource.id);
      return conf == ConfidenceLevel.mastered ||
          resourceProgress(resource) >= 1.0;
    }).length;
  }

  int totalCountInCategory(ResourceCategory category) =>
      allResources.where((r) => r.category == category).length;

  Future<void> load() async {
    final data = await _storage.loadState();
    if (data != null) {
      _themeMode = _parseThemeMode(data['themeMode'] as String?);
      _dailyGoal = ((data['dailyGoal'] as num?)?.toInt() ?? 3).clamp(1, 10);
      _lastResourceId = data['lastResourceId'] as String?;
      _quizBestScore = (data['quizBestScore'] as num?)?.toInt() ?? 0;
      _quizAttempts = (data['quizAttempts'] as num?)?.toInt() ?? 0;
      _quizTotalCorrect = (data['quizTotalCorrect'] as num?)?.toInt() ?? 0;
      _mcqBestPercent = (data['mcqBestPercent'] as num?)?.toInt() ?? 0;
      _mcqAttempts = (data['mcqAttempts'] as num?)?.toInt() ?? 0;

      final rawBookmarks = data['bookmarkedIds'] as List<dynamic>?;
      if (rawBookmarks != null) {
        _bookmarkedIds
          ..clear()
          ..addAll(rawBookmarks.map((e) => e.toString()));
      }

      final rawWords = data['practicedWords'] as Map<String, dynamic>?;
      if (rawWords != null) {
        _practicedWords.clear();
        rawWords.forEach((key, value) {
          if (value is List<dynamic>) {
            _practicedWords[key] = value.map((e) => e.toString()).toSet();
          }
        });
      }

      final rawConfidence =
          data['confidenceByResource'] as Map<String, dynamic>?;
      if (rawConfidence != null) {
        _confidenceByResource.clear();
        rawConfidence.forEach((key, value) {
          final parsed = ConfidenceLevel.fromKey(value as String?);
          if (parsed != null) {
            _confidenceByResource[key] = parsed;
          }
        });
      }

      final rawNotes = data['notesByResource'] as Map<String, dynamic>?;
      if (rawNotes != null) {
        _notesByResource.clear();
        rawNotes.forEach((key, value) {
          _notesByResource[key] = value.toString();
        });
      }

      final rawSessions = data['sessions'] as List<dynamic>?;
      if (rawSessions != null) {
        _sessions
          ..clear()
          ..addAll(
            rawSessions
                .whereType<Map<String, dynamic>>()
                .map(PracticeSessionLog.fromJson),
          );
      }

      final rawQuizHistory = data['quizHistory'] as List<dynamic>?;
      if (rawQuizHistory != null) {
        _quizHistory
          ..clear()
          ..addAll(
            rawQuizHistory
                .whereType<Map<String, dynamic>>()
                .map(QuizScoreLog.fromJson),
          );
      }

      final rawCustom = data['customResources'] as List<dynamic>?;
      if (rawCustom != null) {
        _customResources
          ..clear()
          ..addAll(
            rawCustom
                .whereType<Map<String, dynamic>>()
                .map(PracticeResource.fromJson),
          );
      }

      final rawLetters = data['learnedLetters'] as List<dynamic>?;
      if (rawLetters != null) {
        _learnedLetters
          ..clear()
          ..addAll(rawLetters.map((e) => e.toString().toUpperCase()));
      }

      final rawVocabLearned = data['learnedVocabIds'] as List<dynamic>?;
      if (rawVocabLearned != null) {
        _learnedVocabIds
          ..clear()
          ..addAll(rawVocabLearned.map((e) => e.toString()));
      }

      final rawVocabSaved = data['bookmarkedVocabIds'] as List<dynamic>?;
      if (rawVocabSaved != null) {
        _bookmarkedVocabIds
          ..clear()
          ..addAll(rawVocabSaved.map((e) => e.toString()));
      }

      final rawPronLearned = data['learnedPronunciationIds'] as List<dynamic>?;
      if (rawPronLearned != null) {
        _learnedPronunciationIds
          ..clear()
          ..addAll(rawPronLearned.map((e) => e.toString()));
      }

      final rawPronSaved = data['bookmarkedPronunciationIds'] as List<dynamic>?;
      if (rawPronSaved != null) {
        _bookmarkedPronunciationIds
          ..clear()
          ..addAll(rawPronSaved.map((e) => e.toString()));
      }

      final rawDailyLearned = data['learnedDailyWordIds'] as List<dynamic>?;
      if (rawDailyLearned != null) {
        _learnedDailyWordIds
          ..clear()
          ..addAll(rawDailyLearned.map((e) => e.toString()));
      }

      final rawDailySaved = data['bookmarkedDailyWordIds'] as List<dynamic>?;
      if (rawDailySaved != null) {
        _bookmarkedDailyWordIds
          ..clear()
          ..addAll(rawDailySaved.map((e) => e.toString()));
      }

      final rawListening = data['completedListeningIds'] as List<dynamic>?;
      if (rawListening != null) {
        _completedListeningIds
          ..clear()
          ..addAll(rawListening.map((e) => e.toString()));
      }

      final rawSpeaking = data['speakingBestScores'] as Map<String, dynamic>?;
      if (rawSpeaking != null) {
        _speakingBestScores.clear();
        rawSpeaking.forEach((key, value) {
          if (value is num) {
            _speakingBestScores[key] = value.toInt().clamp(0, 100);
          }
        });
      }

      final rawGrammar = data['completedGrammarIds'] as List<dynamic>?;
      if (rawGrammar != null) {
        _completedGrammarIds
          ..clear()
          ..addAll(rawGrammar.map((e) => e.toString()));
      }

      final rawDsLearned = data['learnedDailySentenceIds'] as List<dynamic>?;
      if (rawDsLearned != null) {
        _learnedDailySentenceIds
          ..clear()
          ..addAll(rawDsLearned.map((e) => e.toString()));
      }

      final rawDsSaved = data['bookmarkedDailySentenceIds'] as List<dynamic>?;
      if (rawDsSaved != null) {
        _bookmarkedDailySentenceIds
          ..clear()
          ..addAll(rawDsSaved.map((e) => e.toString()));
      }

      final rawActivities = data['completedActivityIds'] as List<dynamic>?;
      if (rawActivities != null) {
        _completedActivityIds
          ..clear()
          ..addAll(rawActivities.map((e) => e.toString()));
      }

      _dailyVocabEnabled = (data['dailyVocabEnabled'] as bool?) ?? false;
      _accentColor = AppAccent.fromKey(data['accentColor'] as String?);
      _largeText = (data['largeText'] as bool?) ?? false;
      _soundEnabled = (data['soundEnabled'] as bool?) ?? true;
      _speechSpeed =
          ((data['speechSpeed'] as num?)?.toDouble() ?? 1.0).clamp(0.6, 1.4);
      _voicePitch =
          ((data['voicePitch'] as num?)?.toDouble() ?? 1.0).clamp(0.75, 1.35);
      final savedAccent = (data['voiceAccent'] as String?)?.trim();
      if (savedAccent != null &&
          const <String>{'en-US', 'en-GB', 'en-IN', 'en-AU'}
              .contains(savedAccent)) {
        _voiceAccent = savedAccent;
      }
      _autoPlayAudio = (data['autoPlayAudio'] as bool?) ?? true;
      _hapticsEnabled = (data['hapticsEnabled'] as bool?) ?? true;
      _syncSpeechService();
      _dailyVocabHour =
          ((data['dailyVocabHour'] as num?)?.toInt() ?? 8).clamp(0, 23);
      _dailyVocabMinute =
          ((data['dailyVocabMinute'] as num?)?.toInt() ?? 30).clamp(0, 59);
      _learningReminderEnabled =
          (data['learningReminderEnabled'] as bool?) ?? false;
      _learningReminderHour =
          ((data['learningReminderHour'] as num?)?.toInt() ?? 19).clamp(0, 23);
      _learningReminderMinute =
          ((data['learningReminderMinute'] as num?)?.toInt() ?? 0).clamp(0, 59);
      _streakAlertEnabled = (data['streakAlertEnabled'] as bool?) ?? false;
      _streakAlertHour =
          ((data['streakAlertHour'] as num?)?.toInt() ?? 20).clamp(0, 23);
      _streakAlertMinute =
          ((data['streakAlertMinute'] as num?)?.toInt() ?? 30).clamp(0, 59);

      final rawReminderDays = data['reminderDays'] as List<dynamic>?;
      if (rawReminderDays != null && rawReminderDays.isNotEmpty) {
        _reminderDays
          ..clear()
          ..addAll(
            rawReminderDays
                .whereType<num>()
                .map((d) => d.toInt())
                .where((d) => d >= 1 && d <= 7),
          );
        if (_reminderDays.isEmpty) {
          _reminderDays.addAll(const <int>[1, 2, 3, 4, 5, 6, 7]);
        }
      }

      final rawNotifHistory = data['notificationHistory'] as List<dynamic>?;
      if (rawNotifHistory != null) {
        _notificationHistory
          ..clear()
          ..addAll(
            rawNotifHistory
                .whereType<Map<String, dynamic>>()
                .map(NotificationLog.fromJson),
          );
      }

      final rawAccounts = data['accounts'] as List<dynamic>?;
      if (rawAccounts != null) {
        _accounts
          ..clear()
          ..addAll(
            rawAccounts
                .whereType<Map<String, dynamic>>()
                .map(UserAccount.fromJson)
                .where((a) => a.email.isNotEmpty),
          );
      }
      _ensureDemoAccount();
      _rememberMe = (data['rememberMe'] as bool?) ?? true;
      final savedEmail = (data['currentUserEmail'] as String?)
          ?.trim()
          .toLowerCase();
      if (_rememberMe && savedEmail != null && savedEmail.isNotEmpty) {
        final exists = _accounts.any((a) => a.email == savedEmail);
        _currentUserEmail = exists ? savedEmail : null;
      } else {
        _currentUserEmail = null;
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final map = <String, dynamic>{
      'themeMode': _themeMode.name,
      'accentColor': _accentColor.name,
      'largeText': _largeText,
      'soundEnabled': _soundEnabled,
      'speechSpeed': _speechSpeed,
      'voicePitch': _voicePitch,
      'voiceAccent': _voiceAccent,
      'autoPlayAudio': _autoPlayAudio,
      'hapticsEnabled': _hapticsEnabled,
      'dailyGoal': _dailyGoal,
      'lastResourceId': _lastResourceId,
      'quizBestScore': _quizBestScore,
      'quizAttempts': _quizAttempts,
      'quizTotalCorrect': _quizTotalCorrect,
      'mcqBestPercent': _mcqBestPercent,
      'mcqAttempts': _mcqAttempts,
      'rememberMe': _rememberMe,
      'currentUserEmail': _rememberMe ? _currentUserEmail : null,
      'accounts': _accounts.map((a) => a.toJson()).toList(),
      'bookmarkedIds': _bookmarkedIds.toList(),
      'practicedWords': _practicedWords.map(
        (key, value) => MapEntry<String, List<String>>(key, value.toList()),
      ),
      'confidenceByResource': _confidenceByResource.map(
        (key, value) => MapEntry<String, String>(key, value.name),
      ),
      'notesByResource': _notesByResource,
      'sessions': _sessions.take(100).map((s) => s.toJson()).toList(),
      'quizHistory': _quizHistory.take(40).map((q) => q.toJson()).toList(),
      'customResources': _customResources.map((r) => r.toJson()).toList(),
      'learnedLetters': _learnedLetters.toList()..sort(),
      'learnedVocabIds': _learnedVocabIds.toList(),
      'bookmarkedVocabIds': _bookmarkedVocabIds.toList(),
      'learnedPronunciationIds': _learnedPronunciationIds.toList(),
      'bookmarkedPronunciationIds': _bookmarkedPronunciationIds.toList(),
      'learnedDailyWordIds': _learnedDailyWordIds.toList(),
      'bookmarkedDailyWordIds': _bookmarkedDailyWordIds.toList(),
      'completedListeningIds': _completedListeningIds.toList(),
      'speakingBestScores': _speakingBestScores,
      'completedGrammarIds': _completedGrammarIds.toList(),
      'learnedDailySentenceIds': _learnedDailySentenceIds.toList(),
      'bookmarkedDailySentenceIds': _bookmarkedDailySentenceIds.toList(),
      'completedActivityIds': _completedActivityIds.toList(),
      'dailyVocabEnabled': _dailyVocabEnabled,
      'dailyVocabHour': _dailyVocabHour,
      'dailyVocabMinute': _dailyVocabMinute,
      'learningReminderEnabled': _learningReminderEnabled,
      'learningReminderHour': _learningReminderHour,
      'learningReminderMinute': _learningReminderMinute,
      'streakAlertEnabled': _streakAlertEnabled,
      'streakAlertHour': _streakAlertHour,
      'streakAlertMinute': _streakAlertMinute,
      'reminderDays': (_reminderDays.toList()..sort()),
      'notificationHistory':
          _notificationHistory.take(30).map((n) => n.toJson()).toList(),
    };
    await _storage.saveState(map);
  }

  AuthResult signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) {
    final normalized = email.trim().toLowerCase();
    UserAccount? match;
    for (final account in _accounts) {
      if (account.email == normalized) {
        match = account;
        break;
      }
    }
    if (match == null) {
      return const AuthResult.fail(
        'No account found for that email. Switch to Create Account or try the demo login below.',
      );
    }
    final digest = UserAccount.hashPassword(match.effectiveSalt, password);
    if (match.passwordHash != digest) {
      return const AuthResult.fail(
        'Incorrect password. Please check your password and try again.',
      );
    }
    _rememberMe = rememberMe;
    _currentUserEmail = match.email;
    notifyListeners();
    _persist();
    return const AuthResult.ok();
  }

  AuthResult registerAccount({
    required String name,
    required String email,
    required String password,
    required bool rememberMe,
  }) {
    final normalized = email.trim().toLowerCase();
    final trimmedName = name.trim();
    if (_accounts.any((a) => a.email == normalized)) {
      return const AuthResult.fail(
        'An account with this email already exists. Try signing in instead.',
      );
    }
    final account = UserAccount(
      name: trimmedName,
      email: normalized,
      passwordHash: UserAccount.hashPassword(normalized, password),
      passwordSalt: normalized,
    );
    _accounts.add(account);
    _rememberMe = rememberMe;
    _currentUserEmail = account.email;
    notifyListeners();
    _persist();
    return const AuthResult.ok();
  }

  AuthResult resetAccountPassword({
    required String email,
    required String newPassword,
  }) {
    final normalized = email.trim().toLowerCase();
    final index = _accounts.indexWhere((a) => a.email == normalized);
    if (index == -1) {
      return const AuthResult.fail('No local account matches that email.');
    }
    _accounts[index] = _accounts[index].copyWith(
      passwordHash:
          UserAccount.hashPassword(_accounts[index].effectiveSalt, newPassword),
    );
    notifyListeners();
    _persist();
    return const AuthResult.ok();
  }

  void signOut() {
    if (_currentUserEmail == null) return;
    _currentUserEmail = null;
    notifyListeners();
    _persist();
  }

  AuthResult updateProfile({
    required String name,
    required String email,
    required String focusArea,
    required String learningGoal,
    int? dailyGoal,
  }) {
    final current = currentUser;
    if (current == null) {
      return const AuthResult.fail('No signed-in account found.');
    }

    final trimmedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedGoal = learningGoal.trim();

    if (trimmedName.length < 2) {
      return const AuthResult.fail('Name must be at least 2 characters.');
    }
    final duplicate = _accounts.any(
      (a) => a.email == normalizedEmail && a.email != current.email,
    );
    if (duplicate) {
      return const AuthResult.fail(
        'That email is already used by another local account.',
      );
    }

    final index = _accounts.indexWhere((a) => a.email == current.email);
    if (index == -1) {
      return const AuthResult.fail('Account record could not be updated.');
    }

    _accounts[index] = current.copyWith(
      name: trimmedName,
      email: normalizedEmail,
      passwordSalt: current.effectiveSalt,
      focusArea: focusArea,
      learningGoal: trimmedGoal.isEmpty
          ? UserAccount.defaultLearningGoal
          : trimmedGoal,
    );
    _currentUserEmail = normalizedEmail;
    if (dailyGoal != null) {
      _dailyGoal = dailyGoal.clamp(1, 10);
    }
    notifyListeners();
    _persist();
    return const AuthResult.ok();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    _persist();
  }

  void cycleThemeMode() {
    final next = switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    setThemeMode(next);
  }

  void setDailyGoal(int goal) {
    final clamped = goal.clamp(1, 10);
    if (_dailyGoal == clamped) return;
    _dailyGoal = clamped;
    notifyListeners();
    _persist();
  }

  void markLastOpened(String resourceId) {
    if (_lastResourceId == resourceId) return;
    _lastResourceId = resourceId;
    notifyListeners();
    _persist();
  }

  void toggleBookmark(String resourceId) {
    if (_bookmarkedIds.contains(resourceId)) {
      _bookmarkedIds.remove(resourceId);
    } else {
      _bookmarkedIds.add(resourceId);
    }
    notifyListeners();
    _persist();
  }

  void toggleWordPracticed(String resourceId, String word) {
    final set = _practicedWords.putIfAbsent(resourceId, () => <String>{});
    if (set.contains(word)) {
      set.remove(word);
    } else {
      set.add(word);
    }
    notifyListeners();
    _persist();
  }

  void setConfidence(String resourceId, ConfidenceLevel level) {
    _confidenceByResource[resourceId] = level;
    notifyListeners();
    _persist();
  }

  void saveNote(String resourceId, String note) {
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      _notesByResource.remove(resourceId);
    } else {
      _notesByResource[resourceId] = trimmed;
    }
    notifyListeners();
    _persist();
  }

  void logSession({
    required PracticeResource resource,
    required ConfidenceLevel confidence,
  }) {
    _confidenceByResource[resource.id] = confidence;
    _lastResourceId = resource.id;
    final log = PracticeSessionLog(
      id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
      resourceId: resource.id,
      resourceTitle: resource.title,
      ipaSymbol: resource.ipaSymbol,
      category: resource.category,
      confidence: confidence,
      completedAt: DateTime.now(),
      wordsPracticed: practicedWordCount(resource.id),
    );
    _sessions.insert(0, log);
    notifyListeners();
    _persist();
  }

  void recordQuizResult(int score) {
    _quizAttempts++;
    _quizTotalCorrect += score;
    if (score > _quizBestScore) {
      _quizBestScore = score;
    }
    const total = 6;
    final percent = ((score / total) * 100).round();
    _quizHistory.insert(
      0,
      QuizScoreLog(
        id: 'quiz_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Syllable Stress Quiz',
        correct: score,
        total: total,
        percent: percent,
        completedAt: DateTime.now(),
      ),
    );
    notifyListeners();
    _persist();
  }

  void recordMcqResult({
    required int correct,
    required int total,
    String label = 'Vocab & Pronunciation Quiz',
  }) {
    _mcqAttempts++;
    _quizTotalCorrect += correct;
    final percent = total <= 0 ? 0 : ((correct / total) * 100).round();
    if (percent > _mcqBestPercent) {
      _mcqBestPercent = percent;
    }
    _quizHistory.insert(
      0,
      QuizScoreLog(
        id: 'mcq_${DateTime.now().millisecondsSinceEpoch}',
        title: label,
        correct: correct,
        total: total,
        percent: percent,
        completedAt: DateTime.now(),
      ),
    );
    notifyListeners();
    _persist();
  }

  void _syncSpeechService() {
    SpeechService.configure(
      enabled: _soundEnabled,
      speedMultiplier: _speechSpeed,
      pitch: _voicePitch,
      locale: _voiceAccent,
    );
  }

  void setAccentColor(AppAccent accent) {
    if (_accentColor == accent) return;
    _accentColor = accent;
    notifyListeners();
    _persist();
  }

  void setLargeText(bool enabled) {
    if (_largeText == enabled) return;
    _largeText = enabled;
    notifyListeners();
    _persist();
  }

  void setSoundEnabled(bool enabled) {
    if (_soundEnabled == enabled) return;
    _soundEnabled = enabled;
    _syncSpeechService();
    if (!enabled) {
      SpeechService.stop();
    }
    notifyListeners();
    _persist();
  }

  void setSpeechSpeed(double speed) {
    final clamped = speed.clamp(0.6, 1.4);
    if ((_speechSpeed - clamped).abs() < 0.001) return;
    _speechSpeed = clamped;
    _syncSpeechService();
    notifyListeners();
    _persist();
  }

  void setVoicePitch(double pitch) {
    final clamped = pitch.clamp(0.75, 1.35);
    if ((_voicePitch - clamped).abs() < 0.001) return;
    _voicePitch = clamped;
    _syncSpeechService();
    notifyListeners();
    _persist();
  }

  void setVoiceAccent(String locale) {
    if (!const <String>{'en-US', 'en-GB', 'en-IN', 'en-AU'}.contains(locale)) {
      return;
    }
    if (_voiceAccent == locale) return;
    _voiceAccent = locale;
    _syncSpeechService();
    notifyListeners();
    _persist();
  }

  void setAutoPlayAudio(bool enabled) {
    if (_autoPlayAudio == enabled) return;
    _autoPlayAudio = enabled;
    notifyListeners();
    _persist();
  }

  void setHapticsEnabled(bool enabled) {
    if (_hapticsEnabled == enabled) return;
    _hapticsEnabled = enabled;
    notifyListeners();
    _persist();
  }

  Future<void> resetPreferences() async {
    _themeMode = ThemeMode.system;
    _accentColor = AppAccent.indigo;
    _largeText = false;
    _soundEnabled = true;
    _speechSpeed = 1.0;
    _voicePitch = 1.0;
    _voiceAccent = 'en-US';
    _autoPlayAudio = true;
    _hapticsEnabled = true;
    _dailyGoal = 3;
    _dailyVocabEnabled = false;
    _dailyVocabHour = 8;
    _dailyVocabMinute = 30;
    _learningReminderEnabled = false;
    _learningReminderHour = 19;
    _learningReminderMinute = 0;
    _streakAlertEnabled = false;
    _streakAlertHour = 20;
    _streakAlertMinute = 30;
    _reminderDays
      ..clear()
      ..addAll(const <int>[1, 2, 3, 4, 5, 6, 7]);
    _syncSpeechService();
    await NotificationService.cancel(NotificationService.vocabReminderId);
    await NotificationService.cancel(NotificationService.learningReminderId);
    await NotificationService.cancel(NotificationService.streakReminderId);
    notifyListeners();
    await _persist();
  }

  Future<bool> setDailyVocabReminder({
    bool? enabled,
    int? hour,
    int? minute,
  }) async {
    if (enabled != null) _dailyVocabEnabled = enabled;
    if (hour != null) _dailyVocabHour = hour.clamp(0, 23);
    if (minute != null) _dailyVocabMinute = minute.clamp(0, 59);
    notifyListeners();
    _persist();

    if (_dailyVocabEnabled) {
      await NotificationService.requestPermission();
      final word = todayWordOfTheDay();
      return NotificationService.scheduleDaily(
        id: NotificationService.vocabReminderId,
        title: 'Word of the Day: ${word.word}',
        body: '${word.phoneticGuide} — ${word.meaning}',
        hour: _dailyVocabHour,
        minute: _dailyVocabMinute,
      );
    }
    await NotificationService.cancel(NotificationService.vocabReminderId);
    return true;
  }

  Future<bool> setLearningReminder({
    bool? enabled,
    int? hour,
    int? minute,
  }) async {
    if (enabled != null) _learningReminderEnabled = enabled;
    if (hour != null) _learningReminderHour = hour.clamp(0, 23);
    if (minute != null) _learningReminderMinute = minute.clamp(0, 59);
    notifyListeners();
    _persist();

    if (_learningReminderEnabled) {
      await NotificationService.requestPermission();
      return NotificationService.scheduleDaily(
        id: NotificationService.learningReminderId,
        title: 'Time for SPEAKORA Practice',
        body:
            'Complete $_dailyGoal quick pronunciation sessions to build fluency.',
        hour: _learningReminderHour,
        minute: _learningReminderMinute,
      );
    }
    await NotificationService.cancel(NotificationService.learningReminderId);
    return true;
  }

  Future<bool> setStreakAlert({
    bool? enabled,
    int? hour,
    int? minute,
  }) async {
    if (enabled != null) _streakAlertEnabled = enabled;
    if (hour != null) _streakAlertHour = hour.clamp(0, 23);
    if (minute != null) _streakAlertMinute = minute.clamp(0, 59);
    notifyListeners();
    _persist();

    if (_streakAlertEnabled) {
      await NotificationService.requestPermission();
      return NotificationService.scheduleDaily(
        id: NotificationService.streakReminderId,
        title: 'Keep Your Learning Streak Alive',
        body:
            'Spend 3 minutes reviewing saved words or listening tracks before bedtime.',
        hour: _streakAlertHour,
        minute: _streakAlertMinute,
      );
    }
    await NotificationService.cancel(NotificationService.streakReminderId);
    return true;
  }

  bool toggleReminderDay(int weekday) {
    if (weekday < 1 || weekday > 7) return false;
    if (_reminderDays.contains(weekday)) {
      if (_reminderDays.length == 1) {
        return false;
      }
      _reminderDays.remove(weekday);
    } else {
      _reminderDays.add(weekday);
    }
    notifyListeners();
    _persist();
    return true;
  }

  void recordNotificationLog({
    required String title,
    required String body,
  }) {
    final now = DateTime.now();
    _notificationHistory.insert(
      0,
      NotificationLog(
        id: 'notif_${now.microsecondsSinceEpoch}',
        title: title,
        body: body,
        sentAt: now,
      ),
    );
    if (_notificationHistory.length > 30) {
      _notificationHistory.removeRange(30, _notificationHistory.length);
    }
    notifyListeners();
    _persist();
  }

  void clearNotificationHistory() {
    _notificationHistory.clear();
    notifyListeners();
    _persist();
  }

  void addCustomResource(PracticeResource resource) {
    _customResources.insert(0, resource);
    _bookmarkedIds.add(resource.id);
    notifyListeners();
    _persist();
  }

  void deleteCustomResource(String resourceId) {
    _customResources.removeWhere((r) => r.id == resourceId);
    _bookmarkedIds.remove(resourceId);
    _practicedWords.remove(resourceId);
    _confidenceByResource.remove(resourceId);
    _notesByResource.remove(resourceId);
    if (_lastResourceId == resourceId) {
      _lastResourceId = null;
    }
    notifyListeners();
    _persist();
  }

  Future<void> resetProgress() async {
    _bookmarkedIds.clear();
    _practicedWords.clear();
    _confidenceByResource.clear();
    _notesByResource.clear();
    _sessions.clear();
    _quizHistory.clear();
    _learnedLetters.clear();
    _learnedVocabIds.clear();
    _bookmarkedVocabIds.clear();
    _learnedPronunciationIds.clear();
    _bookmarkedPronunciationIds.clear();
    _learnedDailyWordIds.clear();
    _bookmarkedDailyWordIds.clear();
    _completedListeningIds.clear();
    _speakingBestScores.clear();
    _completedGrammarIds.clear();
    _learnedDailySentenceIds.clear();
    _bookmarkedDailySentenceIds.clear();
    _completedActivityIds.clear();
    _lastResourceId = null;
    _quizBestScore = 0;
    _quizAttempts = 0;
    _quizTotalCorrect = 0;
    _mcqBestPercent = 0;
    _mcqAttempts = 0;
    notifyListeners();
    await _persist();
  }

  static ThemeMode _parseThemeMode(String? raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class SpeakoraScope extends InheritedNotifier<SpeakoraStore> {
  const SpeakoraScope({
    super.key,
    required SpeakoraStore store,
    required super.child,
  }) : super(notifier: store);

  static SpeakoraStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SpeakoraScope>();
    assert(scope != null, 'SpeakoraScope not found in widget tree.');
    return scope!.notifier!;
  }
}
