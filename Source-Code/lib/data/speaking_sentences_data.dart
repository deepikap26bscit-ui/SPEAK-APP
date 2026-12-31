import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum SpeakingGroup {
  greetingsDaily,
  travelCampus,
  confidenceClarity;

  String get label => switch (this) {
        SpeakingGroup.greetingsDaily => 'Greetings & Daily',
        SpeakingGroup.travelCampus => 'Travel & Campus',
        SpeakingGroup.confidenceClarity => 'Confidence & Clarity',
      };

  IconData get icon => switch (this) {
        SpeakingGroup.greetingsDaily => Icons.waving_hand_rounded,
        SpeakingGroup.travelCampus => Icons.directions_walk_rounded,
        SpeakingGroup.confidenceClarity => Icons.record_voice_over_rounded,
      };

  Color get accentColor => switch (this) {
        SpeakingGroup.greetingsDaily => AppColors.teal,
        SpeakingGroup.travelCampus => AppColors.sky,
        SpeakingGroup.confidenceClarity => AppColors.violet,
      };
}

class SpeakingSentence {
  const SpeakingSentence({
    required this.id,
    required this.sentence,
    required this.context,
    required this.tip,
    required this.focusSounds,
    required this.group,
  });

  final String id;
  final String sentence;
  final String context;
  final String tip;
  final String focusSounds;
  final SpeakingGroup group;

  Color get accentColor => group.accentColor;
}

class WordEvaluation {
  const WordEvaluation({required this.word, required this.matched});

  final String word;
  final bool matched;
}

class SpeechEvaluationResult {
  const SpeechEvaluationResult({
    required this.transcript,
    required this.accuracyPercent,
    required this.wordResults,
    required this.feedback,
  });

  final String transcript;
  final int accuracyPercent;
  final List<WordEvaluation> wordResults;
  final String feedback;
}

String _cleanToken(String raw) =>
    raw.toLowerCase().replaceAll(RegExp(r"[^a-z0-9']"), '');

SpeechEvaluationResult evaluateSpokenSentence({
  required String targetSentence,
  required String spokenTranscript,
}) {
  final targetDisplayWords = targetSentence
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();

  final spokenCounts = <String, int>{};
  for (final raw in spokenTranscript.trim().split(RegExp(r'\s+'))) {
    final cleaned = _cleanToken(raw);
    if (cleaned.isEmpty) continue;
    spokenCounts[cleaned] = (spokenCounts[cleaned] ?? 0) + 1;
  }

  var matchedCount = 0;
  final results = <WordEvaluation>[];
  for (final displayWord in targetDisplayWords) {
    final key = _cleanToken(displayWord);
    final remaining = spokenCounts[key] ?? 0;
    if (remaining > 0) {
      spokenCounts[key] = remaining - 1;
      matchedCount++;
      results.add(WordEvaluation(word: displayWord, matched: true));
    } else {
      results.add(WordEvaluation(word: displayWord, matched: false));
    }
  }

  final accuracy = targetDisplayWords.isEmpty
      ? 0
      : ((matchedCount / targetDisplayWords.length) * 100).round();

  final feedback = accuracy == 100
      ? 'Excellent! Every word matched clearly.'
      : accuracy >= 80
          ? 'Great speaking! Retry the coral word to reach 100%.'
          : accuracy >= 50
              ? 'Good effort! Listen slowly once and try again.'
              : 'Keep going! Tap "Listen First", then speak clearly into the mic.';

  return SpeechEvaluationResult(
    transcript: spokenTranscript.trim(),
    accuracyPercent: accuracy,
    wordResults: results,
    feedback: feedback,
  );
}

const List<SpeakingSentence> speakingSentences = <SpeakingSentence>[
  // ── GREETINGS & DAILY ─────────────────────────────────────────────────────
  SpeakingSentence(
    id: 'speak_01',
    sentence: 'Hello, how are you today?',
    context: 'Friendly everyday greeting',
    tip: 'Rise gently at the end on "today?" to sound warm and open.',
    focusSounds: '↗ rising tone',
    group: SpeakingGroup.greetingsDaily,
  ),
  SpeakingSentence(
    id: 'speak_02',
    sentence: 'Good morning, nice to meet you.',
    context: 'First introduction with someone new',
    tip: 'Keep "to" light like /tə/ and stress "MORN-ing" and "MEET".',
    focusSounds: '/ə/ weak form',
    group: SpeakingGroup.greetingsDaily,
  ),
  SpeakingSentence(
    id: 'speak_03',
    sentence: 'Thank you very much for your help.',
    context: 'Expressing polite gratitude',
    tip: 'Use a light voiceless TH on "Thank" and lip-teeth buzz on "very".',
    focusSounds: '/θ/ · /v/',
    group: SpeakingGroup.greetingsDaily,
  ),
  SpeakingSentence(
    id: 'speak_04',
    sentence: 'Please speak a little more slowly.',
    context: 'Asking someone to adjust their pace',
    tip: 'Hold a bright /iː/ vowel on "Please" and "speak".',
    focusSounds: '/iː/ long vowel',
    group: SpeakingGroup.greetingsDaily,
  ),
  SpeakingSentence(
    id: 'speak_05',
    sentence: 'I practice English every single day.',
    context: 'Sharing your learning routine',
    tip: 'Stress the content words: PRAC-tice, ENG-lish, EV-ery, DAY.',
    focusSounds: 'sentence stress',
    group: SpeakingGroup.greetingsDaily,
  ),

  // ── TRAVEL & CAMPUS ───────────────────────────────────────────────────────
  SpeakingSentence(
    id: 'speak_06',
    sentence: 'Excuse me, where is the library?',
    context: 'Asking directions on campus',
    tip: 'Pause slightly after "Excuse me" and drop pitch softly at the end.',
    focusSounds: '↘ WH-question',
    group: SpeakingGroup.travelCampus,
  ),
  SpeakingSentence(
    id: 'speak_07',
    sentence: 'Could I have a glass of water, please?',
    context: 'Polite request at a café or home',
    tip: 'Link "have a" smoothly together with one steady stream of breath.',
    focusSounds: 'linking ‿',
    group: SpeakingGroup.travelCampus,
  ),
  SpeakingSentence(
    id: 'speak_08',
    sentence: 'The train arrives at nine o’clock.',
    context: 'Sharing travel timing clearly',
    tip: 'Use a soft voiced /ð/ on "The" and clear /r/ in "train".',
    focusSounds: '/ð/ · /tr/',
    group: SpeakingGroup.travelCampus,
  ),
  SpeakingSentence(
    id: 'speak_09',
    sentence: 'I would like to ask a quick question.',
    context: 'Speaking up in class or meetings',
    tip: 'Say "quick" and "question" with crisp rounded /kw/.',
    focusSounds: '/kw/ cluster',
    group: SpeakingGroup.travelCampus,
  ),
  SpeakingSentence(
    id: 'speak_10',
    sentence: 'We are meeting outside the main gate.',
    context: 'Coordinating plans with friends',
    tip: 'Maintain smooth rhythm between "OUT-side" and "MAIN GATE".',
    focusSounds: 'rhythm & clarity',
    group: SpeakingGroup.travelCampus,
  ),

  // ── CONFIDENCE & CLARITY ──────────────────────────────────────────────────
  SpeakingSentence(
    id: 'speak_11',
    sentence: 'Clear speaking takes calm daily practice.',
    context: 'Encouraging study affirmation',
    tip: 'Contrast the clear /k/ bursts in "clear", "calm", and "practice".',
    focusSounds: '/k/ plosives',
    group: SpeakingGroup.confidenceClarity,
  ),
  SpeakingSentence(
    id: 'speak_12',
    sentence: 'I am learning to pronounce words clearly.',
    context: 'Describing your SPEAKORA goal',
    tip: 'Shift crisp stress onto "pro-NOUNCE" and "CLEAR-ly".',
    focusSounds: 'word stress',
    group: SpeakingGroup.confidenceClarity,
  ),
  SpeakingSentence(
    id: 'speak_13',
    sentence: 'Let us take a short breath before speaking.',
    context: 'Resetting pacing during a talk',
    tip: 'Keep final /θ/ in "breath" airy without vocal buzz.',
    focusSounds: '/θ/ final sound',
    group: SpeakingGroup.confidenceClarity,
  ),
  SpeakingSentence(
    id: 'speak_14',
    sentence: 'Please read this sentence aloud twice.',
    context: 'Practicing repetition drills',
    tip: 'Separate voiced /ð/ in "this" from crisp /s/ in "sentence".',
    focusSounds: '/ð/ · /s/',
    group: SpeakingGroup.confidenceClarity,
  ),
  SpeakingSentence(
    id: 'speak_15',
    sentence: 'Every small step helps me improve.',
    context: 'Building daily speaking confidence',
    tip: 'Sound a gentle /v/ buzz in "Every" and "improve".',
    focusSounds: '/v/ clarity',
    group: SpeakingGroup.confidenceClarity,
  ),
];
