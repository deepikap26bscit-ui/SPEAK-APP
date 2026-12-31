import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum GrammarCategory {
  partsOfSpeech,
  tenses,
  sentenceBasics,
  commonRules;

  String get label => switch (this) {
        GrammarCategory.partsOfSpeech => 'Parts of Speech',
        GrammarCategory.tenses => 'Tenses',
        GrammarCategory.sentenceBasics => 'Sentence Basics',
        GrammarCategory.commonRules => 'Common Rules',
      };

  IconData get icon => switch (this) {
        GrammarCategory.partsOfSpeech => Icons.category_rounded,
        GrammarCategory.tenses => Icons.schedule_rounded,
        GrammarCategory.sentenceBasics => Icons.short_text_rounded,
        GrammarCategory.commonRules => Icons.rule_rounded,
      };

  Color get accentColor => switch (this) {
        GrammarCategory.partsOfSpeech => AppColors.indigo,
        GrammarCategory.tenses => AppColors.coral,
        GrammarCategory.sentenceBasics => AppColors.teal,
        GrammarCategory.commonRules => AppColors.amber,
      };
}

class GrammarExample {
  const GrammarExample({
    required this.correct,
    required this.note,
    this.avoid,
  });

  final String correct;
  final String note;
  final String? avoid;
}

class GrammarQuickCheck {
  const GrammarQuickCheck({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class GrammarLesson {
  const GrammarLesson({
    required this.id,
    required this.title,
    required this.formulaBadge,
    required this.summary,
    required this.explanation,
    required this.rules,
    required this.examples,
    required this.quickCheck,
    required this.category,
  });

  final String id;
  final String title;
  final String formulaBadge;
  final String summary;
  final String explanation;
  final List<String> rules;
  final List<GrammarExample> examples;
  final GrammarQuickCheck quickCheck;
  final GrammarCategory category;

  Color get accentColor => category.accentColor;
}

const List<GrammarLesson> grammarLessons = <GrammarLesson>[
  // ── PARTS OF SPEECH ───────────────────────────────────────────────────────
  GrammarLesson(
    id: 'gram_nouns_pronouns',
    title: 'Nouns & Pronouns',
    formulaBadge: 'teacher → she',
    summary: 'Name people, places, and things — and avoid repeating names.',
    explanation:
        'A noun names a person, place, thing, or idea (like "student", "park", or "book"). A pronoun replaces a noun so your sentences sound natural instead of repetitive.',
    rules: <String>[
      'Use subject pronouns (I, you, he, she, it, we, they) before the verb.',
      'Use object pronouns (me, him, her, us, them) after the verb or preposition.',
      'Capitalize proper nouns like names, cities, and days of the week.',
    ],
    examples: <GrammarExample>[
      GrammarExample(
        correct: 'Maya loves English. She practices every morning.',
        note: '"She" smoothly replaces the name "Maya".',
      ),
      GrammarExample(
        correct: 'The teacher helped us with pronunciation.',
        note: 'Use "us" after the verb "helped".',
        avoid: 'The teacher helped we.',
      ),
      GrammarExample(
        correct: 'We visited Chennai on Sunday.',
        note: 'Proper nouns ("Chennai", "Sunday") start with capital letters.',
      ),
    ],
    quickCheck: GrammarQuickCheck(
      question: 'Choose the right pronoun: "Arun is tired. ___ wants to rest."',
      options: <String>['He', 'Him', 'His'],
      correctIndex: 0,
      explanation: 'Use the subject pronoun "He" before the verb "wants".',
    ),
    category: GrammarCategory.partsOfSpeech,
  ),
  GrammarLesson(
    id: 'gram_be_verb',
    title: 'The Verb "To Be"',
    formulaBadge: 'am · is · are',
    summary: 'Describe who someone is, how they feel, or where they are.',
    explanation:
        'The verb "to be" connects the subject to a description, identity, or location. In the present tense, it takes three simple forms: am, is, and are.',
    rules: <String>[
      'I → am (I am ready.)',
      'He / She / It / one thing → is (She is kind.)',
      'You / We / They / plural → are (They are happy.)',
    ],
    examples: <GrammarExample>[
      GrammarExample(
        correct: 'I am proud of my daily progress.',
        note: 'Always pair "I" with "am".',
      ),
      GrammarExample(
        correct: 'This pronunciation guide is very clear.',
        note: 'Singular noun ("guide") takes "is".',
        avoid: 'This pronunciation guide are very clear.',
      ),
      GrammarExample(
        correct: 'We are practicing together right now.',
        note: 'Pair "We" with "are".',
      ),
    ],
    quickCheck: GrammarQuickCheck(
      question: 'Pick the correct form: "My friends ___ at the library."',
      options: <String>['am', 'is', 'are'],
      correctIndex: 2,
      explanation: '"My friends" is plural, so it takes "are".',
    ),
    category: GrammarCategory.partsOfSpeech,
  ),
  GrammarLesson(
    id: 'gram_adj_adv',
    title: 'Adjectives & Adverbs',
    formulaBadge: 'calm · calmly',
    summary: 'Add color to nouns with adjectives and to verbs with adverbs.',
    explanation:
        'Adjectives describe nouns (what something is like). Adverbs describe verbs, adjectives, or actions (how, when, or how often something happens).',
    rules: <String>[
      'Place adjectives before a noun: "a clear voice".',
      'Many adverbs end in "-ly": slow → slowly, careful → carefully.',
      'Some words stay the same or irregular: good (adj.) → well (adv.).',
    ],
    examples: <GrammarExample>[
      GrammarExample(
        correct: 'She has a calm voice and speaks calmly.',
        note: '"calm" describes the noun "voice"; "calmly" describes "speaks".',
      ),
      GrammarExample(
        correct: 'Please read the sentence slowly.',
        note: 'Use the adverb "slowly" to describe the action "read".',
        avoid: 'Please read the sentence slow.',
      ),
      GrammarExample(
        correct: 'He speaks English very well.',
        note: '"well" is the adverb form of "good".',
      ),
    ],
    quickCheck: GrammarQuickCheck(
      question: 'Choose the right word: "She spoke ___ during the talk."',
      options: <String>['clear', 'clearly', 'clearness'],
      correctIndex: 1,
      explanation: 'Use the adverb "clearly" to describe the verb "spoke".',
    ),
    category: GrammarCategory.partsOfSpeech,
  ),

  // ── TENSES ────────────────────────────────────────────────────────────────
  GrammarLesson(
    id: 'gram_simple_present',
    title: 'Simple Present Tense',
    formulaBadge: 'V1 / V1 + s',
    summary: 'Talk about daily habits, routines, and general facts.',
    explanation:
        'Use the simple present for actions you do regularly, routines, likes, and facts that are always true.',
    rules: <String>[
      'With I / you / we / they, use the base verb: "I read".',
      'With he / she / it, add -s or -es: "She reads", "He watches".',
      'Common time clues: every day, always, usually, often.',
    ],
    examples: <GrammarExample>[
      GrammarExample(
        correct: 'I practice speaking every morning.',
        note: 'Regular daily habit with "I" uses base verb "practice".',
      ),
      GrammarExample(
        correct: 'He listens to one word every day.',
        note: 'Add "-s" after "He / She / It".',
        avoid: 'He listen to one word every day.',
      ),
      GrammarExample(
        correct: 'The sun rises in the east.',
        note: 'Use simple present for timeless facts.',
      ),
    ],
    quickCheck: GrammarQuickCheck(
      question: 'Complete the sentence: "Priya ___ English every evening."',
      options: <String>['study', 'studies', 'studying'],
      correctIndex: 1,
      explanation: '"Priya" is third-person singular (she), so add -ies: "studies".',
    ),
    category: GrammarCategory.tenses,
  ),
  GrammarLesson(
    id: 'gram_simple_past',
    title: 'Simple Past Tense',
    formulaBadge: 'V2 · -ed',
    summary: 'Describe completed actions that happened in the past.',
    explanation:
        'Use the simple past for events that started and finished at a specific time before now — like yesterday, last week, or earlier today.',
    rules: <String>[
      'Regular verbs add -ed: practice → practiced, listen → listened.',
      'Irregular verbs change form: go → went, speak → spoke, learn → learnt/learned.',
      'Use "did not + base verb" for negatives: "I did not go".',
    ],
    examples: <GrammarExample>[
      GrammarExample(
        correct: 'We finished three listening drills yesterday.',
        note: 'Regular past verb "finished" for a completed action.',
      ),
      GrammarExample(
        correct: 'She spoke clearly during the meeting.',
        note: '"spoke" is the irregular past form of "speak".',
        avoid: 'She speaked clearly during the meeting.',
      ),
      GrammarExample(
        correct: 'I did not miss my lesson last night.',
        note: 'Keep the main verb in base form after "did not".',
      ),
    ],
    quickCheck: GrammarQuickCheck(
      question: 'Pick the correct verb: "Yesterday I ___ a new word."',
      options: <String>['learn', 'learned', 'learning'],
      correctIndex: 1,
      explanation: '"Yesterday" signals simple past, so use "learned".',
    ),
    category: GrammarCategory.tenses,
  ),
  GrammarLesson(
    id: 'gram_simple_future',
    title: 'Simple Future Tense',
    formulaBadge: 'will + V1',
    summary: 'Share plans, promises, and predictions for tomorrow.',
    explanation:
        'Use "will + base verb" for quick decisions, promises, or future predictions. Use "am/is/are going to + base verb" for plans you already decided.',
    rules: <String>[
      'After "will", always use the base verb (no -s, no -ed, no -ing).',
      'Negative form: will not (won’t) + base verb.',
      'Planned future: "I am going to review my notes tonight."',
    ],
    examples: <GrammarExample>[
      GrammarExample(
        correct: 'I will practice ten new words tomorrow.',
        note: 'Always follow "will" with the base verb "practice".',
        avoid: 'I will practicing ten new words tomorrow.',
      ),
      GrammarExample(
        correct: 'She is going to join the speaking club.',
        note: 'Use "going to" for a plan already decided.',
      ),
      GrammarExample(
        correct: 'We won’t give up on difficult sounds.',
        note: '"won’t" is the natural contraction of "will not".',
      ),
    ],
    quickCheck: GrammarQuickCheck(
      question: 'Complete: "They will ___ the exam next week."',
      options: <String>['passed', 'passing', 'pass'],
      correctIndex: 2,
      explanation: 'After "will", always use the simple base verb: "pass".',
    ),
    category: GrammarCategory.tenses,
  ),

  // ── SENTENCE BASICS ───────────────────────────────────────────────────────
  GrammarLesson(
    id: 'gram_articles',
    title: 'Articles: A, An & The',
    formulaBadge: 'a · an · the',
    summary: 'Choose the right tiny word before singular nouns.',
    explanation:
        'Articles tell listeners whether you mean any general thing (a/an) or one specific thing both of you know (the). Focus on the starting SOUND, not just the letter!',
    rules: <String>[
      'Use "a" before consonant sounds: a book, a university (/j/).',
      'Use "an" before vowel sounds: an apple, an hour (silent h).',
      'Use "the" for something specific or already mentioned.',
    ],
    examples: <GrammarExample>[
      GrammarExample(
        correct: 'I ate an apple and drank a glass of water.',
        note: '"apple" starts with a vowel sound; "glass" starts with a consonant sound.',
      ),
      GrammarExample(
        correct: 'She waited for an hour outside.',
        note: '"hour" starts with a vowel sound because "h" is silent.',
        avoid: 'She waited for a hour outside.',
      ),
      GrammarExample(
        correct: 'Please close the door near you.',
        note: '"the" points to one specific door.',
      ),
    ],
    quickCheck: GrammarQuickCheck(
      question: 'Choose the article: "He carried ___ umbrella."',
      options: <String>['a', 'an', 'the'],
      correctIndex: 1,
      explanation: '"Umbrella" starts with the vowel sound /ʌ/, so use "an".',
    ),
    category: GrammarCategory.sentenceBasics,
  ),
  GrammarLesson(
    id: 'gram_sv_agreement',
    title: 'Subject-Verb Agreement',
    formulaBadge: 'He plays · They play',
    summary: 'Match singular subjects with singular verbs effortlessly.',
    explanation:
        'The subject and verb in a sentence must agree in number. One person or thing takes a singular verb; two or more take a plural verb.',
    rules: <String>[
      'Singular subject → verb ends in -s in present tense (The dog runs).',
      'Plural subject → base verb without -s (The dogs run).',
      'Watch words like "everyone" and "each" — they are singular (Everyone learns).',
    ],
    examples: <GrammarExample>[
      GrammarExample(
        correct: 'The student writes clearly in her notebook.',
        note: 'One "student" → "writes".',
        avoid: 'The student write clearly.',
      ),
      GrammarExample(
        correct: 'Both students practice aloud together.',
        note: 'Plural "Both students" → "practice".',
      ),
      GrammarExample(
        correct: 'Everyone enjoys a friendly classroom.',
        note: '"Everyone" is grammatically singular → "enjoys".',
      ),
    ],
    quickCheck: GrammarQuickCheck(
      question: 'Pick the correct verb: "Each lesson ___ helpful examples."',
      options: <String>['has', 'have', 'having'],
      correctIndex: 0,
      explanation: '"Each" is singular, so pair it with "has".',
    ),
    category: GrammarCategory.sentenceBasics,
  ),
  GrammarLesson(
    id: 'gram_questions',
    title: 'Asking Simple Questions',
    formulaBadge: 'Do / Does / WH-',
    summary: 'Form polite, clear everyday questions accurately.',
    explanation:
        'Use "Do" or "Does" to form yes/no questions in the present tense, and place WH-words (Who, What, Where, When, Why, How) right at the start for details.',
    rules: <String>[
      'Do + I / you / we / they + base verb: "Do you like tea?"',
      'Does + he / she / it + base verb: "Does she speak Tamil?"',
      'Keep the main verb simple (no -s) after "Does".',
    ],
    examples: <GrammarExample>[
      GrammarExample(
        correct: 'Do you practice pronunciation every day?',
        note: 'Yes/no question with "you" uses "Do".',
      ),
      GrammarExample(
        correct: 'Does he live near the campus?',
        note: 'No "-s" on "live" because "Does" carries it.',
        avoid: 'Does he lives near the campus?',
      ),
      GrammarExample(
        correct: 'Where is the main library?',
        note: 'WH-word goes first for specific information.',
      ),
    ],
    quickCheck: GrammarQuickCheck(
      question: 'Choose the right start: "___ she know the answer?"',
      options: <String>['Do', 'Does', 'Is'],
      correctIndex: 1,
      explanation: 'With "she" and base verb "know", use "Does".',
    ),
    category: GrammarCategory.sentenceBasics,
  ),

  // ── COMMON RULES ──────────────────────────────────────────────────────────
  GrammarLesson(
    id: 'gram_prepositions',
    title: 'Prepositions: In, On & At',
    formulaBadge: 'in · on · at',
    summary: 'Pick the right word for times, dates, and places.',
    explanation:
        'Think of "in, on, at" like a pyramid going from BIG to SMALL: "in" is big/general, "on" is medium/specific days or surfaces, and "at" is exact/tiny points.',
    rules: <String>[
      'IN → months, years, cities, enclosed spaces (in June, in Chennai, in a room).',
      'ON → days, dates, flat surfaces (on Monday, on May 4, on the table).',
      'AT → exact times, specific spots (at 9:00 AM, at the gate, at home).',
    ],
    examples: <GrammarExample>[
      GrammarExample(
        correct: 'Our workshop starts at 10 AM on Wednesday in July.',
        note: 'Exact time (at) → day (on) → month (in).',
      ),
      GrammarExample(
        correct: 'Your notebook is on the desk.',
        note: 'Use "on" for flat surfaces.',
        avoid: 'Your notebook is in the desk surface.',
      ),
      GrammarExample(
        correct: 'We are meeting at the main entrance.',
        note: 'Use "at" for a specific meeting point.',
      ),
    ],
    quickCheck: GrammarQuickCheck(
      question: 'Fill in: "The train arrives ___ 8:30 AM."',
      options: <String>['in', 'on', 'at'],
      correctIndex: 2,
      explanation: 'Use "at" for exact clock times like 8:30 AM.',
    ),
    category: GrammarCategory.commonRules,
  ),
  GrammarLesson(
    id: 'gram_plurals',
    title: 'Singular & Plural Nouns',
    formulaBadge: 'book → books',
    summary: 'Turn one item into many with regular and irregular plurals.',
    explanation:
        'Singular means one; plural means two or more. Most English nouns simply add "-s", while a few common ones follow special patterns.',
    rules: <String>[
      'Most nouns add -s: pen → pens, word → words.',
      'Nouns ending in -s, -sh, -ch, -x add -es: bus → buses, watch → watches.',
      'Common irregular plurals: child → children, person → people, tooth → teeth.',
    ],
    examples: <GrammarExample>[
      GrammarExample(
        correct: 'I learned five new words and two boxes of cards.',
        note: 'Add "-s" to "word" and "-es" to "box".',
      ),
      GrammarExample(
        correct: 'Many children enjoy alphabet audio songs.',
        note: '"children" is already plural — never add "-s".',
        avoid: 'Many childrens enjoy audio songs.',
      ),
      GrammarExample(
        correct: 'Those people speak with calm clarity.',
        note: '"people" is the plural of "person".',
      ),
    ],
    quickCheck: GrammarQuickCheck(
      question: 'Pick the correct plural of "child":',
      options: <String>['childs', 'children', 'childrens'],
      correctIndex: 1,
      explanation: '"Child" has the irregular plural "children" (no -s needed).',
    ),
    category: GrammarCategory.commonRules,
  ),
  GrammarLesson(
    id: 'gram_there_is_are',
    title: 'There is vs. There are',
    formulaBadge: '1 → is · 2+ → are',
    summary: 'Say smoothly that something exists or is present.',
    explanation:
        'Start sentences with "There is" when talking about one single thing (or an uncountable noun like water). Use "There are" for two or more things.',
    rules: <String>[
      'There is + singular / uncountable noun (There is a chair. There is milk.)',
      'There are + plural noun (There are three chairs.)',
      'Question forms flip the words: "Is there…?" / "Are there…?"',
    ],
    examples: <GrammarExample>[
      GrammarExample(
        correct: 'There is a quiet room on the second floor.',
        note: 'Use "There is" for one singular "room".',
      ),
      GrammarExample(
        correct: 'There are 26 letters in the English alphabet.',
        note: 'Use "There are" for plural "26 letters".',
        avoid: 'There is 26 letters in the English alphabet.',
      ),
      GrammarExample(
        correct: 'Is there enough time for one more example?',
        note: '"time" is uncountable, so it pairs with "Is there".',
      ),
    ],
    quickCheck: GrammarQuickCheck(
      question: 'Choose correctly: "___ five vowels in English."',
      options: <String>['There is', 'There are', 'There am'],
      correctIndex: 1,
      explanation: '"Five vowels" is plural, so use "There are".',
    ),
    category: GrammarCategory.commonRules,
  ),
];
