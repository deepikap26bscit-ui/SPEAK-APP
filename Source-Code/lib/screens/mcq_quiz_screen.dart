import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../data/mcq_quiz_data.dart';
import '../providers/speakora_store.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/waveform_painter.dart';

class McqQuizScreen extends StatefulWidget {
  const McqQuizScreen({super.key, this.initialTopic = McqTopic.all});

  final McqTopic initialTopic;

  @override
  State<McqQuizScreen> createState() => _McqQuizScreenState();
}

class _McqQuizScreenState extends State<McqQuizScreen> {
  late McqTopic _topic;
  late List<McqQuestion> _questions;
  final Map<int, int> _answers = <int, int>{};

  int _index = 0;
  int _score = 0;
  int _streak = 0;
  int _bestStreak = 0;
  bool _finished = false;
  bool _recorded = false;
  bool _speaking = false;
  Timer? _pulseTimer;

  static const _optionLabels = <String>['A', 'B', 'C', 'D'];

  @override
  void initState() {
    super.initState();
    _topic = widget.initialTopic;
    _questions = questionsForTopic(_topic);
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    SpeechService.stop();
    super.dispose();
  }

  void _changeTopic(McqTopic topic) {
    _pulseTimer?.cancel();
    SpeechService.stop();
    setState(() {
      _topic = topic;
      _questions = questionsForTopic(topic);
      _answers.clear();
      _index = 0;
      _score = 0;
      _streak = 0;
      _bestStreak = 0;
      _finished = false;
      _recorded = false;
      _speaking = false;
    });
  }

  void _restart() => _changeTopic(_topic);

  Future<void> _speakWord(String text) async {
    _pulseTimer?.cancel();
    setState(() => _speaking = true);
    await SpeechService.speak(text, rate: 0.85);
    _pulseTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _speaking = false);
    });
  }

  void _selectAnswer(int optionIndex) {
    if (_answers.containsKey(_index)) return;
    final question = _questions[_index];
    final correct = optionIndex == question.correctIndex;

    setState(() {
      _answers[_index] = optionIndex;
      if (correct) {
        _score++;
        _streak++;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _streak = 0;
      }
    });
  }

  void _nextQuestion() {
    if (_index + 1 >= _questions.length) {
      setState(() => _finished = true);
      if (!_recorded) {
        _recorded = true;
        SpeakoraScope.of(context).recordMcqResult(
          correct: _score,
          total: _questions.length,
          label: '${_topic.label} Quiz',
        );
      }
    } else {
      _pulseTimer?.cancel();
      SpeechService.stop();
      setState(() {
        _index++;
        _speaking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary & Pronunciation Quiz'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
              children: [
                // Topic Switcher Chips
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: McqTopic.values.map((topic) {
                      final selected = _topic == topic;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Icon(
                            topic.icon,
                            size: 15,
                            color: selected ? Colors.white : topic.accentColor,
                          ),
                          label: Text(topic.label),
                          selected: selected,
                          onSelected: (_) => _changeTopic(topic),
                          showCheckmark: false,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                if (_finished)
                  _buildScoreSummary(context, store, colors, isDark)
                else
                  _buildQuestionView(context, colors, isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionView(
    BuildContext context,
    ColorScheme colors,
    bool isDark,
  ) {
    final question = _questions[_index];
    final picked = _answers[_index];
    final answered = picked != null;
    final isCorrect = picked == question.correctIndex;
    final accent = question.topic.accentColor;
    final fg = isDark ? Color.lerp(accent, Colors.white, 0.36)! : accent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Live Progress & Score Header
        Row(
          children: [
            Text(
              'Question ${_index + 1} of ${_questions.length}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const Spacer(),
            if (_streak >= 2)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.coral.withValues(alpha: isDark ? 0.25 : 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '🔥 $_streak',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isDark ? const Color(0xFFFFB4A1) : AppColors.coral,
                  ),
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Score $_score',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (_index + (answered ? 1 : 0)) / _questions.length,
            minHeight: 7,
            backgroundColor: colors.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(accent),
          ),
        ),
        const SizedBox(height: 16),

        // Question Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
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
                        color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        question.topic.label.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: fg,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (question.spokenText != null)
                      FilledButton.tonalIcon(
                        onPressed: () => _speakWord(question.spokenText!),
                        style: FilledButton.styleFrom(
                          backgroundColor: _speaking
                              ? accent
                              : accent.withValues(alpha: isDark ? 0.26 : 0.12),
                          foregroundColor: _speaking ? Colors.white : fg,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                        ),
                        icon: Icon(
                          _speaking
                              ? Icons.graphic_eq_rounded
                              : Icons.volume_up_rounded,
                          size: 16,
                        ),
                        label: const Text(
                          'Hear Word',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  question.prompt,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 21,
                        height: 1.28,
                      ),
                ),
                const SizedBox(height: 18),

                // 4 Working Answer Buttons (A / B / C / D)
                ...List<Widget>.generate(question.options.length, (optIdx) {
                  final isTarget = optIdx == question.correctIndex;
                  final isPicked = optIdx == picked;

                  Color bg = colors.surfaceContainerHighest.withValues(
                    alpha: isDark ? 0.55 : 0.6,
                  );
                  Color border = colors.outlineVariant;
                  Color badgeBg = colors.surface;
                  Color badgeFg = colors.onSurfaceVariant;
                  Color textColor = colors.onSurface;
                  IconData? statusIcon;

                  if (answered) {
                    if (isTarget) {
                      bg = AppColors.teal.withValues(
                        alpha: isDark ? 0.28 : 0.14,
                      );
                      border = AppColors.teal;
                      badgeBg = AppColors.teal;
                      badgeFg = Colors.white;
                      textColor = isDark
                          ? const Color(0xFFA6F2E6)
                          : const Color(0xFF06423B);
                      statusIcon = Icons.check_circle_rounded;
                    } else if (isPicked && !isTarget) {
                      bg = AppColors.coral.withValues(
                        alpha: isDark ? 0.26 : 0.14,
                      );
                      border = AppColors.coral;
                      badgeBg = AppColors.coral;
                      badgeFg = Colors.white;
                      textColor = isDark
                          ? const Color(0xFFFFDAD2)
                          : const Color(0xFF6E2012);
                      statusIcon = Icons.cancel_rounded;
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: bg,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: () => _selectAnswer(optIdx),
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: border,
                              width:
                                  answered && (isTarget || isPicked) ? 1.8 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: badgeBg,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Center(
                                  child: Text(
                                    _optionLabels[optIdx],
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: badgeFg,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  question.options[optIdx],
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                  ),
                                ),
                              ),
                              if (statusIcon != null)
                                Icon(
                                  statusIcon,
                                  color: isTarget
                                      ? AppColors.teal
                                      : AppColors.coral,
                                  size: 21,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),

                if (answered) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: (isCorrect ? AppColors.teal : AppColors.coral)
                          .withValues(alpha: isDark ? 0.18 : 0.10),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCorrect ? 'Correct answer!' : 'Not quite — review below:',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Color.lerp(
                                    isCorrect
                                        ? AppColors.teal
                                        : AppColors.coral,
                                    Colors.white,
                                    0.35,
                                  )
                                : (isCorrect
                                    ? AppColors.teal
                                    : AppColors.coral),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          question.explanation,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colors.onSurface,
                                fontSize: 13.5,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _nextQuestion,
                      icon: Icon(
                        _index + 1 >= _questions.length
                            ? Icons.emoji_events_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        _index + 1 >= _questions.length
                            ? 'See Final Score'
                            : 'Next Question',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScoreSummary(
    BuildContext context,
    SpeakoraStore store,
    ColorScheme colors,
    bool isDark,
  ) {
    final total = _questions.length;
    final wrong = total - _score;
    final percent = total == 0 ? 0 : ((_score / total) * 100).round();
    final xpEarned = _score * AppConstants.xpPerQuizCorrect;

    final title = percent >= 90
        ? 'Outstanding Score!'
        : percent >= 70
            ? 'Great Job!'
            : percent >= 50
                ? 'Good Progress!'
                : 'Keep Practicing!';
    final ringColor = percent >= 70
        ? AppColors.teal
        : (percent >= 50 ? AppColors.amber : AppColors.coral);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'FINAL SCORE · ${_topic.label.toUpperCase()}',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ProgressRing(
                  progress: _score / total,
                  size: 120,
                  strokeWidth: 10,
                  color: ringColor,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$percent%',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      Text(
                        '$_score / $total',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Best score recorded: ${store.mcqBestPercent}%  ·  +$xpEarned XP earned',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _ScoreMiniStat(
                        label: 'Correct',
                        value: '$_score',
                        color: AppColors.teal,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ScoreMiniStat(
                        label: 'Wrong',
                        value: '$wrong',
                        color: AppColors.coral,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ScoreMiniStat(
                        label: 'Best Streak',
                        value: '$_bestStreak',
                        color: AppColors.amber,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _restart,
                        icon: const Icon(Icons.replay_rounded),
                        label: const Text('Retake Quiz'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Done'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Answer Review Section
        Text(
          'Answer Review',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        ...List<Widget>.generate(_questions.length, (idx) {
          final q = _questions[idx];
          final userPick = _answers[idx];
          final correct = userPick == q.correctIndex;
          final badgeColor = correct ? AppColors.teal : AppColors.coral;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          correct
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          color: badgeColor,
                          size: 19,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${idx + 1}. ${q.prompt}',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Correct answer: ${q.options[q.correctIndex]}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFF66E2D0)
                            : AppColors.teal,
                      ),
                    ),
                    if (!correct && userPick != null)
                      Text(
                        'Your answer: ${q.options[userPick]}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? const Color(0xFFFFB4A1)
                              : AppColors.coral,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      q.explanation,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _ScoreMiniStat extends StatelessWidget {
  const _ScoreMiniStat({
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  final String label;
  final String value;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final fg = isDark ? Color.lerp(color, Colors.white, 0.36)! : color;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: fg,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
