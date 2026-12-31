import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/speaking_sentences_data.dart';
import '../providers/speakora_store.dart';
import '../services/speech_recognition_service.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/waveform_painter.dart';

class SpeakingPracticeScreen extends StatefulWidget {
  const SpeakingPracticeScreen({super.key});

  @override
  State<SpeakingPracticeScreen> createState() => _SpeakingPracticeScreenState();
}

class _SpeakingPracticeScreenState extends State<SpeakingPracticeScreen> {
  final _fallbackCtrl = TextEditingController();
  SpeakingGroup? _selectedGroup;
  int _currentIndex = 0;

  bool _isListening = false;
  bool _micUnavailable = false;
  String _liveTranscript = '';
  String? _statusMessage;
  SpeechEvaluationResult? _evaluation;
  Timer? _pollTimer;
  Timer? _ttsPulseTimer;
  bool _speakingPrompt = false;

  @override
  void dispose() {
    _pollTimer?.cancel();
    _ttsPulseTimer?.cancel();
    _fallbackCtrl.dispose();
    SpeechService.stop();
    SpeechRecognitionService.stop();
    super.dispose();
  }

  SpeakingSentence get _currentSentence => speakingSentences[_currentIndex];

  Future<void> _listenToSentence({double rate = 0.85}) async {
    if (_isListening) {
      await _stopMic();
    }
    if (!SpeechService.isEnabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Pronunciation audio is muted. Turn on sound in Settings.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }
    _ttsPulseTimer?.cancel();
    setState(() => _speakingPrompt = true);
    await SpeechService.speak(_currentSentence.sentence, rate: rate);
    _ttsPulseTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _speakingPrompt = false);
    });
  }

  Future<void> _toggleMic() async {
    if (_isListening) {
      await _stopMic();
      return;
    }

    _ttsPulseTimer?.cancel();
    await SpeechService.stop();
    setState(() {
      _speakingPrompt = false;
      _liveTranscript = '';
      _evaluation = null;
      _statusMessage = 'Starting device microphone...';
    });

    final snapshot = await SpeechRecognitionService.start();
    if (!mounted) return;

    _applySnapshot(snapshot);
    if (snapshot.status == SttStatus.listening ||
        snapshot.status == SttStatus.permission ||
        snapshot.status == SttStatus.processing) {
      _startPolling();
    }
  }

  Future<void> _stopMic() async {
    _pollTimer?.cancel();
    final snapshot = await SpeechRecognitionService.stop();
    if (!mounted) return;
    setState(() => _isListening = false);
    if (snapshot.transcript.trim().isNotEmpty) {
      _finishWithTranscript(snapshot.transcript);
    } else if (snapshot.error.isNotEmpty) {
      setState(() => _statusMessage = snapshot.error);
    } else {
      setState(() => _statusMessage = 'Tap the microphone to practice again.');
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(milliseconds: 220), (_) async {
      final snapshot = await SpeechRecognitionService.poll();
      if (!mounted) return;
      _applySnapshot(snapshot);
    });
  }

  void _applySnapshot(SttSnapshot snapshot) {
    switch (snapshot.status) {
      case SttStatus.permission:
        setState(() {
          _isListening = false;
          _statusMessage = snapshot.error.isNotEmpty
              ? snapshot.error
              : 'Please allow microphone access.';
        });
      case SttStatus.listening:
        setState(() {
          _isListening = true;
          _micUnavailable = false;
          _liveTranscript = snapshot.transcript;
          _statusMessage = 'Listening... Speak the sentence aloud.';
        });
      case SttStatus.processing:
        setState(() {
          _isListening = true;
          _liveTranscript = snapshot.transcript;
          _statusMessage = 'Analyzing what you said...';
        });
      case SttStatus.done:
        _pollTimer?.cancel();
        setState(() => _isListening = false);
        if (snapshot.transcript.trim().isNotEmpty) {
          _finishWithTranscript(snapshot.transcript);
        }
      case SttStatus.error:
        _pollTimer?.cancel();
        setState(() {
          _isListening = false;
          _statusMessage = snapshot.error.isNotEmpty
              ? snapshot.error
              : 'Could not hear clearly. Please try again.';
        });
      case SttStatus.unavailable:
        _pollTimer?.cancel();
        setState(() {
          _isListening = false;
          _micUnavailable = true;
          _statusMessage = snapshot.error.isNotEmpty
              ? snapshot.error
              : 'Microphone speech recognition is unavailable on this device.';
        });
      case SttStatus.idle:
        break;
    }
  }

  void _finishWithTranscript(String transcript) {
    final result = evaluateSpokenSentence(
      targetSentence: _currentSentence.sentence,
      spokenTranscript: transcript,
    );
    SpeakoraScope.of(context)
        .recordSpeakingScore(_currentSentence.id, result.accuracyPercent);
    setState(() {
      _liveTranscript = transcript.trim();
      _evaluation = result;
      _statusMessage = result.feedback;
    });
  }

  void _checkTypedFallback() {
    final typed = _fallbackCtrl.text.trim();
    if (typed.isEmpty) return;
    FocusScope.of(context).unfocus();
    _finishWithTranscript(typed);
  }

  void _selectSentence(int globalIndex) {
    _pollTimer?.cancel();
    SpeechRecognitionService.stop();
    SpeechService.stop();
    setState(() {
      _currentIndex = globalIndex.clamp(0, speakingSentences.length - 1);
      _isListening = false;
      _speakingPrompt = false;
      _liveTranscript = '';
      _evaluation = null;
      _statusMessage = null;
      _fallbackCtrl.clear();
    });
  }

  void _stepSentence(int delta) {
    final total = speakingSentences.length;
    _selectSentence((_currentIndex + delta + total) % total);
  }

  List<SpeakingSentence> _filtered() {
    if (_selectedGroup == null) return speakingSentences;
    return speakingSentences.where((s) => s.group == _selectedGroup).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final current = _currentSentence;
    final accent = current.accentColor;
    final deep = Color.lerp(accent, const Color(0xFF171625), 0.36)!;
    final bestScore = store.speakingBestScore(current.id);
    final visible = _filtered();
    final practicedCount = store.practicedSpeakingCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Speaking Practice'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
              children: [
                // Target Sentence Card
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [deep, accent],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: isDark ? 0.24 : 0.28),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${_currentIndex + 1}/${speakingSentences.length} · ${current.focusSounds}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (bestScore != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.teal.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Best $bestScore%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        current.sentence,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                          height: 1.22,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${current.context}  ·  ${current.tip}',
                        style: const TextStyle(
                          color: Color(0xE8FFFFFF),
                          fontSize: 13.5,
                          height: 1.38,
                        ),
                      ),
                      if (_speakingPrompt) ...[
                        const SizedBox(height: 12),
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedWaveform(
                              active: true,
                              barCount: 6,
                              height: 16,
                              barWidth: 2.5,
                              spacing: 2,
                              color: Colors.white,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Listening to model pronunciation...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _listenToSentence(),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: accent,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 10,
                              ),
                            ),
                            icon: const Icon(Icons.volume_up_rounded, size: 19),
                            label: const Text('Listen First'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _listenToSentence(rate: 0.62),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.55),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(
                              Icons.slow_motion_video_rounded,
                              size: 18,
                            ),
                            label: const Text('Slow'),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Previous sentence',
                            onPressed: () => _stepSentence(-1),
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.16),
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Next sentence',
                            onPressed: () => _stepSentence(1),
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.16),
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.chevron_right_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Device Microphone Studio Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          _isListening ? 'Listening...' : 'Practice with Microphone',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _statusMessage ??
                              'Tap the microphone and read the sentence aloud clearly.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontSize: 12.5,
                              ),
                        ),
                        const SizedBox(height: 18),
                        GestureDetector(
                          onTap: _toggleMic,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 86,
                            height: 86,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: _isListening
                                    ? const [AppColors.coral, Color(0xFFD93850)]
                                    : [accent, AppColors.indigo],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (_isListening ? AppColors.coral : accent)
                                      .withValues(alpha: _isListening ? 0.45 : 0.28),
                                  blurRadius: _isListening ? 24 : 16,
                                  spreadRadius: _isListening ? 4 : 0,
                                ),
                              ],
                            ),
                            child: Icon(
                              _isListening
                                  ? Icons.stop_rounded
                                  : Icons.mic_rounded,
                              color: Colors.white,
                              size: 38,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _isListening ? 'Tap to Stop' : 'Tap to Speak',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: _isListening ? AppColors.coral : accent,
                              ),
                        ),
                        if (_isListening) ...[
                          const SizedBox(height: 12),
                          const AnimatedWaveform(
                            active: true,
                            barCount: 14,
                            height: 26,
                            color: AppColors.coral,
                          ),
                        ],
                        if (_liveTranscript.isNotEmpty &&
                            _evaluation == null) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest
                                  .withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '"$_liveTranscript"',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],

                        // Real word-by-word evaluation feedback
                        if (_evaluation != null) ...[
                          const SizedBox(height: 18),
                          const Divider(),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              ProgressRing(
                                progress: _evaluation!.accuracyPercent / 100.0,
                                size: 68,
                                strokeWidth: 7,
                                color: _evaluation!.accuracyPercent >= 80
                                    ? AppColors.teal
                                    : (_evaluation!.accuracyPercent >= 50
                                        ? AppColors.amber
                                        : AppColors.coral),
                                child: Text(
                                  '${_evaluation!.accuracyPercent}%',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w900),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _evaluation!.feedback,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Heard: "${_evaluation!.transcript}"',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 7,
                            runSpacing: 7,
                            children: _evaluation!.wordResults.map((w) {
                              final color = w.matched
                                  ? AppColors.teal
                                  : AppColors.coral;
                              final fg = isDark
                                  ? Color.lerp(color, Colors.white, 0.35)!
                                  : color;
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(
                                    alpha: isDark ? 0.25 : 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      w.matched
                                          ? Icons.check_rounded
                                          : Icons.close_rounded,
                                      size: 13,
                                      color: fg,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      w.word,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: fg,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _toggleMic,
                                  icon: const Icon(Icons.replay_rounded, size: 18),
                                  label: const Text('Try Again'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () => _stepSentence(1),
                                  icon: const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Next'),
                                ),
                              ),
                            ],
                          ),
                        ],

                        // Fallback text check when microphone service is unavailable
                        if (_micUnavailable) ...[
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 12),
                          Text(
                            'Quick Self-Check (type what you practiced aloud):',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _fallbackCtrl,
                                  onSubmitted: (_) => _checkTypedFallback(),
                                  decoration: const InputDecoration(
                                    hintText: 'Type the sentence here...',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: _checkTypedFallback,
                                child: const Text('Check'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Progress Summary
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Speaking Progress',
                                    style:
                                        Theme.of(context).textTheme.labelLarge,
                                  ),
                                  Text(
                                    '$practicedCount of ${speakingSentences.length} practiced · ${store.speakingMasteredCount} mastered (80%+)',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${((practicedCount / speakingSentences.length) * 100).round()}%',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: colors.primary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: (practicedCount / speakingSentences.length)
                                .clamp(0.0, 1.0),
                            minHeight: 7,
                            backgroundColor: colors.surfaceContainerHighest,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.teal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Group Filter Chips
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('All (${speakingSentences.length})'),
                          selected: _selectedGroup == null,
                          onSelected: (_) =>
                              setState(() => _selectedGroup = null),
                          showCheckmark: false,
                        ),
                      ),
                      ...SpeakingGroup.values.map((group) {
                        final selected = _selectedGroup == group;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            avatar: Icon(
                              group.icon,
                              size: 15,
                              color:
                                  selected ? Colors.white : group.accentColor,
                            ),
                            label: Text(group.label),
                            selected: selected,
                            onSelected: (_) => setState(
                              () => _selectedGroup = selected ? null : group,
                            ),
                            showCheckmark: false,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Sentence List
                Text(
                  'Practice Sentences',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                ...visible.map((item) {
                  final globalIdx =
                      speakingSentences.indexWhere((s) => s.id == item.id);
                  final active = globalIdx == _currentIndex;
                  final score = store.speakingBestScore(item.id);
                  final fg = isDark
                      ? Color.lerp(item.accentColor, Colors.white, 0.36)!
                      : item.accentColor;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: active
                              ? item.accentColor
                              : colors.outlineVariant,
                          width: active ? 1.7 : 1,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        onTap: () => _selectSentence(globalIdx),
                        leading: CircleAvatar(
                          backgroundColor: active
                              ? item.accentColor
                              : item.accentColor
                                  .withValues(alpha: isDark ? 0.24 : 0.12),
                          foregroundColor: active ? Colors.white : fg,
                          child: Icon(
                            Icons.mic_rounded,
                            size: 19,
                          ),
                        ),
                        title: Text(
                          item.sentence,
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(
                                fontSize: 14,
                                color: active ? fg : null,
                              ),
                        ),
                        subtitle: Text(
                          '${item.context} · ${item.focusSounds}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: score == null
                            ? const Icon(Icons.chevron_right_rounded)
                            : Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: (score >= 80
                                          ? AppColors.teal
                                          : AppColors.amber)
                                      .withValues(alpha: isDark ? 0.24 : 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '$score%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: score >= 80
                                        ? (isDark
                                            ? const Color(0xFF3CCAB6)
                                            : AppColors.teal)
                                        : AppColors.amber,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
