import 'practice_resource.dart';

class PracticeSessionLog {
  const PracticeSessionLog({
    required this.id,
    required this.resourceId,
    required this.resourceTitle,
    required this.ipaSymbol,
    required this.category,
    required this.confidence,
    required this.completedAt,
    required this.wordsPracticed,
  });

  final String id;
  final String resourceId;
  final String resourceTitle;
  final String ipaSymbol;
  final ResourceCategory category;
  final ConfidenceLevel confidence;
  final DateTime completedAt;
  final int wordsPracticed;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'resourceId': resourceId,
        'resourceTitle': resourceTitle,
        'ipaSymbol': ipaSymbol,
        'category': category.name,
        'confidence': confidence.name,
        'completedAt': completedAt.toIso8601String(),
        'wordsPracticed': wordsPracticed,
      };

  factory PracticeSessionLog.fromJson(Map<String, dynamic> json) =>
      PracticeSessionLog(
        id: (json['id'] as String?) ?? '',
        resourceId: (json['resourceId'] as String?) ?? '',
        resourceTitle: (json['resourceTitle'] as String?) ?? 'Practice Session',
        ipaSymbol: (json['ipaSymbol'] as String?) ?? '/·/',
        category: ResourceCategory.fromKey(json['category'] as String?),
        confidence: ConfidenceLevel.fromKey(json['confidence'] as String?) ??
            ConfidenceLevel.gettingThere,
        completedAt: DateTime.tryParse((json['completedAt'] as String?) ?? '') ??
            DateTime.now(),
        wordsPracticed: (json['wordsPracticed'] as num?)?.toInt() ?? 0,
      );
}

class QuizScoreLog {
  const QuizScoreLog({
    required this.id,
    required this.title,
    required this.correct,
    required this.total,
    required this.percent,
    required this.completedAt,
  });

  final String id;
  final String title;
  final int correct;
  final int total;
  final int percent;
  final DateTime completedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'correct': correct,
        'total': total,
        'percent': percent,
        'completedAt': completedAt.toIso8601String(),
      };

  factory QuizScoreLog.fromJson(Map<String, dynamic> json) => QuizScoreLog(
        id: (json['id'] as String?) ?? '',
        title: (json['title'] as String?) ?? 'Quiz',
        correct: (json['correct'] as num?)?.toInt() ?? 0,
        total: (json['total'] as num?)?.toInt() ?? 1,
        percent: (json['percent'] as num?)?.toInt() ?? 0,
        completedAt: DateTime.tryParse((json['completedAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class NotificationLog {
  const NotificationLog({
    required this.id,
    required this.title,
    required this.body,
    required this.sentAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime sentAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'body': body,
        'sentAt': sentAt.toIso8601String(),
      };

  factory NotificationLog.fromJson(Map<String, dynamic> json) =>
      NotificationLog(
        id: (json['id'] as String?) ?? '',
        title: (json['title'] as String?) ?? 'SPEAKORA Reminder',
        body: (json['body'] as String?) ?? '',
        sentAt: DateTime.tryParse((json['sentAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class StressQuizQuestion {
  const StressQuizQuestion({
    required this.word,
    required this.ipa,
    required this.syllables,
    required this.stressedIndex,
    required this.hint,
    required this.explanation,
  });

  final String word;
  final String ipa;
  final List<String> syllables;
  final int stressedIndex;
  final String hint;
  final String explanation;
}

class MinimalPairSet {
  const MinimalPairSet({
    required this.title,
    required this.leftIpa,
    required this.rightIpa,
    required this.leftWord,
    required this.rightWord,
    required this.contrastTip,
    required this.examplePairSentence,
    required this.resourceId,
  });

  final String title;
  final String leftIpa;
  final String rightIpa;
  final String leftWord;
  final String rightWord;
  final String contrastTip;
  final String examplePairSentence;
  final String resourceId;
}

class TwisterPreset {
  const TwisterPreset({
    required this.title,
    required this.focusBadge,
    required this.text,
    required this.tip,
    required this.resourceId,
  });

  final String title;
  final String focusBadge;
  final String text;
  final String tip;
  final String resourceId;
}
