class SentenceBuildPuzzle {
  const SentenceBuildPuzzle({
    required this.id,
    required this.goal,
    required this.correctWords,
    required this.shuffledWords,
    required this.hint,
  });

  final String id;
  final String goal;
  final List<String> correctWords;
  final List<String> shuffledWords;
  final String hint;

  String get fullSentence => correctWords.join(' ');
}

class LetterSortRound {
  const LetterSortRound({
    required this.letter,
    required this.isVowel,
    required this.tip,
  });

  final String letter;
  final bool isVowel;
  final String tip;
}

class BeginnerWordMatch {
  const BeginnerWordMatch({
    required this.word,
    required this.pronunciation,
    required this.meaning,
    required this.options,
    required this.correctIndex,
    required this.example,
  });

  final String word;
  final String pronunciation;
  final String meaning;
  final List<String> options;
  final int correctIndex;
  final String example;
}

const List<SentenceBuildPuzzle> sentenceBuildPuzzles = <SentenceBuildPuzzle>[
  SentenceBuildPuzzle(
    id: 'sb_1',
    goal: 'Greet someone warmly',
    correctWords: <String>['Hello,', 'how', 'are', 'you?'],
    shuffledWords: <String>['you?', 'Hello,', 'are', 'how'],
    hint: 'Start with the greeting word, then ask "how are you?"',
  ),
  SentenceBuildPuzzle(
    id: 'sb_2',
    goal: 'Share your daily habit',
    correctWords: <String>['I', 'practice', 'English', 'daily.'],
    shuffledWords: <String>['English', 'daily.', 'I', 'practice'],
    hint: 'Subject first ("I"), then action verb ("practice").',
  ),
  SentenceBuildPuzzle(
    id: 'sb_3',
    goal: 'Meet someone for the first time',
    correctWords: <String>['Nice', 'to', 'meet', 'you.'],
    shuffledWords: <String>['meet', 'Nice', 'you.', 'to'],
    hint: 'Put "Nice" first and end with "you."',
  ),
  SentenceBuildPuzzle(
    id: 'sb_4',
    goal: 'Ask for slower speech politely',
    correctWords: <String>['Please', 'speak', 'more', 'slowly.'],
    shuffledWords: <String>['slowly.', 'more', 'Please', 'speak'],
    hint: 'Begin politely with "Please" and end with the adverb.',
  ),
  SentenceBuildPuzzle(
    id: 'sb_5',
    goal: 'Ask where the library is',
    correctWords: <String>['Where', 'is', 'the', 'library?'],
    shuffledWords: <String>['library?', 'the', 'Where', 'is'],
    hint: 'WH-question word ("Where") always comes first.',
  ),
];

const List<LetterSortRound> letterSortRounds = <LetterSortRound>[
  LetterSortRound(
    letter: 'A',
    isVowel: true,
    tip: '"A" is one of the 5 English vowels (A, E, I, O, U).',
  ),
  LetterSortRound(
    letter: 'B',
    isVowel: false,
    tip: '"B" is a consonant made by sealing both lips together.',
  ),
  LetterSortRound(
    letter: 'E',
    isVowel: true,
    tip: '"E" is a bright front vowel (A, E, I, O, U).',
  ),
  LetterSortRound(
    letter: 'M',
    isVowel: false,
    tip: '"M" is a humming nasal consonant.',
  ),
  LetterSortRound(
    letter: 'I',
    isVowel: true,
    tip: '"I" is a vowel — remember A, E, I, O, U!',
  ),
  LetterSortRound(
    letter: 'T',
    isVowel: false,
    tip: '"T" is a crisp consonant tapped behind the upper teeth.',
  ),
  LetterSortRound(
    letter: 'O',
    isVowel: true,
    tip: '"O" is a rounded vowel sound.',
  ),
  LetterSortRound(
    letter: 'U',
    isVowel: true,
    tip: '"U" is the 5th English vowel (A, E, I, O, U).',
  ),
];

const List<BeginnerWordMatch> beginnerWordMatches = <BeginnerWordMatch>[
  BeginnerWordMatch(
    word: 'Grateful',
    pronunciation: 'GRAYT-ful',
    meaning: 'Feeling warm thanks and appreciation',
    options: <String>[
      'Feeling angry or upset',
      'Feeling warm thanks and appreciation',
      'Moving very slowly',
      'Forgotten by everyone',
    ],
    correctIndex: 1,
    example: 'I am grateful for your help today.',
  ),
  BeginnerWordMatch(
    word: 'Clarify',
    pronunciation: 'KLAR-ih-fy',
    meaning: 'Make something clearer to understand',
    options: <String>[
      'Close a book quickly',
      'Speak as softly as possible',
      'Make something clearer to understand',
      'Run around the park',
    ],
    correctIndex: 2,
    example: 'Please clarify that grammar rule.',
  ),
  BeginnerWordMatch(
    word: 'Calm',
    pronunciation: 'KAHM',
    meaning: 'Peaceful, relaxed, and not nervous',
    options: <String>[
      'Peaceful, relaxed, and not nervous',
      'Very noisy and crowded',
      'Expensive to buy',
      'Difficult to spell',
    ],
    correctIndex: 0,
    example: 'Take a calm breath before speaking.',
  ),
  BeginnerWordMatch(
    word: 'Habit',
    pronunciation: 'HAB-it',
    meaning: 'Something you do regularly every day',
    options: <String>[
      'A one-time accident',
      'Something you do regularly every day',
      'A loud musical instrument',
      'A type of hotel room',
    ],
    correctIndex: 1,
    example: 'Listening daily is a great habit.',
  ),
  BeginnerWordMatch(
    word: 'Polite',
    pronunciation: 'puh-LYTE',
    meaning: 'Kind, respectful, and good-mannered',
    options: <String>[
      'Rude and impatient',
      'Dark and cold',
      'Kind, respectful, and good-mannered',
      'Too fast to hear',
    ],
    correctIndex: 2,
    example: 'Saying "please" and "thank you" is polite.',
  ),
];
