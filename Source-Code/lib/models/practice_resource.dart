import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum ResourceCategory {
  vowels,
  consonants,
  wordStress,
  intonation,
  minimalPairs,
  tongueTwisters;

  String get label => switch (this) {
        ResourceCategory.vowels => 'Vowels',
        ResourceCategory.consonants => 'Consonants',
        ResourceCategory.wordStress => 'Word Stress',
        ResourceCategory.intonation => 'Intonation',
        ResourceCategory.minimalPairs => 'Minimal Pairs',
        ResourceCategory.tongueTwisters => 'Tongue Twisters',
      };

  String get shortLabel => switch (this) {
        ResourceCategory.vowels => 'Vowels',
        ResourceCategory.consonants => 'Consonants',
        ResourceCategory.wordStress => 'Stress',
        ResourceCategory.intonation => 'Intonation',
        ResourceCategory.minimalPairs => 'Pairs',
        ResourceCategory.tongueTwisters => 'Twisters',
      };

  String get description => switch (this) {
        ResourceCategory.vowels => 'Length, clarity, and vowel glides',
        ResourceCategory.consonants => 'Tongue, lip, and airflow precision',
        ResourceCategory.wordStress => 'Syllable emphasis & rhythm',
        ResourceCategory.intonation => 'Pitch curves, linking & pausing',
        ResourceCategory.minimalPairs => 'Contrast easily confused sounds',
        ResourceCategory.tongueTwisters => 'Agility, pacing & articulation',
      };

  IconData get icon => switch (this) {
        ResourceCategory.vowels => Icons.graphic_eq_rounded,
        ResourceCategory.consonants => Icons.record_voice_over_rounded,
        ResourceCategory.wordStress => Icons.equalizer_rounded,
        ResourceCategory.intonation => Icons.waves_rounded,
        ResourceCategory.minimalPairs => Icons.compare_arrows_rounded,
        ResourceCategory.tongueTwisters => Icons.speed_rounded,
      };

  Color get accentColor => switch (this) {
        ResourceCategory.vowels => AppColors.indigo,
        ResourceCategory.consonants => AppColors.coral,
        ResourceCategory.wordStress => AppColors.amber,
        ResourceCategory.intonation => AppColors.sky,
        ResourceCategory.minimalPairs => AppColors.teal,
        ResourceCategory.tongueTwisters => AppColors.rose,
      };

  static ResourceCategory fromKey(String? key) {
    for (final value in ResourceCategory.values) {
      if (value.name == key) return value;
    }
    return ResourceCategory.vowels;
  }
}

enum DifficultyLevel {
  beginner,
  intermediate,
  advanced;

  String get label => switch (this) {
        DifficultyLevel.beginner => 'Beginner',
        DifficultyLevel.intermediate => 'Intermediate',
        DifficultyLevel.advanced => 'Advanced',
      };

  Color get color => switch (this) {
        DifficultyLevel.beginner => AppColors.teal,
        DifficultyLevel.intermediate => AppColors.amber,
        DifficultyLevel.advanced => AppColors.rose,
      };

  static DifficultyLevel fromKey(String? key) {
    for (final value in DifficultyLevel.values) {
      if (value.name == key) return value;
    }
    return DifficultyLevel.beginner;
  }
}

enum ConfidenceLevel {
  needsWork,
  gettingThere,
  mastered;

  String get label => switch (this) {
        ConfidenceLevel.needsWork => 'Needs Work',
        ConfidenceLevel.gettingThere => 'Getting There',
        ConfidenceLevel.mastered => 'Mastered',
      };

  IconData get icon => switch (this) {
        ConfidenceLevel.needsWork => Icons.refresh_rounded,
        ConfidenceLevel.gettingThere => Icons.trending_up_rounded,
        ConfidenceLevel.mastered => Icons.verified_rounded,
      };

  Color get color => switch (this) {
        ConfidenceLevel.needsWork => AppColors.coral,
        ConfidenceLevel.gettingThere => AppColors.amber,
        ConfidenceLevel.mastered => AppColors.teal,
      };

  static ConfidenceLevel? fromKey(String? key) {
    if (key == null) return null;
    for (final value in ConfidenceLevel.values) {
      if (value.name == key) return value;
    }
    return null;
  }
}

class MouthGuide {
  const MouthGuide({
    required this.lips,
    required this.tongue,
    required this.airflow,
    required this.commonMistake,
    required this.proTip,
  });

  final String lips;
  final String tongue;
  final String airflow;
  final String commonMistake;
  final String proTip;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'lips': lips,
        'tongue': tongue,
        'airflow': airflow,
        'commonMistake': commonMistake,
        'proTip': proTip,
      };

  factory MouthGuide.fromJson(Map<String, dynamic> json) => MouthGuide(
        lips: (json['lips'] as String?) ?? 'Keep lips relaxed and natural.',
        tongue: (json['tongue'] as String?) ??
            'Position tongue comfortably near the center.',
        airflow: (json['airflow'] as String?) ?? 'Use steady, even breath.',
        commonMistake: (json['commonMistake'] as String?) ??
            'Rushing through the sound without pausing.',
        proTip: (json['proTip'] as String?) ??
            'Repeat slowly three times before speeding up.',
      );
}

class WordDrill {
  const WordDrill({
    required this.word,
    required this.ipa,
    required this.syllables,
    required this.stressedIndex,
    required this.cue,
  });

  final String word;
  final String ipa;
  final List<String> syllables;
  final int stressedIndex;
  final String cue;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'word': word,
        'ipa': ipa,
        'syllables': syllables,
        'stressedIndex': stressedIndex,
        'cue': cue,
      };

  factory WordDrill.fromJson(Map<String, dynamic> json) => WordDrill(
        word: (json['word'] as String?) ?? '',
        ipa: (json['ipa'] as String?) ?? '',
        syllables: ((json['syllables'] as List<dynamic>?) ?? <dynamic>[])
            .map((e) => e.toString())
            .toList(),
        stressedIndex: (json['stressedIndex'] as num?)?.toInt() ?? 0,
        cue: (json['cue'] as String?) ?? '',
      );
}

class PracticeResource {
  const PracticeResource({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.ipaSymbol,
    required this.category,
    required this.level,
    required this.durationMinutes,
    required this.summary,
    required this.tags,
    required this.mouthGuide,
    required this.words,
    required this.sentences,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String ipaSymbol;
  final ResourceCategory category;
  final DifficultyLevel level;
  final int durationMinutes;
  final String summary;
  final List<String> tags;
  final MouthGuide mouthGuide;
  final List<WordDrill> words;
  final List<String> sentences;
  final bool isCustom;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'ipaSymbol': ipaSymbol,
        'category': category.name,
        'level': level.name,
        'durationMinutes': durationMinutes,
        'summary': summary,
        'tags': tags,
        'mouthGuide': mouthGuide.toJson(),
        'words': words.map((w) => w.toJson()).toList(),
        'sentences': sentences,
        'isCustom': isCustom,
      };

  factory PracticeResource.fromJson(Map<String, dynamic> json) =>
      PracticeResource(
        id: (json['id'] as String?) ??
            'custom_${DateTime.now().millisecondsSinceEpoch}',
        title: (json['title'] as String?) ?? 'Custom Practice',
        subtitle: (json['subtitle'] as String?) ?? 'Personal pronunciation card',
        ipaSymbol: (json['ipaSymbol'] as String?) ?? '/·/',
        category: ResourceCategory.fromKey(json['category'] as String?),
        level: DifficultyLevel.fromKey(json['level'] as String?),
        durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 4,
        summary: (json['summary'] as String?) ?? '',
        tags: ((json['tags'] as List<dynamic>?) ?? <dynamic>[])
            .map((e) => e.toString())
            .toList(),
        mouthGuide: MouthGuide.fromJson(
          (json['mouthGuide'] as Map<String, dynamic>?) ?? <String, dynamic>{},
        ),
        words: ((json['words'] as List<dynamic>?) ?? <dynamic>[])
            .map((e) => WordDrill.fromJson(e as Map<String, dynamic>))
            .toList(),
        sentences: ((json['sentences'] as List<dynamic>?) ?? <dynamic>[])
            .map((e) => e.toString())
            .toList(),
        isCustom: (json['isCustom'] as bool?) ?? true,
      );
}
