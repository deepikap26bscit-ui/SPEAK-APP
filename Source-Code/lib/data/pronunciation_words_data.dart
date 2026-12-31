import 'package:material_ui/material_ui.dart';

import '../models/practice_resource.dart';
import '../theme/app_theme.dart';

enum PronunciationGroup {
  silentLetters,
  trickyStress,
  soundTraps,
  dailyFavorites;

  String get label => switch (this) {
        PronunciationGroup.silentLetters => 'Silent Letters',
        PronunciationGroup.trickyStress => 'Tricky Stress',
        PronunciationGroup.soundTraps => 'Sound Traps',
        PronunciationGroup.dailyFavorites => 'Daily Favorites',
      };

  IconData get icon => switch (this) {
        PronunciationGroup.silentLetters => Icons.volume_off_rounded,
        PronunciationGroup.trickyStress => Icons.equalizer_rounded,
        PronunciationGroup.soundTraps => Icons.hearing_rounded,
        PronunciationGroup.dailyFavorites => Icons.star_rounded,
      };

  Color get accentColor => switch (this) {
        PronunciationGroup.silentLetters => AppColors.coral,
        PronunciationGroup.trickyStress => AppColors.amber,
        PronunciationGroup.soundTraps => AppColors.violet,
        PronunciationGroup.dailyFavorites => AppColors.teal,
      };
}

class PronunciationWord {
  const PronunciationWord({
    required this.id,
    required this.word,
    required this.partOfSpeech,
    required this.ipa,
    required this.phoneticGuide,
    required this.commonMistake,
    required this.meaning,
    required this.example,
    required this.tip,
    required this.group,
    required this.level,
  });

  final String id;
  final String word;
  final String partOfSpeech;
  final String ipa;
  final String phoneticGuide;
  final String commonMistake;
  final String meaning;
  final String example;
  final String tip;
  final PronunciationGroup group;
  final DifficultyLevel level;

  Color get accentColor => group.accentColor;

  String get spokenWord => word;

  String get spokenExample => '$word. $example';

  String get spokenMeaning => '$word. $meaning';
}

const List<PronunciationWord> pronunciationWordEntries = <PronunciationWord>[
  // ── SILENT LETTERS ────────────────────────────────────────────────────────
  PronunciationWord(
    id: 'pron_wednesday',
    word: 'Wednesday',
    partOfSpeech: 'noun',
    ipa: '/ˈwɛnz.deɪ/',
    phoneticGuide: 'WENZ-day',
    commonMistake: 'Saying "WED-nes-day" with a hard D.',
    meaning: 'The day of the week between Tuesday and Thursday.',
    example: 'Our speaking club meets every Wednesday at six o’clock.',
    tip: 'Drop the first "d" completely and blend cleanly into "WENZ-day".',
    group: PronunciationGroup.silentLetters,
    level: DifficultyLevel.beginner,
  ),
  PronunciationWord(
    id: 'pron_receipt',
    word: 'Receipt',
    partOfSpeech: 'noun',
    ipa: '/rɪˈsiːt/',
    phoneticGuide: 'ri-SEET',
    commonMistake: 'Pronouncing the silent "p" ("ri-seept").',
    meaning: 'A written record confirming that money or goods were received.',
    example: 'Please keep your receipt in case you need an exchange.',
    tip: 'The letter "p" is completely silent — rhyme it with "sweet".',
    group: PronunciationGroup.silentLetters,
    level: DifficultyLevel.beginner,
  ),
  PronunciationWord(
    id: 'pron_debt',
    word: 'Debt',
    partOfSpeech: 'noun',
    ipa: '/dɛt/',
    phoneticGuide: 'DET',
    commonMistake: 'Saying the silent "b" ("debbt").',
    meaning: 'Something, usually money, that is owed to another person or bank.',
    example: 'She worked hard to pay off her student debt early.',
    tip: 'Keep it crisp and one syllable: "DET" with no lip closure for "b".',
    group: PronunciationGroup.silentLetters,
    level: DifficultyLevel.beginner,
  ),
  PronunciationWord(
    id: 'pron_salmon',
    word: 'Salmon',
    partOfSpeech: 'noun',
    ipa: '/ˈsæm.ən/',
    phoneticGuide: 'SAM-un',
    commonMistake: 'Pronouncing the letter "l" ("SAL-mon").',
    meaning: 'A large edible fish prized for its rich pink-orange flesh.',
    example: 'We ordered grilled salmon with lemon and roasted herbs.',
    tip: 'Skip the "l" completely and finish with a soft schwa /ə/.',
    group: PronunciationGroup.silentLetters,
    level: DifficultyLevel.intermediate,
  ),
  PronunciationWord(
    id: 'pron_subtle',
    word: 'Subtle',
    partOfSpeech: 'adjective',
    ipa: '/ˈsʌt.əl/',
    phoneticGuide: 'SUT-ul',
    commonMistake: 'Sounding out the silent "b" ("SUB-tul").',
    meaning: 'Delicate, understated, or so fine it is easy to miss.',
    example: 'There is a subtle difference between short /ɪ/ and long /iː/.',
    tip: 'Ignore the "b" and glide smoothly from "SUT" into a soft "ul".',
    group: PronunciationGroup.silentLetters,
    level: DifficultyLevel.intermediate,
  ),

  // ── TRICKY STRESS ─────────────────────────────────────────────────────────
  PronunciationWord(
    id: 'pron_pronunciation',
    word: 'Pronunciation',
    partOfSpeech: 'noun',
    ipa: '/prəˌnʌn.siˈeɪ.ʃən/',
    phoneticGuide: 'pruh-NUN-see-AY-shun',
    commonMistake: 'Saying "pro-NOUN-ci-a-tion".',
    meaning: 'The way in which a word or language is spoken aloud.',
    example: 'Daily audio practice builds clear English pronunciation.',
    tip: 'Unlike the verb "pronounce", the noun uses "NUN" (not "NOUN").',
    group: PronunciationGroup.trickyStress,
    level: DifficultyLevel.beginner,
  ),
  PronunciationWord(
    id: 'pron_comfortable',
    word: 'Comfortable',
    partOfSpeech: 'adjective',
    ipa: '/ˈkʌmf.tər.bəl/',
    phoneticGuide: 'KUMF-ter-bul',
    commonMistake: 'Stressing "FOR" as four heavy syllables ("com-FOR-ta-ble").',
    meaning: 'Providing physical ease, warmth, or relaxed freedom from tension.',
    example: 'Choose a comfortable pace before speaking faster.',
    tip: 'Compress into three relaxed beats: "KUMF-ter-bul".',
    group: PronunciationGroup.trickyStress,
    level: DifficultyLevel.beginner,
  ),
  PronunciationWord(
    id: 'pron_vegetable',
    word: 'Vegetable',
    partOfSpeech: 'noun',
    ipa: '/ˈvɛdʒ.tə.bəl/',
    phoneticGuide: 'VEJ-tuh-bul',
    commonMistake: 'Saying four distinct syllables ("ve-ge-TA-ble").',
    meaning: 'A plant or part of a plant eaten as nutritious food.',
    example: 'Fresh green vegetable soup makes a wholesome lunch.',
    tip: 'Stress "VEJ" firmly and skip the middle written "e".',
    group: PronunciationGroup.trickyStress,
    level: DifficultyLevel.beginner,
  ),
  PronunciationWord(
    id: 'pron_february',
    word: 'February',
    partOfSpeech: 'noun',
    ipa: '/ˈfɛb.ru.er.i/',
    phoneticGuide: 'FEB-roo-air-ee',
    commonMistake: 'Dropping the middle syllables completely.',
    meaning: 'The second month of the year, between January and March.',
    example: 'Our college speech festival takes place every February.',
    tip: 'Keep the opening crisp on "FEB" and flow lightly through "-roo-air-ee".',
    group: PronunciationGroup.trickyStress,
    level: DifficultyLevel.intermediate,
  ),
  PronunciationWord(
    id: 'pron_development',
    word: 'Development',
    partOfSpeech: 'noun',
    ipa: '/dɪˈvɛl.əp.mənt/',
    phoneticGuide: 'di-VEL-up-munt',
    commonMistake: 'Stressing "DE-" or "LOP" instead of "VEL".',
    meaning: 'The steady process of growing, improving, or becoming advanced.',
    example: 'Skill development happens fastest with calm daily habits.',
    tip: 'Lift clearly on "VEL" and keep both surrounding syllables soft.',
    group: PronunciationGroup.trickyStress,
    level: DifficultyLevel.intermediate,
  ),

  // ── SOUND TRAPS ───────────────────────────────────────────────────────────
  PronunciationWord(
    id: 'pron_schedule',
    word: 'Schedule',
    partOfSpeech: 'noun',
    ipa: '/ˈskɛdʒ.uːl/',
    phoneticGuide: 'SKED-jool',
    commonMistake: 'Mixing up the opening consonant or final vowel.',
    meaning: 'A planned list of times, lessons, or activities to follow.',
    example: 'I added ten minutes of speaking to my morning schedule.',
    tip: 'US uses "SKED-jool"; UK uses "SHED-yool" — pick one consistently.',
    group: PronunciationGroup.soundTraps,
    level: DifficultyLevel.beginner,
  ),
  PronunciationWord(
    id: 'pron_suite',
    word: 'Suite',
    partOfSpeech: 'noun',
    ipa: '/swiːt/',
    phoneticGuide: 'SWEET',
    commonMistake: 'Saying "soot" (like a jacket "suit").',
    meaning: 'A connected set of hotel rooms or software tools.',
    example: 'The conference team booked a quiet suite near the hall.',
    tip: 'Pronounced identically to the word "sweet".',
    group: PronunciationGroup.soundTraps,
    level: DifficultyLevel.intermediate,
  ),
  PronunciationWord(
    id: 'pron_queue',
    word: 'Queue',
    partOfSpeech: 'noun',
    ipa: '/kjuː/',
    phoneticGuide: 'KYOO',
    commonMistake: 'Trying to sound out "ue-ue" separately.',
    meaning: 'A line of people or tasks waiting their turn in order.',
    example: 'We joined the short queue outside the campus library.',
    tip: 'All four final vowels are silent — just say the letter "Q"!',
    group: PronunciationGroup.soundTraps,
    level: DifficultyLevel.intermediate,
  ),
  PronunciationWord(
    id: 'pron_genre',
    word: 'Genre',
    partOfSpeech: 'noun',
    ipa: '/ˈʒɒn.rə/',
    phoneticGuide: 'ZHON-ruh',
    commonMistake: 'Starting with a hard "j" or "g" ("gen-ree").',
    meaning: 'A particular style or category of art, music, or literature.',
    example: 'What genre of podcast helps you practice natural rhythm?',
    tip: 'Use the soft French-style /ʒ/ sound (like the "s" in "measure").',
    group: PronunciationGroup.soundTraps,
    level: DifficultyLevel.advanced,
  ),
  PronunciationWord(
    id: 'pron_colonel',
    word: 'Colonel',
    partOfSpeech: 'noun',
    ipa: '/ˈkɜːr.nəl/',
    phoneticGuide: 'KER-nul',
    commonMistake: 'Pronouncing "co-lo-nel" as written.',
    meaning: 'A senior military officer rank.',
    example: 'The colonel spoke clearly during the graduation ceremony.',
    tip: 'Sounds exactly like "kernel" — no visible "r", yet it is spoken.',
    group: PronunciationGroup.soundTraps,
    level: DifficultyLevel.advanced,
  ),

  // ── DAILY FAVORITES ───────────────────────────────────────────────────────
  PronunciationWord(
    id: 'pron_often',
    word: 'Often',
    partOfSpeech: 'adverb',
    ipa: '/ˈɒf.ən/',
    phoneticGuide: 'OF-un',
    commonMistake: 'Over-pronouncing the "t" sharply in casual speech.',
    meaning: 'Frequently; many times over a period.',
    example: 'How often do you read short paragraphs aloud?',
    tip: 'Most speakers soften or drop the "t" for smooth flow: "OF-un".',
    group: PronunciationGroup.dailyFavorites,
    level: DifficultyLevel.beginner,
  ),
  PronunciationWord(
    id: 'pron_recipe',
    word: 'Recipe',
    partOfSpeech: 'noun',
    ipa: '/ˈrɛs.ə.pi/',
    phoneticGuide: 'RES-uh-pee',
    commonMistake: 'Dropping the final "-ee" sound ("re-sipe").',
    meaning: 'A set of instructions for preparing a dish or achieving a result.',
    example: 'Good listening and daily repetition are the recipe for fluency.',
    tip: 'Always pronounce the final "e" clearly as a bright "pee".',
    group: PronunciationGroup.dailyFavorites,
    level: DifficultyLevel.beginner,
  ),
  PronunciationWord(
    id: 'pron_chaos',
    word: 'Chaos',
    partOfSpeech: 'noun',
    ipa: '/ˈkeɪ.ɒs/',
    phoneticGuide: 'KAY-os',
    commonMistake: 'Using a "ch" sound like "chair" ("chay-os").',
    meaning: 'A state of complete disorder or confusion.',
    example: 'Clear notes turned exam-week chaos into a calm routine.',
    tip: 'The opening "ch" sounds like a crisp /k/ before the /eɪ/ glide.',
    group: PronunciationGroup.dailyFavorites,
    level: DifficultyLevel.intermediate,
  ),
  PronunciationWord(
    id: 'pron_almond',
    word: 'Almond',
    partOfSpeech: 'noun',
    ipa: '/ˈɑː.mənd/',
    phoneticGuide: 'AH-mund',
    commonMistake: 'Stressing a heavy "L" sound ("ALL-mond").',
    meaning: 'A nutritious oval tree nut with a mild sweet flavor.',
    example: 'She packed roasted almond slices for a quick study snack.',
    tip: 'Keep the "l" very silent or barely hinted, ending softly on "mund".',
    group: PronunciationGroup.dailyFavorites,
    level: DifficultyLevel.intermediate,
  ),
  PronunciationWord(
    id: 'pron_epitome',
    word: 'Epitome',
    partOfSpeech: 'noun',
    ipa: '/ɪˈpɪt.ə.mi/',
    phoneticGuide: 'ih-PIT-uh-mee',
    commonMistake: 'Saying "EP-ih-tome" like a rhyming book.',
    meaning: 'A perfect or classic example of a particular quality.',
    example: 'Her calm delivery is the epitome of confident speaking.',
    tip: 'Four syllables ending in "mee", with primary stress right on "PIT".',
    group: PronunciationGroup.dailyFavorites,
    level: DifficultyLevel.advanced,
  ),
];
