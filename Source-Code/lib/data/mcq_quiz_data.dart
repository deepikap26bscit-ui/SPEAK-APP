import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum McqTopic {
  all,
  vocabulary,
  pronunciation;

  String get label => switch (this) {
        McqTopic.all => 'Mixed Quiz',
        McqTopic.vocabulary => 'Vocabulary',
        McqTopic.pronunciation => 'Pronunciation',
      };

  IconData get icon => switch (this) {
        McqTopic.all => Icons.quiz_rounded,
        McqTopic.vocabulary => Icons.menu_book_rounded,
        McqTopic.pronunciation => Icons.record_voice_over_rounded,
      };

  Color get accentColor => switch (this) {
        McqTopic.all => AppColors.indigo,
        McqTopic.vocabulary => AppColors.violet,
        McqTopic.pronunciation => AppColors.coral,
      };
}

class McqQuestion {
  const McqQuestion({
    required this.id,
    required this.topic,
    required this.prompt,
    required this.focusWord,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.spokenText,
  });

  final String id;
  final McqTopic topic;
  final String prompt;
  final String focusWord;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? spokenText;
}

const List<McqQuestion> mcqQuestions = <McqQuestion>[
  // ── VOCABULARY (8) ────────────────────────────────────────────────────────
  McqQuestion(
    id: 'mcq_v1',
    topic: McqTopic.vocabulary,
    prompt: 'What does the word "Articulate" mean?',
    focusWord: 'Articulate',
    spokenText: 'Articulate',
    options: <String>[
      'Able to express ideas clearly and distinctly',
      'Feeling tired after a long journey',
      'Afraid to speak in front of others',
      'Written in tiny handwriting',
    ],
    correctIndex: 0,
    explanation:
        'An articulate speaker expresses thoughts smoothly, clearly, and effectively.',
  ),
  McqQuestion(
    id: 'mcq_v2',
    topic: McqTopic.vocabulary,
    prompt: 'Which word is a synonym for "Concise"?',
    focusWord: 'Concise',
    spokenText: 'Concise',
    options: <String>[
      'Confusing',
      'Brief and clear',
      'Noisy',
      'Delayed',
    ],
    correctIndex: 1,
    explanation:
        '"Concise" means expressing important information in just a few clear words.',
  ),
  McqQuestion(
    id: 'mcq_v3',
    topic: McqTopic.vocabulary,
    prompt: 'Choose the best meaning of "Resilient".',
    focusWord: 'Resilient',
    spokenText: 'Resilient',
    options: <String>[
      'Easily forgotten after one day',
      'Quietly refusing to listen',
      'Able to recover quickly from difficulties',
      'Only used in formal writing',
    ],
    correctIndex: 2,
    explanation:
        'Resilient learners bounce back from mistakes and keep improving steadily.',
  ),
  McqQuestion(
    id: 'mcq_v4',
    topic: McqTopic.vocabulary,
    prompt: 'What does "Clarify" mean in a conversation?',
    focusWord: 'Clarify',
    spokenText: 'Clarify',
    options: <String>[
      'To end a conversation early',
      'To make an idea clearer to understand',
      'To whisper very softly',
      'To change the topic completely',
    ],
    correctIndex: 1,
    explanation:
        'To clarify means to explain something more clearly so there is no confusion.',
  ),
  McqQuestion(
    id: 'mcq_v5',
    topic: McqTopic.vocabulary,
    prompt: 'Which word best fits: "We thanked our hosts for their warm ___."',
    focusWord: 'Travel & Kindness',
    options: <String>[
      'Itinerary',
      'Hypothesis',
      'Hospitality',
      'Chaos',
    ],
    correctIndex: 2,
    explanation:
        '"Hospitality" is friendly, generous care and welcome offered to guests.',
  ),
  McqQuestion(
    id: 'mcq_v6',
    topic: McqTopic.vocabulary,
    prompt: 'What is an "Itinerary"?',
    focusWord: 'Itinerary',
    spokenText: 'Itinerary',
    options: <String>[
      'A type of vowel sound',
      'A detailed schedule for a trip',
      'A polite greeting at breakfast',
      'A musical tone curve',
    ],
    correctIndex: 1,
    explanation:
        'An itinerary lists the planned places, times, and stops for a journey.',
  ),
  McqQuestion(
    id: 'mcq_v7',
    topic: McqTopic.vocabulary,
    prompt: 'What does "Diligent" describe?',
    focusWord: 'Diligent',
    spokenText: 'Diligent',
    options: <String>[
      'Careless and rushed',
      'Steady, careful, and hardworking effort',
      'Loud and impatient',
      'Difficult to pronounce',
    ],
    correctIndex: 1,
    explanation:
        'Diligent practice means showing consistent, thoughtful effort every day.',
  ),
  McqQuestion(
    id: 'mcq_v8',
    topic: McqTopic.vocabulary,
    prompt: 'What does "Luminous" mean?',
    focusWord: 'Luminous',
    spokenText: 'Luminous',
    options: <String>[
      'Heavy and dark',
      'Bright, shining, or wonderfully clear',
      'Very short in duration',
      'Slightly annoyed',
    ],
    correctIndex: 1,
    explanation:
        '"Luminous" means glowing with light or brilliantly easy to understand.',
  ),

  // ── PRONUNCIATION (8) ─────────────────────────────────────────────────────
  McqQuestion(
    id: 'mcq_p1',
    topic: McqTopic.pronunciation,
    prompt: 'Which letter is silent in the word "Receipt"?',
    focusWord: 'Receipt',
    spokenText: 'Receipt',
    options: <String>[
      'r',
      'c',
      'p',
      't',
    ],
    correctIndex: 2,
    explanation:
        'The "p" is completely silent — pronounce "receipt" as ri-SEET (/rɪˈsiːt/).',
  ),
  McqQuestion(
    id: 'mcq_p2',
    topic: McqTopic.pronunciation,
    prompt: 'Which is the correct everyday pronunciation of "Wednesday"?',
    focusWord: 'Wednesday',
    spokenText: 'Wednesday',
    options: <String>[
      'WED-nes-day',
      'WENZ-day',
      'WEN-dee-say',
      'WEED-nes-day',
    ],
    correctIndex: 1,
    explanation:
        'The first "d" is silent — blend smoothly into two beats: WENZ-day (/ˈwɛnz.deɪ/).',
  ),
  McqQuestion(
    id: 'mcq_p3',
    topic: McqTopic.pronunciation,
    prompt: 'Which syllable receives primary stress in "Pronunciation"?',
    focusWord: 'Pronunciation',
    spokenText: 'Pronunciation',
    options: <String>[
      'pro',
      'nun',
      'a (before -tion)',
      'tion',
    ],
    correctIndex: 2,
    explanation:
        'Words ending in "-tion" pull primary stress right before the suffix: pruh-NUN-see-AY-shun.',
  ),
  McqQuestion(
    id: 'mcq_p4',
    topic: McqTopic.pronunciation,
    prompt: 'Which word sounds identical to "Suite"?',
    focusWord: 'Suite',
    spokenText: 'Suite',
    options: <String>[
      'Suit',
      'Sweet',
      'Sweat',
      'Sit',
    ],
    correctIndex: 1,
    explanation:
        '"Suite" (a set of rooms or software tools) is pronounced SWEET (/swiːt/).',
  ),
  McqQuestion(
    id: 'mcq_p5',
    topic: McqTopic.pronunciation,
    prompt: 'How many syllables are naturally spoken in "Comfortable"?',
    focusWord: 'Comfortable',
    spokenText: 'Comfortable',
    options: <String>[
      '2 beats',
      '3 beats (KUMF-ter-bul)',
      '5 heavy beats',
      '1 beat',
    ],
    correctIndex: 1,
    explanation:
        'In natural speech, "comfortable" smoothly compresses into 3 beats: KUMF-ter-bul.',
  ),
  McqQuestion(
    id: 'mcq_p6',
    topic: McqTopic.pronunciation,
    prompt: 'What opening sound does "Chaos" begin with?',
    focusWord: 'Chaos',
    spokenText: 'Chaos',
    options: <String>[
      '/tʃ/ like "chair"',
      '/ʃ/ like "ship"',
      '/k/ like "key" (KAY-os)',
      '/s/ like "sun"',
    ],
    correctIndex: 2,
    explanation:
        'The "ch" in "chaos" is pronounced like a crisp /k/: KAY-os (/ˈkeɪ.ɒs/).',
  ),
  McqQuestion(
    id: 'mcq_p7',
    topic: McqTopic.pronunciation,
    prompt: 'Which letter is silent in "Debt"?',
    focusWord: 'Debt',
    spokenText: 'Debt',
    options: <String>[
      'd',
      'e',
      'b',
      't',
    ],
    correctIndex: 2,
    explanation:
        'Never close your lips for "b" — "debt" is pronounced cleanly as DET (/dɛt/).',
  ),
  McqQuestion(
    id: 'mcq_p8',
    topic: McqTopic.pronunciation,
    prompt: 'How is the word "Queue" pronounced?',
    focusWord: 'Queue',
    spokenText: 'Queue',
    options: <String>[
      'KOO-eh-oo',
      'KYOO (like the letter Q)',
      'KWAY',
      'KWOO-ee',
    ],
    correctIndex: 1,
    explanation:
        'All four trailing vowels are silent — "queue" sounds just like the letter "Q" (/kjuː/).',
  ),
];

List<McqQuestion> questionsForTopic(McqTopic topic) {
  return switch (topic) {
    McqTopic.vocabulary =>
      mcqQuestions.where((q) => q.topic == McqTopic.vocabulary).toList(),
    McqTopic.pronunciation =>
      mcqQuestions.where((q) => q.topic == McqTopic.pronunciation).toList(),
    McqTopic.all => <McqQuestion>[
        ...mcqQuestions.where((q) => q.topic == McqTopic.vocabulary).take(5),
        ...mcqQuestions.where((q) => q.topic == McqTopic.pronunciation).take(5),
      ],
  };
}
