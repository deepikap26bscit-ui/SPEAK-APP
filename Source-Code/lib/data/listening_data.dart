import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum ListeningGroup {
  soundContrasts,
  everydayClarity,
  stressAndRhythm;

  String get label => switch (this) {
        ListeningGroup.soundContrasts => 'Sound Contrasts',
        ListeningGroup.everydayClarity => 'Everyday Clarity',
        ListeningGroup.stressAndRhythm => 'Stress & Rhythm',
      };

  IconData get icon => switch (this) {
        ListeningGroup.soundContrasts => Icons.compare_arrows_rounded,
        ListeningGroup.everydayClarity => Icons.hearing_rounded,
        ListeningGroup.stressAndRhythm => Icons.equalizer_rounded,
      };

  Color get accentColor => switch (this) {
        ListeningGroup.soundContrasts => AppColors.teal,
        ListeningGroup.everydayClarity => AppColors.indigo,
        ListeningGroup.stressAndRhythm => AppColors.coral,
      };
}

class ListeningTrack {
  const ListeningTrack({
    required this.id,
    required this.word,
    required this.ipa,
    required this.phoneticGuide,
    required this.meaning,
    required this.example,
    required this.listeningFocus,
    required this.group,
    required this.durationMs,
  });

  final String id;
  final String word;
  final String ipa;
  final String phoneticGuide;
  final String meaning;
  final String example;
  final String listeningFocus;
  final ListeningGroup group;
  final int durationMs;

  Color get accentColor => group.accentColor;

  String get spokenPrompt => '$word. $word. $example';
}

const List<ListeningTrack> listeningTracks = <ListeningTrack>[
  // ── SOUND CONTRASTS ───────────────────────────────────────────────────────
  ListeningTrack(
    id: 'listen_ship_sheep',
    word: 'Ship & Sheep',
    ipa: '/ʃɪp/ · /ʃiːp/',
    phoneticGuide: 'SHIP · SHEEP',
    meaning: 'A large boat vs. a woolly farm animal.',
    example: 'The ship sailed past the green meadow filled with sheep.',
    listeningFocus: 'Notice the relaxed short vowel vs. tense bright vowel.',
    group: ListeningGroup.soundContrasts,
    durationMs: 5200,
  ),
  ListeningTrack(
    id: 'listen_light_right',
    word: 'Light & Right',
    ipa: '/laɪt/ · /raɪt/',
    phoneticGuide: 'LYTE · RYTE',
    meaning: 'Brightness vs. direction or correctness.',
    example: 'Turn right at the bright traffic light on the corner.',
    listeningFocus: 'Listen for crisp /l/ tap vs. curled floating /r/.',
    group: ListeningGroup.soundContrasts,
    durationMs: 5000,
  ),
  ListeningTrack(
    id: 'listen_think_this',
    word: 'Think & This',
    ipa: '/θɪŋk/ · /ðɪs/',
    phoneticGuide: 'THINK · THIS',
    meaning: 'To use the mind vs. referring to something nearby.',
    example: 'I think this morning lesson sounds crystal clear.',
    listeningFocus: 'Hear quiet air on "think" and vocal buzz on "this".',
    group: ListeningGroup.soundContrasts,
    durationMs: 4900,
  ),
  ListeningTrack(
    id: 'listen_vest_west',
    word: 'Vest & West',
    ipa: '/vɛst/ · /wɛst/',
    phoneticGuide: 'VEST · WEST',
    meaning: 'A sleeveless garment vs. the sunset compass direction.',
    example: 'She packed a warm vest for her journey west.',
    listeningFocus: 'Hear lip-teeth buzz (/v/) vs. rounded glide (/w/).',
    group: ListeningGroup.soundContrasts,
    durationMs: 4800,
  ),
  ListeningTrack(
    id: 'listen_cheap_jeep',
    word: 'Cheap & Jeep',
    ipa: '/tʃiːp/ · /dʒiːp/',
    phoneticGuide: 'CHEEP · JEEP',
    meaning: 'Low in price vs. a sturdy off-road vehicle.',
    example: 'We found a cheap camp chair that fits inside the jeep.',
    listeningFocus: 'Compare sharp voiceless /tʃ/ with voiced /dʒ/.',
    group: ListeningGroup.soundContrasts,
    durationMs: 5000,
  ),

  // ── EVERYDAY CLARITY ──────────────────────────────────────────────────────
  ListeningTrack(
    id: 'listen_wednesday',
    word: 'Wednesday',
    ipa: '/ˈwɛnz.deɪ/',
    phoneticGuide: 'WENZ-day',
    meaning: 'The middle day of the workweek.',
    example: 'Our speaking club meets calmly every Wednesday evening.',
    listeningFocus: 'Listen how the first written "d" disappears completely.',
    group: ListeningGroup.everydayClarity,
    durationMs: 4900,
  ),
  ListeningTrack(
    id: 'listen_receipt',
    word: 'Receipt',
    ipa: '/rɪˈsiːt/',
    phoneticGuide: 'ri-SEET',
    meaning: 'Written proof that a payment was received.',
    example: 'Please save your digital receipt for future reference.',
    listeningFocus: 'Notice there is zero "p" sound at the end.',
    group: ListeningGroup.everydayClarity,
    durationMs: 4800,
  ),
  ListeningTrack(
    id: 'listen_comfortable',
    word: 'Comfortable',
    ipa: '/ˈkʌmf.tər.bəl/',
    phoneticGuide: 'KUMF-ter-bul',
    meaning: 'Relaxed and physically at ease.',
    example: 'Choose a comfortable tempo before speaking faster.',
    listeningFocus: 'Count three smooth beats instead of four heavy syllables.',
    group: ListeningGroup.everydayClarity,
    durationMs: 5000,
  ),
  ListeningTrack(
    id: 'listen_schedule',
    word: 'Schedule',
    ipa: '/ˈskɛdʒ.uːl/',
    phoneticGuide: 'SKED-jool',
    meaning: 'A planned list of daily activities or times.',
    example: 'Adding audio drills to your schedule builds real momentum.',
    listeningFocus: 'Hear the clean stressed opening before the rounded finish.',
    group: ListeningGroup.everydayClarity,
    durationMs: 5100,
  ),
  ListeningTrack(
    id: 'listen_genuine',
    word: 'Genuine',
    ipa: '/ˈdʒɛn.ju.ɪn/',
    phoneticGuide: 'JEN-yoo-in',
    meaning: 'Real, honest, and heartfelt.',
    example: 'A genuine smile brings warmth into every spoken phrase.',
    listeningFocus: 'Listen for the soft, short ending "-in".',
    group: ListeningGroup.everydayClarity,
    durationMs: 5000,
  ),

  // ── STRESS & RHYTHM ───────────────────────────────────────────────────────
  ListeningTrack(
    id: 'listen_pronunciation',
    word: 'Pronunciation',
    ipa: '/prəˌnʌn.siˈeɪ.ʃən/',
    phoneticGuide: 'pruh-NUN-see-AY-shun',
    meaning: 'The way words are articulated aloud.',
    example: 'Attentive listening sharpens clear English pronunciation.',
    listeningFocus: 'Hear the main peak rise right on "AY" before "-tion".',
    group: ListeningGroup.stressAndRhythm,
    durationMs: 5400,
  ),
  ListeningTrack(
    id: 'listen_opportunity',
    word: 'Opportunity',
    ipa: '/ˌɒp.ərˈtjuː.nə.ti/',
    phoneticGuide: 'op-er-TOO-nuh-tee',
    meaning: 'A favorable moment or chance to grow.',
    example: 'Every conversation is an opportunity to speak clearly.',
    listeningFocus: 'Notice how "-ity" pulls primary stress onto "TOO".',
    group: ListeningGroup.stressAndRhythm,
    durationMs: 5200,
  ),
  ListeningTrack(
    id: 'listen_photography',
    word: 'Photography',
    ipa: '/fəˈtɒɡ.rə.fi/',
    phoneticGuide: 'fuh-TOG-ruh-fee',
    meaning: 'The art or practice of capturing photographs.',
    example: 'Morning light is ideal for calm outdoor photography.',
    listeningFocus: 'Hear the opening weaken to /ə/ so "TOG" shines.',
    group: ListeningGroup.stressAndRhythm,
    durationMs: 5100,
  ),
  ListeningTrack(
    id: 'listen_present',
    word: 'PREsent vs preSENT',
    ipa: '/ˈprɛz.ənt/ · /prɪˈzɛnt/',
    phoneticGuide: 'PRE-zent · pri-ZENT',
    meaning: 'A gift (noun) vs. to show or deliver (verb).',
    example: 'We will present a thoughtful present to our teacher.',
    listeningFocus: 'Notice how shifting one stress changes the word meaning.',
    group: ListeningGroup.stressAndRhythm,
    durationMs: 5400,
  ),
  ListeningTrack(
    id: 'listen_communication',
    word: 'Communication',
    ipa: '/kəˌmjuː.nɪˈkeɪ.ʃən/',
    phoneticGuide: 'kuh-myoo-nih-KAY-shun',
    meaning: 'Sharing thoughts and ideas clearly with others.',
    example: 'Strong listening is the foundation of great communication.',
    listeningFocus: 'Hear the gentle wave leading up to the "KAY" peak.',
    group: ListeningGroup.stressAndRhythm,
    durationMs: 5400,
  ),
];
