import 'package:material_ui/material_ui.dart';

import '../models/practice_resource.dart';
import '../theme/app_theme.dart';

enum VocabCategory {
  everyday,
  communication,
  academic,
  workplace,
  travel;

  String get label => switch (this) {
        VocabCategory.everyday => 'Everyday',
        VocabCategory.communication => 'Communication',
        VocabCategory.academic => 'Academic',
        VocabCategory.workplace => 'Workplace',
        VocabCategory.travel => 'Travel',
      };

  IconData get icon => switch (this) {
        VocabCategory.everyday => Icons.wb_sunny_rounded,
        VocabCategory.communication => Icons.forum_rounded,
        VocabCategory.academic => Icons.school_rounded,
        VocabCategory.workplace => Icons.work_rounded,
        VocabCategory.travel => Icons.explore_rounded,
      };

  Color get accentColor => switch (this) {
        VocabCategory.everyday => AppColors.coral,
        VocabCategory.communication => AppColors.indigo,
        VocabCategory.academic => AppColors.violet,
        VocabCategory.workplace => AppColors.teal,
        VocabCategory.travel => AppColors.sky,
      };
}

class VocabEntry {
  const VocabEntry({
    required this.id,
    required this.word,
    required this.partOfSpeech,
    required this.ipa,
    required this.phoneticGuide,
    required this.meaning,
    required this.example,
    required this.synonyms,
    required this.category,
    required this.level,
  });

  final String id;
  final String word;
  final String partOfSpeech;
  final String ipa;
  final String phoneticGuide;
  final String meaning;
  final String example;
  final List<String> synonyms;
  final VocabCategory category;
  final DifficultyLevel level;

  Color get accentColor => category.accentColor;

  String get spokenWord => word;

  String get spokenDefinition => '$word. $partOfSpeech. $meaning';

  String get spokenExample => '$word. $example';
}

const List<VocabEntry> vocabularyEntries = <VocabEntry>[
  // ── EVERYDAY ──────────────────────────────────────────────────────────────
  VocabEntry(
    id: 'vocab_grateful',
    word: 'Grateful',
    partOfSpeech: 'adjective',
    ipa: '/ˈɡreɪt.fəl/',
    phoneticGuide: 'GRAYT-ful',
    meaning: 'Feeling or showing warm appreciation for kindness or good things.',
    example: 'I am grateful for the helpful feedback on my pronunciation.',
    synonyms: <String>['thankful', 'appreciative'],
    category: VocabCategory.everyday,
    level: DifficultyLevel.beginner,
  ),
  VocabEntry(
    id: 'vocab_serene',
    word: 'Serene',
    partOfSpeech: 'adjective',
    ipa: '/səˈriːn/',
    phoneticGuide: 'suh-REEN',
    meaning: 'Calm, peaceful, and free from worry or noise.',
    example: 'We practiced reading aloud beside the serene morning lake.',
    synonyms: <String>['calm', 'tranquil', 'peaceful'],
    category: VocabCategory.everyday,
    level: DifficultyLevel.intermediate,
  ),
  VocabEntry(
    id: 'vocab_resilient',
    word: 'Resilient',
    partOfSpeech: 'adjective',
    ipa: '/rɪˈzɪl.jənt/',
    phoneticGuide: 'ri-ZIL-yunt',
    meaning: 'Able to recover quickly and stay strong after difficulties.',
    example: 'Resilient learners keep practicing even when sounds feel tricky.',
    synonyms: <String>['adaptable', 'strong', 'determined'],
    category: VocabCategory.everyday,
    level: DifficultyLevel.intermediate,
  ),
  VocabEntry(
    id: 'vocab_eloquent',
    word: 'Eloquent',
    partOfSpeech: 'adjective',
    ipa: '/ˈɛl.ə.kwənt/',
    phoneticGuide: 'EL-uh-kwunt',
    meaning: 'Fluent, expressive, and persuasive in speaking or writing.',
    example: 'She gave an eloquent speech that moved the entire audience.',
    synonyms: <String>['expressive', 'fluent', 'graceful'],
    category: VocabCategory.everyday,
    level: DifficultyLevel.advanced,
  ),

  // ── COMMUNICATION ─────────────────────────────────────────────────────────
  VocabEntry(
    id: 'vocab_clarify',
    word: 'Clarify',
    partOfSpeech: 'verb',
    ipa: '/ˈklær.ɪ.faɪ/',
    phoneticGuide: 'KLAR-ih-fy',
    meaning: 'To make an idea or statement clearer and easier to understand.',
    example: 'Could you clarify how to stress the second syllable?',
    synonyms: <String>['explain', 'simplify'],
    category: VocabCategory.communication,
    level: DifficultyLevel.beginner,
  ),
  VocabEntry(
    id: 'vocab_concise',
    word: 'Concise',
    partOfSpeech: 'adjective',
    ipa: '/kənˈsaɪs/',
    phoneticGuide: 'kun-SYSE',
    meaning: 'Giving clear information using few, well-chosen words.',
    example: 'A concise answer is often easier for listeners to remember.',
    synonyms: <String>['brief', 'clear', 'succinct'],
    category: VocabCategory.communication,
    level: DifficultyLevel.intermediate,
  ),
  VocabEntry(
    id: 'vocab_empathy',
    word: 'Empathy',
    partOfSpeech: 'noun',
    ipa: '/ˈɛm.pə.θi/',
    phoneticGuide: 'EM-puh-thee',
    meaning: 'The ability to understand and share another person’s feelings.',
    example: 'Listening with empathy builds trust during tough conversations.',
    synonyms: <String>['compassion', 'understanding'],
    category: VocabCategory.communication,
    level: DifficultyLevel.intermediate,
  ),
  VocabEntry(
    id: 'vocab_articulate',
    word: 'Articulate',
    partOfSpeech: 'adjective',
    ipa: '/ɑːrˈtɪk.jʊ.lət/',
    phoneticGuide: 'ar-TIK-yoo-lit',
    meaning: 'Able to express thoughts and ideas clearly and distinctly.',
    example: 'Daily speaking drills help you become a more articulate speaker.',
    synonyms: <String>['clear', 'well-spoken'],
    category: VocabCategory.communication,
    level: DifficultyLevel.advanced,
  ),

  // ── ACADEMIC ──────────────────────────────────────────────────────────────
  VocabEntry(
    id: 'vocab_analyze',
    word: 'Analyze',
    partOfSpeech: 'verb',
    ipa: '/ˈæn.ə.laɪz/',
    phoneticGuide: 'AN-uh-lyze',
    meaning: 'To examine something carefully in detail to understand it better.',
    example: 'Let us analyze the rhythm of this sentence word by word.',
    synonyms: <String>['examine', 'study', 'inspect'],
    category: VocabCategory.academic,
    level: DifficultyLevel.beginner,
  ),
  VocabEntry(
    id: 'vocab_significant',
    word: 'Significant',
    partOfSpeech: 'adjective',
    ipa: '/sɪɡˈnɪf.ɪ.kənt/',
    phoneticGuide: 'sig-NIF-ih-kunt',
    meaning: 'Important or large enough to be noticed and have an effect.',
    example: 'Short daily sessions lead to significant improvement in clarity.',
    synonyms: <String>['important', 'notable', 'meaningful'],
    category: VocabCategory.academic,
    level: DifficultyLevel.intermediate,
  ),
  VocabEntry(
    id: 'vocab_perspective',
    word: 'Perspective',
    partOfSpeech: 'noun',
    ipa: '/pərˈspɛk.tɪv/',
    phoneticGuide: 'per-SPEK-tiv',
    meaning: 'A particular way of thinking about or viewing a situation.',
    example: 'Reading widely gives you a fresh perspective on global accents.',
    synonyms: <String>['viewpoint', 'outlook', 'angle'],
    category: VocabCategory.academic,
    level: DifficultyLevel.intermediate,
  ),
  VocabEntry(
    id: 'vocab_hypothesis',
    word: 'Hypothesis',
    partOfSpeech: 'noun',
    ipa: '/haɪˈpɒθ.ə.sɪs/',
    phoneticGuide: 'hy-POTH-uh-sis',
    meaning: 'A testable explanation proposed before gathering full evidence.',
    example: 'Our hypothesis is that slower pacing improves consonant clarity.',
    synonyms: <String>['theory', 'assumption'],
    category: VocabCategory.academic,
    level: DifficultyLevel.advanced,
  ),

  // ── WORKPLACE ─────────────────────────────────────────────────────────────
  VocabEntry(
    id: 'vocab_collaborate',
    word: 'Collaborate',
    partOfSpeech: 'verb',
    ipa: '/kəˈlæb.ə.reɪt/',
    phoneticGuide: 'kuh-LAB-uh-rayt',
    meaning: 'To work together smoothly with others toward a shared goal.',
    example: 'Our team loves to collaborate on creative student projects.',
    synonyms: <String>['cooperate', 'partner'],
    category: VocabCategory.workplace,
    level: DifficultyLevel.beginner,
  ),
  VocabEntry(
    id: 'vocab_diligent',
    word: 'Diligent',
    partOfSpeech: 'adjective',
    ipa: '/ˈdɪl.ɪ.dʒənt/',
    phoneticGuide: 'DIL-ih-junt',
    meaning: 'Showing steady, careful effort and dedication in your work.',
    example: 'Diligent practice for ten minutes daily beats cramming once a week.',
    synonyms: <String>['hardworking', 'dedicated', 'thorough'],
    category: VocabCategory.workplace,
    level: DifficultyLevel.intermediate,
  ),
  VocabEntry(
    id: 'vocab_initiative',
    word: 'Initiative',
    partOfSpeech: 'noun',
    ipa: '/ɪˈnɪʃ.ə.tɪv/',
    phoneticGuide: 'ih-NISH-uh-tiv',
    meaning: 'The ability to act independently and start helpful tasks early.',
    example: 'She showed great initiative by organizing the study group.',
    synonyms: <String>['drive', 'leadership', 'enterprise'],
    category: VocabCategory.workplace,
    level: DifficultyLevel.intermediate,
  ),
  VocabEntry(
    id: 'vocab_prioritize',
    word: 'Prioritize',
    partOfSpeech: 'verb',
    ipa: '/praɪˈɒr.ɪ.taɪz/',
    phoneticGuide: 'pry-OR-ih-tyze',
    meaning: 'To arrange tasks so the most important ones are handled first.',
    example: 'Prioritize tricky vowel contrasts before moving to fast twisters.',
    synonyms: <String>['rank', 'focus on'],
    category: VocabCategory.workplace,
    level: DifficultyLevel.advanced,
  ),

  // ── TRAVEL ────────────────────────────────────────────────────────────────
  VocabEntry(
    id: 'vocab_scenic',
    word: 'Scenic',
    partOfSpeech: 'adjective',
    ipa: '/ˈsiː.nɪk/',
    phoneticGuide: 'SEE-nik',
    meaning: 'Offering beautiful natural views and picturesque landscapes.',
    example: 'We took the scenic train route along the coast at sunrise.',
    synonyms: <String>['picturesque', 'beautiful'],
    category: VocabCategory.travel,
    level: DifficultyLevel.beginner,
  ),
  VocabEntry(
    id: 'vocab_navigate',
    word: 'Navigate',
    partOfSpeech: 'verb',
    ipa: '/ˈnæv.ɪ.ɡeɪt/',
    phoneticGuide: 'NAV-ih-gayt',
    meaning: 'To plan and find the right direction through a route or place.',
    example: 'Clear pronunciation makes it easier to navigate new cities.',
    synonyms: <String>['guide', 'steer', 'find your way'],
    category: VocabCategory.travel,
    level: DifficultyLevel.beginner,
  ),
  VocabEntry(
    id: 'vocab_hospitality',
    word: 'Hospitality',
    partOfSpeech: 'noun',
    ipa: '/ˌhɒs.pɪˈtæl.ə.ti/',
    phoneticGuide: 'hos-pih-TAL-ih-tee',
    meaning: 'Friendly, generous welcome and care shown to guests or visitors.',
    example: 'We thanked our hosts for their warm hospitality during our stay.',
    synonyms: <String>['warmth', 'generosity', 'welcome'],
    category: VocabCategory.travel,
    level: DifficultyLevel.intermediate,
  ),
  VocabEntry(
    id: 'vocab_itinerary',
    word: 'Itinerary',
    partOfSpeech: 'noun',
    ipa: '/aɪˈtɪn.ə.rer.i/',
    phoneticGuide: 'eye-TIN-uh-rer-ee',
    meaning: 'A detailed schedule or plan listing places to visit on a trip.',
    example: 'Review your travel itinerary carefully before leaving for the airport.',
    synonyms: <String>['schedule', 'route plan'],
    category: VocabCategory.travel,
    level: DifficultyLevel.advanced,
  ),
];
