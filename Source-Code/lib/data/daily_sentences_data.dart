import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum DailySentenceCategory {
  greetingsPolite,
  homeRoutine,
  workStudy,
  shoppingTravel,
  helpfulPhrases;

  String get label => switch (this) {
        DailySentenceCategory.greetingsPolite => 'Greetings & Polite',
        DailySentenceCategory.homeRoutine => 'Home & Routine',
        DailySentenceCategory.workStudy => 'Work & Study',
        DailySentenceCategory.shoppingTravel => 'Shopping & Travel',
        DailySentenceCategory.helpfulPhrases => 'Helpful Phrases',
      };

  IconData get icon => switch (this) {
        DailySentenceCategory.greetingsPolite => Icons.waving_hand_rounded,
        DailySentenceCategory.homeRoutine => Icons.home_rounded,
        DailySentenceCategory.workStudy => Icons.school_rounded,
        DailySentenceCategory.shoppingTravel => Icons.shopping_bag_rounded,
        DailySentenceCategory.helpfulPhrases => Icons.support_agent_rounded,
      };

  Color get accentColor => switch (this) {
        DailySentenceCategory.greetingsPolite => AppColors.teal,
        DailySentenceCategory.homeRoutine => AppColors.amber,
        DailySentenceCategory.workStudy => AppColors.indigo,
        DailySentenceCategory.shoppingTravel => AppColors.coral,
        DailySentenceCategory.helpfulPhrases => AppColors.violet,
      };
}

class DailySentenceEntry {
  const DailySentenceEntry({
    required this.id,
    required this.sentence,
    required this.meaning,
    required this.pronunciationGuide,
    required this.ipa,
    required this.pronunciationExample,
    required this.replyExample,
    required this.category,
  });

  final String id;
  final String sentence;
  final String meaning;
  final String pronunciationGuide;
  final String ipa;
  final String pronunciationExample;
  final String replyExample;
  final DailySentenceCategory category;

  Color get accentColor => category.accentColor;

  String get spokenFull => sentence;

  String get spokenReply => replyExample;
}

const List<DailySentenceEntry> dailySentenceEntries = <DailySentenceEntry>[
  // ── GREETINGS & POLITE ────────────────────────────────────────────────────
  DailySentenceEntry(
    id: 'ds_01',
    sentence: 'How is your day going?',
    meaning: 'A warm, friendly way to ask someone how their day feels so far.',
    pronunciationGuide: 'HOW iz yur DAY GO-ing?',
    ipa: '/haʊ ɪz jʊər deɪ ˈɡoʊ.ɪŋ/',
    pronunciationExample: 'Stress "HOW", "DAY", and "GO" while keeping "is your" soft.',
    replyExample: 'Pretty good, thank you! How about yours?',
    category: DailySentenceCategory.greetingsPolite,
  ),
  DailySentenceEntry(
    id: 'ds_02',
    sentence: 'Nice to meet you.',
    meaning: 'Polite greeting used the first time you are introduced to someone.',
    pronunciationGuide: 'NYSE tə MEET yoo',
    ipa: '/naɪs tə miːt juː/',
    pronunciationExample: 'Weaken "to" into a tiny schwa /tə/ so the flow feels natural.',
    replyExample: 'Nice to meet you too!',
    category: DailySentenceCategory.greetingsPolite,
  ),
  DailySentenceEntry(
    id: 'ds_03',
    sentence: 'Thank you so much for waiting.',
    meaning: 'Used to apologize warmly and thank someone who waited for you.',
    pronunciationGuide: 'THANK yoo SO MUCH fer WAY-ting',
    ipa: '/θæŋk juː soʊ mʌtʃ fər ˈweɪ.tɪŋ/',
    pronunciationExample: 'Keep "TH" light and airy on "Thank", and soften "for" to /fər/.',
    replyExample: 'No problem at all — I just got here.',
    category: DailySentenceCategory.greetingsPolite,
  ),
  DailySentenceEntry(
    id: 'ds_04',
    sentence: 'Have a wonderful evening!',
    meaning: 'Kind farewell wishing someone a pleasant rest of the day.',
    pronunciationGuide: 'HAV uh WUN-der-ful EEV-ning!',
    ipa: '/hæv ə ˈwʌn.dər.fəl ˈiːv.nɪŋ/',
    pronunciationExample: 'Say "evening" in two smooth beats: "EEV-ning", not three.',
    replyExample: 'Thanks, you too! See you tomorrow.',
    category: DailySentenceCategory.greetingsPolite,
  ),

  // ── HOME & ROUTINE ────────────────────────────────────────────────────────
  DailySentenceEntry(
    id: 'ds_05',
    sentence: 'I am getting ready to leave.',
    meaning: 'Tells someone you are finishing up before heading out.',
    pronunciationGuide: 'eye um GET-ing RED-ee tə LEEV',
    ipa: '/aɪ æm ˈɡɛt.ɪŋ ˈrɛd.i tə liːv/',
    pronunciationExample: 'Blend "I am" smoothly and lengthen the bright /iː/ in "leave".',
    replyExample: 'Okay, I will wait by the door.',
    category: DailySentenceCategory.homeRoutine,
  ),
  DailySentenceEntry(
    id: 'ds_06',
    sentence: 'What would you like for breakfast?',
    meaning: 'Everyday question asking someone their morning meal choice.',
    pronunciationGuide: 'WUT wud yoo LYKE fer BREK-fust?',
    ipa: '/wʌt wʊd juː laɪk fər ˈbrɛk.fəst/',
    pronunciationExample: 'Pronounce "breakfast" as "BREK-fust" (short vowel, soft "-fust").',
    replyExample: 'Just toast and a cup of tea, please.',
    category: DailySentenceCategory.homeRoutine,
  ),
  DailySentenceEntry(
    id: 'ds_07',
    sentence: 'Please turn off the lights.',
    meaning: 'Polite request to switch off room lights when leaving.',
    pronunciationGuide: 'PLEEZ turn-OFF thə LYTES',
    ipa: '/pliːz tɜːrn‿ɒf ðə laɪts/',
    pronunciationExample: 'Link "turn off" smoothly as "tur-NOFF" without pausing.',
    replyExample: 'Sure, I will switch them off right away.',
    category: DailySentenceCategory.homeRoutine,
  ),
  DailySentenceEntry(
    id: 'ds_08',
    sentence: 'I will be back in ten minutes.',
    meaning: 'Lets family or friends know you are stepping out briefly.',
    pronunciationGuide: 'eye-ll bee BAK in TEN MIN-its',
    ipa: '/aɪl biː bæk ɪn tɛn ˈmɪn.ɪts/',
    pronunciationExample: 'Contract "I will" to "I’ll" and keep "minutes" crisp: "MIN-its".',
    replyExample: 'Sounds good, take your time.',
    category: DailySentenceCategory.homeRoutine,
  ),

  // ── WORK & STUDY ──────────────────────────────────────────────────────────
  DailySentenceEntry(
    id: 'ds_09',
    sentence: 'Could you share the notes with me?',
    meaning: 'Polite way to ask a classmate or colleague for study materials.',
    pronunciationGuide: 'KUD yoo SHARE thə NOHTS with mee?',
    ipa: '/kʊd juː ʃɛər ðə noʊts wɪð miː/',
    pronunciationExample: 'Remember the "l" in "Could" is completely silent: "KUD".',
    replyExample: 'Of course! I will send them this evening.',
    category: DailySentenceCategory.workStudy,
  ),
  DailySentenceEntry(
    id: 'ds_10',
    sentence: 'Let us review this together.',
    meaning: 'Invites a partner or team member to double-check work together.',
    pronunciationGuide: 'LET-us ri-VYOO this tə-GETH-er',
    ipa: '/lɛt ʌs rɪˈvjuː ðɪs təˈɡɛð.ər/',
    pronunciationExample: 'Stress "VYOO" in "review" and use voiced TH in "together".',
    replyExample: 'Great idea — let us start from the top.',
    category: DailySentenceCategory.workStudy,
  ),
  DailySentenceEntry(
    id: 'ds_11',
    sentence: 'I need a few minutes to finish.',
    meaning: 'Politely asks for a little extra time to complete a task.',
    pronunciationGuide: 'eye NEED uh FYOO MIN-its tə FIN-ish',
    ipa: '/aɪ niːd ə fjuː ˈmɪn.ɪts tə ˈfɪn.ɪʃ/',
    pronunciationExample: 'Keep "a" tiny (/ə/) and hit the bright stress on "NEED" and "FIN".',
    replyExample: 'No rush at all — let me know when you are ready.',
    category: DailySentenceCategory.workStudy,
  ),
  DailySentenceEntry(
    id: 'ds_12',
    sentence: 'That makes a lot of sense.',
    meaning: 'Shows that you clearly understand and agree with an explanation.',
    pronunciationGuide: 'THAT mayks uh LOT-uv SENS',
    ipa: '/ðæt meɪks ə lɒt‿əv sɛns/',
    pronunciationExample: 'Link "lot of" smoothly together as "LOT-uv".',
    replyExample: 'I am glad the example helped!',
    category: DailySentenceCategory.workStudy,
  ),

  // ── SHOPPING & TRAVEL ─────────────────────────────────────────────────────
  DailySentenceEntry(
    id: 'ds_13',
    sentence: 'How much does this cost?',
    meaning: 'Simple, clear question to ask the price of an item.',
    pronunciationGuide: 'HOW MUCH duz this KOST?',
    ipa: '/haʊ mʌtʃ dʌz ðɪs kɒst/',
    pronunciationExample: 'Lower your pitch slightly at the end for a natural WH-question.',
    replyExample: 'It is two hundred rupees.',
    category: DailySentenceCategory.shoppingTravel,
  ),
  DailySentenceEntry(
    id: 'ds_14',
    sentence: 'May I have the receipt, please?',
    meaning: 'Polite request for proof of payment after shopping or dining.',
    pronunciationGuide: 'MAY eye HAV thə ri-SEET, PLEEZ?',
    ipa: '/meɪ aɪ hæv ðə rɪˈsiːt pliːz/',
    pronunciationExample: 'Keep the "p" in "receipt" completely silent: "ri-SEET".',
    replyExample: 'Here is your receipt. Thank you!',
    category: DailySentenceCategory.shoppingTravel,
  ),
  DailySentenceEntry(
    id: 'ds_15',
    sentence: 'Where is the nearest bus stop?',
    meaning: 'Helpful question when asking for local transit directions.',
    pronunciationGuide: 'WAIR iz thə NEER-ist BUS stop?',
    ipa: '/wɛər ɪz ðə ˈnɪər.ɪst bʌs stɒp/',
    pronunciationExample: 'Stress "WAIR", "NEER", and "BUS" for crystal-clear directions.',
    replyExample: 'Walk straight ahead and turn left.',
    category: DailySentenceCategory.shoppingTravel,
  ),
  DailySentenceEntry(
    id: 'ds_16',
    sentence: 'Is this seat taken?',
    meaning: 'Polite way to check if an empty chair or bus seat is available.',
    pronunciationGuide: 'IZ this SEET TAY-kun?',
    ipa: '/ɪz ðɪs siːt ˈteɪ.kən/',
    pronunciationExample: 'Hold tense bright /iː/ in "seat" (not "sit") with rising tone ↗.',
    replyExample: 'No, please go ahead and sit down.',
    category: DailySentenceCategory.shoppingTravel,
  ),

  // ── HELPFUL PHRASES ───────────────────────────────────────────────────────
  DailySentenceEntry(
    id: 'ds_17',
    sentence: 'Could you say that again, please?',
    meaning: 'Polite phrase to use whenever you miss what someone just said.',
    pronunciationGuide: 'KUD yoo SAY that uh-GEN, PLEEZ?',
    ipa: '/kʊd juː seɪ ðæt əˈɡɛn pliːz/',
    pronunciationExample: 'Pronounce "again" softly as "uh-GEN" with rising politeness.',
    replyExample: 'Sure, let me repeat it clearly.',
    category: DailySentenceCategory.helpfulPhrases,
  ),
  DailySentenceEntry(
    id: 'ds_18',
    sentence: 'How do you pronounce this word?',
    meaning: 'Useful question to ask for the right pronunciation of a new word.',
    pronunciationGuide: 'HOW doo yoo prə-NOWNSS this WURD?',
    ipa: '/haʊ duː juː prəˈnaʊns ðɪs wɜːrd/',
    pronunciationExample: 'Verb "pronounce" uses "NOWNSS" (noun "pronunciation" uses "NUN").',
    replyExample: 'Say it smoothly like "sked-jool".',
    category: DailySentenceCategory.helpfulPhrases,
  ),
  DailySentenceEntry(
    id: 'ds_19',
    sentence: 'I am still learning English.',
    meaning: 'Friendly, confident way to ask others for patience while speaking.',
    pronunciationGuide: 'eye um STIL LER-ning ING-glish',
    ipa: '/aɪ æm stɪl ˈlɜːr.nɪŋ ˈɪŋ.ɡlɪʃ/',
    pronunciationExample: 'Stress "STIL", "LER", and "ING" with steady even breath.',
    replyExample: 'You are doing wonderfully — keep going!',
    category: DailySentenceCategory.helpfulPhrases,
  ),
  DailySentenceEntry(
    id: 'ds_20',
    sentence: 'Thank you for your patience.',
    meaning: 'Polite appreciation when someone helps you take your time.',
    pronunciationGuide: 'THANK yoo fer yur PAY-shuns',
    ipa: '/θæŋk juː fər jʊər ˈpeɪ.ʃəns/',
    pronunciationExample: 'Ending "-tience" sounds like soft "shuns": "PAY-shuns".',
    replyExample: 'You are very welcome anytime.',
    category: DailySentenceCategory.helpfulPhrases,
  ),
];
