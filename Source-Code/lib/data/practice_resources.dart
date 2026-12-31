import '../models/practice_resource.dart';
import '../models/session_log.dart';

const List<PracticeResource> curatedResources = <PracticeResource>[
  // ── VOWELS ────────────────────────────────────────────────────────────────
  PracticeResource(
    id: 'vowel_short_long_i',
    title: 'Short vs. Long I',
    subtitle: 'Distinguish tense /iː/ from relaxed /ɪ/',
    ipaSymbol: '/ɪ/ · /iː/',
    category: ResourceCategory.vowels,
    level: DifficultyLevel.beginner,
    durationMinutes: 4,
    summary:
        'A clean contrast between relaxed short vowels (ship, sit) and bright, slightly longer vowels (sheep, seat) dramatically boosts speaking clarity.',
    tags: <String>['clarity', 'vowels', 'foundation', 'pairs'],
    mouthGuide: MouthGuide(
      lips:
          'For /iː/, stretch lips into a gentle smile. For /ɪ/, keep lips soft and slightly dropped.',
      tongue:
          'Raise the front of the tongue high and tense for /iː/; relax it slightly lower for /ɪ/.',
      airflow: 'Keep airflow continuous and voiced for both sounds.',
      commonMistake: 'Saying "ship" and "sheep" with the exact same vowel height.',
      proTip:
          'Notice muscle tension more than length — /iː/ feels firm, /ɪ/ feels relaxed.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'ship / sheep',
        ipa: '/ʃɪp/ · /ʃiːp/',
        syllables: <String>['ship', 'sheep'],
        stressedIndex: 1,
        cue: 'Drop the jaw a millimeter on "ship"; smile gently on "sheep".',
      ),
      WordDrill(
        word: 'sit / seat',
        ipa: '/sɪt/ · /siːt/',
        syllables: <String>['sit', 'seat'],
        stressedIndex: 1,
        cue: 'Quick relaxed core for "sit"; sustained bright vowel for "seat".',
      ),
      WordDrill(
        word: 'live / leave',
        ipa: '/lɪv/ · /liːv/',
        syllables: <String>['live', 'leave'],
        stressedIndex: 1,
        cue: 'Keep the final /v/ voiced gently after both vowels.',
      ),
      WordDrill(
        word: 'slip / sleep',
        ipa: '/slɪp/ · /sliːp/',
        syllables: <String>['slip', 'sleep'],
        stressedIndex: 1,
        cue: 'Hold the /s/ smoothly and release straight into the vowel contrast.',
      ),
    ],
    sentences: <String>[
      'Please SIT in this SEAT before the SHIP leaves for the SHEEP farm.',
      'I LIVE near the station, so I LEAVE home ten minutes before nine.',
      'Try not to SLIP when you carry your SLEEP mask down the stairs.',
    ],
  ),
  PracticeResource(
    id: 'vowel_schwa',
    title: 'Mastering the Schwa',
    subtitle: 'Natural weak vowels for effortless rhythm',
    ipaSymbol: '/ə/',
    category: ResourceCategory.vowels,
    level: DifficultyLevel.beginner,
    durationMinutes: 5,
    summary:
        'The schwa /ə/ is the most common vowel in spoken English. Relaxing unstressed syllables makes your speech flow naturally instead of sounding robotic.',
    tags: <String>['rhythm', 'schwa', 'fluency', 'everyday'],
    mouthGuide: MouthGuide(
      lips: 'Completely neutral — neither rounded nor smiling.',
      tongue: 'Rest flat in the middle of the mouth.',
      airflow: 'Very brief and soft, almost like a quick sigh ("uh").',
      commonMistake:
          'Pronouncing every written "a", "o", or "e" with full textbook clarity.',
      proTip:
          'If a syllable is NOT stressed, test replacing its vowel with a tiny /ə/.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'about',
        ipa: '/əˈbaʊt/',
        syllables: <String>['a', 'BOUT'],
        stressedIndex: 1,
        cue: 'Start with a tiny relaxed "uh", then lean into "BOUT".',
      ),
      WordDrill(
        word: 'banana',
        ipa: '/bəˈnɑːnə/',
        syllables: <String>['ba', 'NA', 'na'],
        stressedIndex: 1,
        cue: 'Both outer syllables weaken to /ə/; only the middle rises.',
      ),
      WordDrill(
        word: 'camera',
        ipa: '/ˈkæmərə/',
        syllables: <String>['CAM', 'e', 'ra'],
        stressedIndex: 0,
        cue: 'Keep "e" and "ra" feather-light right after "CAM".',
      ),
      WordDrill(
        word: 'support',
        ipa: '/səˈpɔːrt/',
        syllables: <String>['sup', 'PORT'],
        stressedIndex: 1,
        cue: 'Avoid a heavy "su-"; glide swiftly into "PORT".',
      ),
    ],
    sentences: <String>[
      'I took a photo of a BANANA on the SOFA with my CAMERA.',
      'We talked ABOUT the best way to SUPPORT the new learner group.',
      'A calm rhythm comes from contrasting STRONG beats with soft /ə/ sounds.',
    ],
  ),
  PracticeResource(
    id: 'vowel_ae_ei',
    title: 'Open A vs. Long A',
    subtitle: 'Shape /æ/ cleanly against the /eɪ/ glide',
    ipaSymbol: '/æ/ · /eɪ/',
    category: ResourceCategory.vowels,
    level: DifficultyLevel.intermediate,
    durationMinutes: 5,
    summary:
        'Separate flat, wide /æ/ (cap, plan) from the smooth two-part glide /eɪ/ (cape, plane) so similar everyday words stay unmistakable.',
    tags: <String>['diphthong', 'vowels', 'articulation'],
    mouthGuide: MouthGuide(
      lips:
          'Open vertically and slightly wide for /æ/; move from mid-open toward relaxed spread for /eɪ/.',
      tongue: 'Low and forward for /æ/; glide smoothly upward for /eɪ/.',
      airflow: 'Steady voice while letting the jaw close slightly on /eɪ/.',
      commonMistake: 'Stopping the /eɪ/ glide too early so "paper" sounds flat.',
      proTip:
          'Feel your jaw rise halfway through "plane" — that tiny movement creates the glide.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'cap / cape',
        ipa: '/kæp/ · /keɪp/',
        syllables: <String>['cap', 'cape'],
        stressedIndex: 1,
        cue: 'Wide open drop for "cap"; gliding upward finish for "cape".',
      ),
      WordDrill(
        word: 'plan / plane',
        ipa: '/plæn/ · /pleɪn/',
        syllables: <String>['plan', 'plane'],
        stressedIndex: 1,
        cue: 'Keep /pl/ crisp before shifting into the wide vs. glide vowel.',
      ),
      WordDrill(
        word: 'mad / made',
        ipa: '/mæd/ · /meɪd/',
        syllables: <String>['mad', 'made'],
        stressedIndex: 1,
        cue: 'Relax the final /d/ gently so it never turns into /t/.',
      ),
      WordDrill(
        word: 'back / bake',
        ipa: '/bæk/ · /beɪk/',
        syllables: <String>['back', 'bake'],
        stressedIndex: 1,
        cue: 'Feel a clean two-step vowel slide before the /k/ release.',
      ),
    ],
    sentences: <String>[
      'Our PLAN is to board the early PLANE before noon.',
      'Please put the CAP back beside the blue CAPE on the chair.',
      'She MADE warm bread when we came BACK from the park.',
    ],
  ),

  // ── CONSONANTS ────────────────────────────────────────────────────────────
  PracticeResource(
    id: 'cons_th_sounds',
    title: 'Voiceless & Voiced TH',
    subtitle: 'Feather-light tongue placement for /θ/ & /ð/',
    ipaSymbol: '/θ/ · /ð/',
    category: ResourceCategory.consonants,
    level: DifficultyLevel.beginner,
    durationMinutes: 5,
    summary:
        'Master both TH sounds without turning them into /t/, /d/, /s/, or /z/. Learn the airflow-only /θ/ (think) and buzzing /ð/ (this).',
    tags: <String>['consonants', 'th', 'essential', 'clarity'],
    mouthGuide: MouthGuide(
      lips: 'Softly parted so the tongue tip is just barely visible.',
      tongue:
          'Place the tongue tip lightly between the upper and lower front teeth.',
      airflow:
          'Blow quiet air for /θ/ (no throat buzz). Turn on gentle vocal buzz for /ð/.',
      commonMistake:
          'Pressing the tongue firmly behind the teeth, creating a hard /t/ or /d/.',
      proTip:
          'Touch two fingers to your throat: feel stillness on "think" and vibration on "this".',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'think',
        ipa: '/θɪŋk/',
        syllables: <String>['think'],
        stressedIndex: 0,
        cue: 'Air-only hiss between the teeth — no vocal vibration.',
      ),
      WordDrill(
        word: 'this',
        ipa: '/ðɪs/',
        syllables: <String>['this'],
        stressedIndex: 0,
        cue: 'Turn voice on immediately while air slips over the tongue.',
      ),
      WordDrill(
        word: 'breath / breathe',
        ipa: '/brɛθ/ · /briːð/',
        syllables: <String>['breath', 'breathe'],
        stressedIndex: 1,
        cue: 'Noun ends quietly (/θ/); verb holds a longer vowel and buzz (/ð/).',
      ),
      WordDrill(
        word: 'weather',
        ipa: '/ˈwɛðər/',
        syllables: <String>['WEA', 'ther'],
        stressedIndex: 0,
        cue: 'Smooth voiced /ð/ linking straight into the final -er.',
      ),
    ],
    sentences: <String>[
      'I THINK THIS Thursday WEATHER is ideal for a morning walk.',
      'Take a slow BREATH in, then gently BREATHE out through your mouth.',
      'Thank those three authors for sharing their thoughtful notes.',
    ],
  ),
  PracticeResource(
    id: 'cons_r_vs_l',
    title: 'Clear R vs. L',
    subtitle: 'Clean separation between /r/ and /l/',
    ipaSymbol: '/r/ · /l/',
    category: ResourceCategory.consonants,
    level: DifficultyLevel.intermediate,
    durationMinutes: 6,
    summary:
        'Use tongue-tip contact vs. floating curl to keep pairs like light/right and glass/grass crisp at conversational speed.',
    tags: <String>['consonants', 'r-l', 'fluency'],
    mouthGuide: MouthGuide(
      lips: 'Slightly rounded forward for /r/; relaxed and neutral for /l/.',
      tongue:
          'For /l/, touch the tongue tip firmly behind the top teeth. For /r/, never let it touch the roof.',
      airflow:
          'Air flows around the sides of the tongue for /l/ and cleanly over the center for /r/.',
      commonMistake: 'Tapping the roof of the mouth lightly during an English /r/.',
      proTip:
          'Hold a mirror close: notice your lips gently funnel on "right", not on "light".',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'light / right',
        ipa: '/laɪt/ · /raɪt/',
        syllables: <String>['light', 'right'],
        stressedIndex: 1,
        cue: 'Tap ridge behind teeth for "light"; pull tongue back for "right".',
      ),
      WordDrill(
        word: 'glass / grass',
        ipa: '/ɡlæs/ · /ɡræs/',
        syllables: <String>['glass', 'grass'],
        stressedIndex: 1,
        cue: 'Pause briefly inside the cluster to verify exact tongue placement.',
      ),
      WordDrill(
        word: 'collect / correct',
        ipa: '/kəˈlɛkt/ · /kəˈrɛkt/',
        syllables: <String>['col', 'LECT'],
        stressedIndex: 1,
        cue: 'Keep first syllable weak /ə/ and emphasize the contrast clearly.',
      ),
      WordDrill(
        word: 'rally',
        ipa: '/ˈræli/',
        syllables: <String>['RAL', 'ly'],
        stressedIndex: 0,
        cue: 'Start curled back (/r/), then snap the tip up for (/l/).',
      ),
    ],
    sentences: <String>[
      'Turn RIGHT at the bright traffic LIGHT along the grassy lane.',
      'Please COLLECT the notes and check that every answer is CORRECT.',
      'The tall glass jar stood on the green grass near the gate.',
    ],
  ),
  PracticeResource(
    id: 'cons_v_w_b',
    title: 'Crisp V, W & B',
    subtitle: 'Coordinate lip shape and teeth contact',
    ipaSymbol: '/v/ · /w/ · /b/',
    category: ResourceCategory.consonants,
    level: DifficultyLevel.intermediate,
    durationMinutes: 5,
    summary:
        'Differentiate gentle lip-teeth friction (/v/), rounded glide (/w/), and quick two-lip pop (/b/) with calm control.',
    tags: <String>['consonants', 'lips', 'clarity'],
    mouthGuide: MouthGuide(
      lips:
          '/v/: upper teeth touch lower lip. /w/: tight round "ooh" circle. /b/: both lips seal then pop.',
      tongue: 'Keep the tongue relaxed low so your lips do the real work.',
      airflow:
          'Continuous voiced buzz for /v/, smooth vowel-like glide for /w/, quick burst for /b/.',
      commonMistake: 'Closing both lips on /v/ so "very" sounds like "berry".',
      proTip:
          'Hold the /v/ buzz for two full seconds before adding the vowel to build muscle memory.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'very / berry',
        ipa: '/ˈvɛri/ · /ˈbɛri/',
        syllables: <String>['VE', 'ry'],
        stressedIndex: 0,
        cue: 'Lower lip brushes top teeth for "very"; lips seal for "berry".',
      ),
      WordDrill(
        word: 'vest / west',
        ipa: '/vɛst/ · /wɛst/',
        syllables: <String>['vest', 'west'],
        stressedIndex: 1,
        cue: 'Buzzing friction vs. rounded lips gliding into /ɛ/.',
      ),
      WordDrill(
        word: 'vine / wine',
        ipa: '/vaɪn/ · /waɪn/',
        syllables: <String>['vine', 'wine'],
        stressedIndex: 1,
        cue: 'Feel a tiny tickle on the lower lip during "vine".',
      ),
      WordDrill(
        word: 'valuable',
        ipa: '/ˈvæljuəbl/',
        syllables: <String>['VAL', 'u', 'a', 'ble'],
        stressedIndex: 0,
        cue: 'Start with a confident /v/ buzz, finish with a gentle /b/.',
      ),
    ],
    sentences: <String>[
      'We wore a warm VEST while walking WEST across the valley.',
      'The purple BERRY tasted VERY sweet after the rain.',
      'Fresh grapes grow on every healthy VINE in the vineyard.',
    ],
  ),

  // ── WORD STRESS ───────────────────────────────────────────────────────────
  PracticeResource(
    id: 'stress_two_syllable',
    title: 'Noun vs. Verb Stress',
    subtitle: 'Shift meaning with one stressed beat',
    ipaSymbol: 'ˈ◌ ◌ · ◌ ˈ◌',
    category: ResourceCategory.wordStress,
    level: DifficultyLevel.beginner,
    durationMinutes: 4,
    summary:
        'Dozens of English words change from noun to verb solely by moving the primary stress from the first syllable to the second.',
    tags: <String>['stress', 'grammar', 'rhythm'],
    mouthGuide: MouthGuide(
      lips: 'Articulate the stressed vowel a touch wider and longer.',
      tongue: 'Reduce the unstressed vowel softly toward /ə/ or /ɪ/.',
      airflow: 'Give a slight pitch lift and extra breath energy to the peak.',
      commonMistake: 'Keeping both syllables at identical volume and length.',
      proTip:
          'Tap the desk lightly on the CAPITALIZED syllable while saying each sentence.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'PREsent / preSENT',
        ipa: '/ˈprɛzənt/ · /prɪˈzɛnt/',
        syllables: <String>['PRE', 'sent'],
        stressedIndex: 0,
        cue: 'Noun = gift (first beat). Verb = show or give (second beat).',
      ),
      WordDrill(
        word: 'REcord / reCORD',
        ipa: '/ˈrɛkərd/ · /rɪˈkɔːrd/',
        syllables: <String>['RE', 'cord'],
        stressedIndex: 0,
        cue: 'Noun = document or track. Verb = capture sound.',
      ),
      WordDrill(
        word: 'OBject / obJECT',
        ipa: '/ˈɒbdʒɛkt/ · /əbˈdʒɛkt/',
        syllables: <String>['ob', 'JECT'],
        stressedIndex: 1,
        cue: 'Verb starts with a quiet schwa and drops cleanly onto JECT.',
      ),
      WordDrill(
        word: 'CONtrast / conTRAST',
        ipa: '/ˈkɒntrɑːst/ · /kənˈtrɑːst/',
        syllables: <String>['CON', 'trast'],
        stressedIndex: 0,
        cue: 'Listen how the pitch drops immediately after the stressed vowel.',
      ),
    ],
    sentences: <String>[
      'Today we will preSENT a thoughtful PREsent to our mentor.',
      'Please reCORD your practice session to keep a daily REcord.',
      'Nobody would obJECT to moving that small OBject closer.',
    ],
  ),
  PracticeResource(
    id: 'stress_suffix_shifts',
    title: 'Suffix Stress Shifts',
    subtitle: 'Predict stress before -tion, -ity & -ic',
    ipaSymbol: '-tion · -ity',
    category: ResourceCategory.wordStress,
    level: DifficultyLevel.intermediate,
    durationMinutes: 6,
    summary:
        'Suffixes like -tion, -sion, -ic, and -ity act like magnets: primary stress reliably lands on the syllable right before them.',
    tags: <String>['stress', 'suffixes', 'rules', 'vocabulary'],
    mouthGuide: MouthGuide(
      lips: 'Let unstressed endings like -tion glide smoothly with soft lips.',
      tongue: 'Hit the vowel right before the suffix clearly and deliberately.',
      airflow: 'Exhale slightly stronger on the target beat, then trail off.',
      commonMistake:
          'Keeping the root word stress (e.g., stressing "NA" inside "nationality").',
      proTip:
          'Whenever you spot -tion or -ity, look one syllable left — that is your anchor.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'pronunciation',
        ipa: '/prəˌnʌnsiˈeɪʃən/',
        syllables: <String>['pro', 'nun', 'ci', 'A', 'tion'],
        stressedIndex: 3,
        cue: 'Primary stress lands on "A" directly before "-tion".',
      ),
      WordDrill(
        word: 'electricity',
        ipa: '/ɪˌlɛkˈtrɪsəti/',
        syllables: <String>['e', 'lec', 'TRI', 'ci', 'ty'],
        stressedIndex: 2,
        cue: 'Anchor clearly on "TRI" right before "-city".',
      ),
      WordDrill(
        word: 'photography',
        ipa: '/fəˈtɒɡrəfi/',
        syllables: <String>['pho', 'TOG', 'ra', 'phy'],
        stressedIndex: 1,
        cue: 'Shift off "PHO-" into the bright middle beat "TOG".',
      ),
      WordDrill(
        word: 'communication',
        ipa: '/kəˌmjuːnɪˈkeɪʃən/',
        syllables: <String>['com', 'mu', 'ni', 'CA', 'tion'],
        stressedIndex: 3,
        cue: 'Use a light secondary beat on "mu", full peak on "CA".',
      ),
    ],
    sentences: <String>[
      'Clear proNUNciAtion supports confident comMUniCAtion at work.',
      'Modern phoTOgraphy relies on precision, timing, and clean lighting.',
      'The team restored eLECtricity before the evening presentation.',
    ],
  ),
  PracticeResource(
    id: 'stress_academic_long',
    title: 'Long Academic Words',
    subtitle: 'Confident pacing across 4+ syllables',
    ipaSymbol: 'ˌ◌ ◌ ˈ◌ ◌',
    category: ResourceCategory.wordStress,
    level: DifficultyLevel.advanced,
    durationMinutes: 6,
    summary:
        'Break multi-syllable words into musical stepping stones with one strong peak, one subtle secondary beat, and relaxed weak vowels.',
    tags: <String>['advanced', 'academic', 'presentations'],
    mouthGuide: MouthGuide(
      lips: 'Stay agile and economical — avoid over-rounding tiny syllables.',
      tongue: 'Connect syllables smoothly without choppy pauses in the middle.',
      airflow: 'Deliver the entire word on one smooth stream of breath.',
      commonMistake:
          'Rushing the middle syllables until they disappear completely.',
      proTip:
          'Speak the stressed syllable backwards first ("TU-ni-ty"), then rebuild the whole word.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'opportunity',
        ipa: '/ˌɒpərˈtjuːnəti/',
        syllables: <String>['op', 'por', 'TU', 'ni', 'ty'],
        stressedIndex: 2,
        cue: 'Light start on "op", clear peak on "TU", smooth ending.',
      ),
      WordDrill(
        word: 'enthusiasm',
        ipa: '/ɪnˈθjuːziæzəm/',
        syllables: <String>['en', 'THU', 'si', 'as', 'm'],
        stressedIndex: 1,
        cue: 'Use a light /θ/ right as you step up onto "THU".',
      ),
      WordDrill(
        word: 'vocabulary',
        ipa: '/vəˈkæbjʊləri/',
        syllables: <String>['vo', 'CAB', 'u', 'lar', 'y'],
        stressedIndex: 1,
        cue: 'Crisp /v/ into open "CAB"; glide swiftly through "-ulary".',
      ),
      WordDrill(
        word: 'responsibility',
        ipa: '/rɪˌspɒnsəˈbɪləti/',
        syllables: <String>['re', 'spon', 'si', 'BIL', 'i', 'ty'],
        stressedIndex: 3,
        cue: 'Keep "spon" gentle so "BIL" shines clearly as the peak.',
      ),
    ],
    sentences: <String>[
      'Every conversation is an opporTUnity to sharpen your voCABulary.',
      'Her quiet enTHUsiasm made the complex topic feel effortless.',
      'Taking shared responsiBILity keeps every project moving smoothly.',
    ],
  ),

  // ── INTONATION ────────────────────────────────────────────────────────────
  PracticeResource(
    id: 'into_rising_falling',
    title: 'Rising & Falling Tones',
    subtitle: 'Signal questions, certainty & warmth',
    ipaSymbol: '↗ · ↘',
    category: ResourceCategory.intonation,
    level: DifficultyLevel.beginner,
    durationMinutes: 4,
    summary:
        'Pitch carries emotion and grammar. Use a confident falling tone on statements and WH-questions, and a curious rise on yes/no questions.',
    tags: <String>['intonation', 'pitch', 'conversation'],
    mouthGuide: MouthGuide(
      lips: 'Let facial expression mirror the tone — slight lift on rising cues.',
      tongue: 'Focus energy in the voice box rather than pushing harder with air.',
      airflow: 'Allow pitch to glide smoothly over the final content word.',
      commonMistake: 'Ending every sentence with an upward tone, sounding unsure.',
      proTip:
          'Trace a gentle arrow in the air with your finger while practicing each line.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'Are you READY? ↗',
        ipa: '/ɑːr juː ˈrɛdi ↗/',
        syllables: <String>['are', 'you', 'REA', 'dy ↗'],
        stressedIndex: 3,
        cue: 'Lift pitch on the very end to invite a yes/no reply.',
      ),
      WordDrill(
        word: 'WHERE are we? ↘',
        ipa: '/wɛər ɑːr wiː ↘/',
        syllables: <String>['WHERE', 'are', 'we ↘'],
        stressedIndex: 0,
        cue: 'WH-questions fall gently at the end when asking plainly.',
      ),
      WordDrill(
        word: 'Good JOB. ↘',
        ipa: '/ɡʊd ˈdʒɒb ↘/',
        syllables: <String>['good', 'JOB ↘'],
        stressedIndex: 1,
        cue: 'Step up slightly, then land softly downward for warmth.',
      ),
      WordDrill(
        word: 'Really? ↗',
        ipa: '/ˈrɪəli ↗/',
        syllables: <String>['rea', 'LLY ↗'],
        stressedIndex: 1,
        cue: 'High gentle curve shows genuine interest and curiosity.',
      ),
    ],
    sentences: <String>[
      'Are you ready to practice? ↗ Great — let us begin right away. ↘',
      'Where did you find this resource? ↘ It is organized so clearly. ↘',
      'Would you like to repeat it slower, ↗ or try the brisk pace? ↘',
    ],
  ),
  PracticeResource(
    id: 'into_connected_speech',
    title: 'Connected Speech & Linking',
    subtitle: 'Join words smoothly like natural speech',
    ipaSymbol: '‿',
    category: ResourceCategory.intonation,
    level: DifficultyLevel.intermediate,
    durationMinutes: 5,
    summary:
        'Native rhythm links final consonants into following vowels so phrases feel fluid instead of choppy word-by-word stops.',
    tags: <String>['linking', 'fluency', 'rhythm'],
    mouthGuide: MouthGuide(
      lips: 'Stay relaxed across word boundaries instead of resetting your jaw.',
      tongue: 'Slide the ending consonant right into the next word’s opening vowel.',
      airflow: 'Maintain a continuous stream of air through each phrase.',
      commonMistake: 'Inserting tiny glottal stops before every word that starts with a vowel.',
      proTip:
          'Imagine "pick it up" is spelled like one smooth word: "pi-ki-tup".',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'pick it up',
        ipa: '/pɪk‿ɪt‿ʌp/',
        syllables: <String>['pi', 'ki', 'TUP'],
        stressedIndex: 2,
        cue: 'Slide /k/ into "it" and /t/ lightly into "up".',
      ),
      WordDrill(
        word: 'an apple',
        ipa: '/ən‿ˈæpəl/',
        syllables: <String>['a', 'NAP', 'ple'],
        stressedIndex: 1,
        cue: 'Hear the /n/ attach cleanly onto "apple".',
      ),
      WordDrill(
        word: 'turn off',
        ipa: '/tɜːrn‿ɒf/',
        syllables: <String>['tur', 'NOFF'],
        stressedIndex: 1,
        cue: 'Connect /n/ smoothly into "off" with zero stop.',
      ),
      WordDrill(
        word: 'check out',
        ipa: '/tʃɛk‿aʊt/',
        syllables: <String>['che', 'KOUT'],
        stressedIndex: 1,
        cue: 'Keep momentum forward through the diphthong /aʊ/.',
      ),
    ],
    sentences: <String>[
      'Please PICK‿IT‿UP and TURN‿OFF the lamp before leaving.',
      'I grabbed AN‿APPLE on my way to CHECK‿OUT the library.',
      'Link short phrases smoothly without rushing your stressed words.',
    ],
  ),
  PracticeResource(
    id: 'into_thought_groups',
    title: 'Thought Groups & Pausing',
    subtitle: 'Command attention with calm phrasing',
    ipaSymbol: '/ · //',
    category: ResourceCategory.intonation,
    level: DifficultyLevel.advanced,
    durationMinutes: 5,
    summary:
        'Strategic micro-pauses (/) and full pauses (//) help listeners absorb ideas effortlessly during interviews, talks, and storytelling.',
    tags: <String>['speaking', 'pausing', 'presentations', 'advanced'],
    mouthGuide: MouthGuide(
      lips: 'Close softly during full pauses instead of filling silence with "um".',
      tongue: 'Reset tongue gently while taking a quiet nose breath.',
      airflow: 'Deliver one meaning unit per steady breath.',
      commonMistake:
          'Racing through an entire paragraph in one breathless sentence.',
      proTip:
          'Mark scripts with / for tiny breath lifts and // for confident silence.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'Short breath /',
        ipa: 'half pause',
        syllables: <String>['group', 'lift /'],
        stressedIndex: 1,
        cue: 'Hover pitch slightly mid-sentence to show more is coming.',
      ),
      WordDrill(
        word: 'Full pause //',
        ipa: 'complete stop',
        syllables: <String>['land', 'low //'],
        stressedIndex: 0,
        cue: 'Drop pitch cleanly and hold one calm beat of silence.',
      ),
      WordDrill(
        word: 'Focus word',
        ipa: 'key noun/verb',
        syllables: <String>['ONE', 'peak'],
        stressedIndex: 0,
        cue: 'Give each thought group one unmistakable highlight word.',
      ),
      WordDrill(
        word: 'Tempo shift',
        ipa: 'clarity cue',
        syllables: <String>['slow', 'DOWN'],
        stressedIndex: 1,
        cue: 'Ease speed slightly on the single takeaway line.',
      ),
    ],
    sentences: <String>[
      'When you pause intentionally / listeners have time to reflect // on your key idea.',
      'Good speakers / do not rush // — they let important words breathe.',
      'First / organize your thought // then deliver it / with calm clarity.',
    ],
  ),

  // ── MINIMAL PAIRS ─────────────────────────────────────────────────────────
  PracticeResource(
    id: 'pair_p_b_t_d',
    title: 'P vs. B & T vs. D',
    subtitle: 'Control puff of air vs. vocal vibration',
    ipaSymbol: '/p/ · /b/',
    category: ResourceCategory.minimalPairs,
    level: DifficultyLevel.beginner,
    durationMinutes: 4,
    summary:
        'Crisp plosives depend on aspiration (a light puff of air on /p/, /t/) versus soft vocal vibration (/b/, /d/).',
    tags: <String>['pairs', 'plosives', 'aspiration'],
    mouthGuide: MouthGuide(
      lips: 'Seal cleanly before releasing /p/ and /b/.',
      tongue: 'Tap crisply behind upper teeth for /t/ and /d/.',
      airflow:
          'Release a noticeable puff of air on /p/ and /t/. Keep air gentle and voiced on /b/ and /d/.',
      commonMistake: 'Softening initial /p/ and /t/ so they blend into /b/ and /d/.',
      proTip:
          'Hold a strip of paper in front of your lips: it should flutter on "pat", stay calm on "bat".',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'pat / bat',
        ipa: '/pæt/ · /bæt/',
        syllables: <String>['pat', 'bat'],
        stressedIndex: 0,
        cue: 'Crisp puff of air for "pat"; warm voice for "bat".',
      ),
      WordDrill(
        word: 'pack / back',
        ipa: '/pæk/ · /bæk/',
        syllables: <String>['pack', 'back'],
        stressedIndex: 0,
        cue: 'Feel the paper flutter slightly on "pack".',
      ),
      WordDrill(
        word: 'tie / die',
        ipa: '/taɪ/ · /daɪ/',
        syllables: <String>['tie', 'die'],
        stressedIndex: 0,
        cue: 'Sharp burst of air at release for /t/.',
      ),
      WordDrill(
        word: 'coat / code',
        ipa: '/koʊt/ · /koʊd/',
        syllables: <String>['coat', 'code'],
        stressedIndex: 1,
        cue: 'Slightly lengthen the vowel before final voiced /d/.',
      ),
    ],
    sentences: <String>[
      'Please PACK the blue BACKpack before putting on your COAT.',
      'Pat saw the little BAT flutter past the garden gate.',
      'Write the secret CODE neatly on the tag beside the TIE.',
    ],
  ),
  PracticeResource(
    id: 'pair_s_sh',
    title: 'S vs. SH Sibilants',
    subtitle: 'Sharpen bright /s/ against warm /ʃ/',
    ipaSymbol: '/s/ · /ʃ/',
    category: ResourceCategory.minimalPairs,
    level: DifficultyLevel.intermediate,
    durationMinutes: 4,
    summary:
        'A subtle lip rounding and backward tongue slide transforms a sharp /s/ (sip, sea) into a fuller, warmer /ʃ/ (ship, she).',
    tags: <String>['pairs', 'sibilants', 'clarity'],
    mouthGuide: MouthGuide(
      lips: 'Flat slight smile for /s/; gently rounded forward for /ʃ/.',
      tongue:
          'Tip close to front gum ridge for /s/; blade pulled slightly back for /ʃ/.',
      airflow: 'Focused thin hiss for /s/; softer, wider hush for /ʃ/.',
      commonMistake: 'Keeping lips flat during /ʃ/ so "she" blurs into "see".',
      proTip:
          'Alternate "sss — shhh — sss — shhh" slowly to feel the tongue slide back smoothly.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'sip / ship',
        ipa: '/sɪp/ · /ʃɪp/',
        syllables: <String>['sip', 'ship'],
        stressedIndex: 1,
        cue: 'Thin focused hiss vs. soft rounded hush.',
      ),
      WordDrill(
        word: 'sea / she',
        ipa: '/siː/ · /ʃiː/',
        syllables: <String>['sea', 'she'],
        stressedIndex: 1,
        cue: 'Keep lips rounded as you begin "she".',
      ),
      WordDrill(
        word: 'save / shave',
        ipa: '/seɪv/ · /ʃeɪv/',
        syllables: <String>['save', 'shave'],
        stressedIndex: 1,
        cue: 'Hold the glide /eɪ/ clear and steady in both words.',
      ),
      WordDrill(
        word: 'sort / short',
        ipa: '/sɔːrt/ · /ʃɔːrt/',
        syllables: <String>['sort', 'short'],
        stressedIndex: 1,
        cue: 'Round lips early before the /ʃ/ sound starts.',
      ),
    ],
    sentences: <String>[
      'SHE stood calmly beside the sparkling blue SEA.',
      'Please SORT these SHORT notes before taking a SIP of tea.',
      'We watched the tall SHIP sail steadily toward the shore.',
    ],
  ),
  PracticeResource(
    id: 'pair_ch_j',
    title: 'CH vs. J Affricates',
    subtitle: 'Air-burst /tʃ/ vs. voiced /dʒ/',
    ipaSymbol: '/tʃ/ · /dʒ/',
    category: ResourceCategory.minimalPairs,
    level: DifficultyLevel.intermediate,
    durationMinutes: 5,
    summary:
        'Keep "cheap" and "jeep" clearly distinct at the start and end of words by pairing crisp tongue stop with voicing control.',
    tags: <String>['pairs', 'affricates', 'precision'],
    mouthGuide: MouthGuide(
      lips: 'Slightly rounded forward as if preparing to say "sh".',
      tongue: 'Seal tip lightly against the ridge just behind the front teeth, then release.',
      airflow: 'Unvoiced quick burst for /tʃ/; warm voiced hum for /dʒ/.',
      commonMistake: 'Turning final /dʒ/ (badge, ridge) into a voiceless /tʃ/.',
      proTip: 'Check your throat vibration on the final sound of "badge" vs. "batch".',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'cheap / jeep',
        ipa: '/tʃiːp/ · /dʒiːp/',
        syllables: <String>['cheap', 'jeep'],
        stressedIndex: 0,
        cue: 'Crisp voiceless burst on "cheap"; voiced start on "jeep".',
      ),
      WordDrill(
        word: 'choke / joke',
        ipa: '/tʃoʊk/ · /dʒoʊk/',
        syllables: <String>['choke', 'joke'],
        stressedIndex: 1,
        cue: 'Let the vowel glide cleanly after the initial release.',
      ),
      WordDrill(
        word: 'rich / ridge',
        ipa: '/rɪtʃ/ · /rɪdʒ/',
        syllables: <String>['rich', 'ridge'],
        stressedIndex: 1,
        cue: 'Keep vowel slightly longer before the voiced ending /dʒ/.',
      ),
      WordDrill(
        word: 'batch / badge',
        ipa: '/bætʃ/ · /bædʒ/',
        syllables: <String>['batch', 'badge'],
        stressedIndex: 1,
        cue: 'Stop voice cleanly on "batch"; let it linger on "badge".',
      ),
    ],
    sentences: <String>[
      'They drove a sturdy JEEP to pick up the CHEAP wooden chairs.',
      'Everyone smiled at the gentle JOKE during the evening break.',
      'He earned a gold BADGE after finishing the final practice BATCH.',
    ],
  ),

  // ── TONGUE TWISTERS ───────────────────────────────────────────────────────
  PracticeResource(
    id: 'twister_seashells',
    title: 'Sibilant Sprint',
    subtitle: 'Agility drill for /s/ & /ʃ/ transitions',
    ipaSymbol: '/s/ ⇄ /ʃ/',
    category: ResourceCategory.tongueTwisters,
    level: DifficultyLevel.beginner,
    durationMinutes: 3,
    summary:
        'A timeless classic redesigned with paced rhythm checkpoints to build crisp lip transitions between /s/ and /ʃ/.',
    tags: <String>['twister', 'warm-up', 'speed', 'sibilants'],
    mouthGuide: MouthGuide(
      lips: 'Snap quickly between slight smile (/s/) and rounded funnel (/ʃ/).',
      tongue: 'Stay light — excess pressure slows speed and causes slurring.',
      airflow: 'Keep steady breath support so every syllable stays crisp.',
      commonMistake: 'Jumping straight to fast speed before accuracy locks in.',
      proTip:
          'Complete two clean slow rounds before raising the pacer to Natural or Brisk.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'she sells',
        ipa: '/ʃiː sɛlz/',
        syllables: <String>['she', 'sells'],
        stressedIndex: 1,
        cue: 'Round lips on "she", flatten immediately for "sells".',
      ),
      WordDrill(
        word: 'seashells',
        ipa: '/ˈsiːʃɛlz/',
        syllables: <String>['SEA', 'shells'],
        stressedIndex: 0,
        cue: 'Sharp hiss first, warm hush second — inside one word.',
      ),
      WordDrill(
        word: 'by the',
        ipa: '/baɪ ðə/',
        syllables: <String>['by', 'the'],
        stressedIndex: 0,
        cue: 'Keep "the" feather-light with a quick voiced /ð/.',
      ),
      WordDrill(
        word: 'seashore',
        ipa: '/ˈsiːʃɔːr/',
        syllables: <String>['SEA', 'shore'],
        stressedIndex: 0,
        cue: 'Finish cleanly with gentle rounding on "-shore".',
      ),
    ],
    sentences: <String>[
      'She sells seashells by the seashore.',
      'The shells she sells are surely seashells.',
      'So if she sells shells on the seashore, she sells seashore shells.',
    ],
  ),
  PracticeResource(
    id: 'twister_peter_piper',
    title: 'Plosive Pacer',
    subtitle: 'Crisp breath control on rapid /p/ bursts',
    ipaSymbol: '/p/ · /k/',
    category: ResourceCategory.tongueTwisters,
    level: DifficultyLevel.intermediate,
    durationMinutes: 4,
    summary:
        'Train rhythmic lip pops and crisp vowel rebound using light, energetic puffs of air rather than heavy tension.',
    tags: <String>['twister', 'plosives', 'energy'],
    mouthGuide: MouthGuide(
      lips: 'Spring lightly apart on every /p/ — think "bouncy", not tense.',
      tongue: 'Lift swiftly for final /k/ and /d/ releases.',
      airflow: 'Take one calm breath before each clause.',
      commonMistake: 'Pressing lips too firmly and losing steady tempo.',
      proTip:
          'Whisper the line once first — it forces super crisp lip articulation.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'Peter Piper',
        ipa: '/ˈpiːtər ˈpaɪpər/',
        syllables: <String>['PE', 'ter', 'PI', 'per'],
        stressedIndex: 2,
        cue: 'Bounce lightly across all three /p/ releases.',
      ),
      WordDrill(
        word: 'picked a peck',
        ipa: '/pɪkt ə pɛk/',
        syllables: <String>['PICKED', 'a', 'PECK'],
        stressedIndex: 2,
        cue: 'Make the tiny "a" a relaxed schwa /ə/.',
      ),
      WordDrill(
        word: 'pickled peppers',
        ipa: '/ˈpɪkəld ˈpɛpərz/',
        syllables: <String>['PICK', 'led', 'PEP', 'pers'],
        stressedIndex: 2,
        cue: 'Contrast /ɪ/ cleanly against /ɛ/.',
      ),
      WordDrill(
        word: 'peck of',
        ipa: '/pɛk‿əv/',
        syllables: <String>['PECK', 'of'],
        stressedIndex: 0,
        cue: 'Link /k/ swiftly into a tiny unstressed "of".',
      ),
    ],
    sentences: <String>[
      'Peter Piper picked a peck of pickled peppers.',
      'A peck of pickled peppers Peter Piper picked.',
      'Keep every /p/ crisp, buoyant, and evenly spaced.',
    ],
  ),
  PracticeResource(
    id: 'twister_red_lorry',
    title: 'Consonant Chain',
    subtitle: 'Rapid alternation between /r/ and /l/',
    ipaSymbol: '/r/ ⇄ /l/',
    category: ResourceCategory.tongueTwisters,
    level: DifficultyLevel.advanced,
    durationMinutes: 4,
    summary:
        'High-precision tongue agility workout combining floating /r/ curls and crisp /l/ taps back-to-back.',
    tags: <String>['twister', 'advanced', 'r-l', 'agility'],
    mouthGuide: MouthGuide(
      lips: 'Alternate rounded forward lips ("red") with soft relaxed lips ("lorry").',
      tongue: 'Never let the tongue tip touch the gum ridge during /r/.',
      airflow: 'Stay rhythmic and light; pause immediately if sounds begin to merge.',
      commonMistake: 'Speeding up on "yellow lorry" until both sounds swap.',
      proTip:
          'Practice slowly four times in a row, then celebrate one brisk spotless cycle.',
    ),
    words: <WordDrill>[
      WordDrill(
        word: 'red lorry',
        ipa: '/rɛd ˈlɒri/',
        syllables: <String>['RED', 'lor', 'ry'],
        stressedIndex: 0,
        cue: 'Curl back for /r/, tap ridge for /l/, curl back for /r/.',
      ),
      WordDrill(
        word: 'yellow lorry',
        ipa: '/ˈjɛloʊ ˈlɒri/',
        syllables: <String>['YEL', 'low', 'LOR', 'ry'],
        stressedIndex: 0,
        cue: 'Glide cleanly through /l/ without rushing the rounded /oʊ/.',
      ),
      WordDrill(
        word: 'truly rural',
        ipa: '/ˈtruːli ˈrʊərəl/',
        syllables: <String>['TRU', 'ly', 'RU', 'ral'],
        stressedIndex: 2,
        cue: 'Hold steady breath across the final /rəl/ finish.',
      ),
      WordDrill(
        word: 'freshly rolled',
        ipa: '/ˈfrɛʃli roʊld/',
        syllables: <String>['FRESH', 'ly', 'rolled'],
        stressedIndex: 0,
        cue: 'Let the lip rounding carry softly into "rolled".',
      ),
    ],
    sentences: <String>[
      'Red lorry, yellow lorry, red lorry, yellow lorry.',
      'Truly rural lanes lead past the freshly rolled lawn.',
      'Accuracy first, calm rhythm second, crisp speed last.',
    ],
  ),
];

const List<StressQuizQuestion> stressQuizQuestions = <StressQuizQuestion>[
  StressQuizQuestion(
    word: 'pronunciation',
    ipa: '/prəˌnʌnsiˈeɪʃən/',
    syllables: <String>['pro', 'nun', 'ci', 'a', 'tion'],
    stressedIndex: 3,
    hint: 'Watch the suffix ending: -tion pulls primary stress one beat left.',
    explanation:
        'Primary stress lands on "a" (/ˈeɪ/) right before "-tion", with a lighter secondary stress on "nun".',
  ),
  StressQuizQuestion(
    word: 'photography',
    ipa: '/fəˈtɒɡrəfi/',
    syllables: <String>['pho', 'tog', 'ra', 'phy'],
    stressedIndex: 1,
    hint: 'Notice how it shifts away from "PHO-to".',
    explanation:
        'Unlike "PHO-to", "-graphy" shifts primary stress to "tog" (/ˈtɒɡ/), weakening the first vowel to /ə/.',
  ),
  StressQuizQuestion(
    word: 'electricity',
    ipa: '/ɪˌlɛkˈtrɪsəti/',
    syllables: <String>['e', 'lec', 'tri', 'ci', 'ty'],
    stressedIndex: 2,
    hint: 'The -ity ending acts like a stress magnet.',
    explanation:
        'Words ending in "-ity" place primary stress on the syllable just before it: "tri" (/ˈtrɪ/).',
  ),
  StressQuizQuestion(
    word: 'opportunity',
    ipa: '/ˌɒpərˈtjuːnəti/',
    syllables: <String>['op', 'por', 'tu', 'ni', 'ty'],
    stressedIndex: 2,
    hint: 'Say it smoothly and listen for the highest, longest vowel.',
    explanation:
        'Primary stress hits "tu" (/ˈtjuː/) right before "-nity", giving the word its natural wave.',
  ),
  StressQuizQuestion(
    word: 'vocabulary',
    ipa: '/vəˈkæbjʊləri/',
    syllables: <String>['vo', 'cab', 'u', 'lar', 'y'],
    stressedIndex: 1,
    hint: 'Keep the opening "vo-" soft and brief.',
    explanation:
        'The stress peaks immediately on "cab" (/ˈkæb/), letting the remaining syllables flow quickly.',
  ),
  StressQuizQuestion(
    word: 'enthusiasm',
    ipa: '/ɪnˈθjuːziæzəm/',
    syllables: <String>['en', 'thu', 'si', 'asm'],
    stressedIndex: 1,
    hint: 'Listen right after the soft opening "en-".',
    explanation:
        'Primary stress lands strongly on "thu" (/ˈθjuː/) with a clear voiceless TH sound.',
  ),
];

const List<MinimalPairSet> minimalPairSets = <MinimalPairSet>[
  MinimalPairSet(
    title: 'Short vs. Long I',
    leftIpa: '/ʃɪp/',
    rightIpa: '/ʃiːp/',
    leftWord: 'ship',
    rightWord: 'sheep',
    contrastTip: 'Relaxed jaw on "ship", gentle smile & firmness on "sheep".',
    examplePairSentence: 'The ship carried wool from ten fluffy sheep.',
    resourceId: 'vowel_short_long_i',
  ),
  MinimalPairSet(
    title: 'Clear R vs. L',
    leftIpa: '/laɪt/',
    rightIpa: '/raɪt/',
    leftWord: 'light',
    rightWord: 'right',
    contrastTip: 'Tip taps behind teeth for /l/; floats curled back for /r/.',
    examplePairSentence: 'Take a right turn just after the bright light.',
    resourceId: 'cons_r_vs_l',
  ),
  MinimalPairSet(
    title: 'V vs. W Lips',
    leftIpa: '/vɛst/',
    rightIpa: '/wɛst/',
    leftWord: 'vest',
    rightWord: 'west',
    contrastTip: 'Lower lip meets upper teeth (/v/) vs. rounded circle (/w/).',
    examplePairSentence: 'She packed a warm vest for her trip west.',
    resourceId: 'cons_v_w_b',
  ),
  MinimalPairSet(
    title: 'S vs. SH Hush',
    leftIpa: '/siː/',
    rightIpa: '/ʃiː/',
    leftWord: 'sea',
    rightWord: 'she',
    contrastTip: 'Bright thin hiss (/s/) vs. rounded, wider hush (/ʃ/).',
    examplePairSentence: 'She loves reading beside the quiet sea.',
    resourceId: 'pair_s_sh',
  ),
  MinimalPairSet(
    title: 'P vs. B Plosives',
    leftIpa: '/pæk/',
    rightIpa: '/bæk/',
    leftWord: 'pack',
    rightWord: 'back',
    contrastTip: 'Notice the crisp puff of air leaving your lips on "pack".',
    examplePairSentence: 'Pack everything neatly in the back seat.',
    resourceId: 'pair_p_b_t_d',
  ),
  MinimalPairSet(
    title: 'CH vs. J Affricates',
    leftIpa: '/tʃiːp/',
    rightIpa: '/dʒiːp/',
    leftWord: 'cheap',
    rightWord: 'jeep',
    contrastTip: 'Unvoiced sharp burst (/tʃ/) vs. warm vocal buzz (/dʒ/).',
    examplePairSentence: 'That cheap backpack fits right inside the jeep.',
    resourceId: 'pair_ch_j',
  ),
];

const List<TwisterPreset> twisterPresets = <TwisterPreset>[
  TwisterPreset(
    title: 'Seashells Classic',
    focusBadge: '/s/ ⇄ /ʃ/',
    text: 'She sells seashells by the seashore',
    tip: 'Switch smoothly between flat smile (/s/) and rounded lips (/ʃ/).',
    resourceId: 'twister_seashells',
  ),
  TwisterPreset(
    title: 'Peter Piper Bounce',
    focusBadge: '/p/ · /k/',
    text: 'Peter Piper picked a peck of pickled peppers',
    tip: 'Keep lips buoyant and light — never squeeze tight on /p/.',
    resourceId: 'twister_peter_piper',
  ),
  TwisterPreset(
    title: 'Red Lorry Chain',
    focusBadge: '/r/ ⇄ /l/',
    text: 'Red lorry yellow lorry red lorry yellow lorry',
    tip: 'Slow down first so every /r/ stays curled back cleanly.',
    resourceId: 'twister_red_lorry',
  ),
];

PracticeResource dailyFocusResource() {
  final dayIndex = DateTime.now().difference(DateTime(2026, 1, 1)).inDays.abs();
  return curatedResources[dayIndex % curatedResources.length];
}
