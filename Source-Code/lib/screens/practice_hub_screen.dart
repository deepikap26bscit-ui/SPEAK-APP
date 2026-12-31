import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/practice_resources.dart';
import '../models/practice_resource.dart';
import '../models/session_log.dart';
import '../providers/speakora_store.dart';
import '../theme/app_theme.dart';
import '../widgets/add_resource_sheet.dart';
import '../widgets/resource_card.dart';
import '../widgets/waveform_painter.dart';

class PracticeHubScreen extends StatefulWidget {
  const PracticeHubScreen({
    super.key,
    required this.onOpenResource,
    this.initialSubTab = 0,
    this.subTabRevision = 0,
  });

  final ValueChanged<PracticeResource> onOpenResource;
  final int initialSubTab;
  final int subTabRevision;

  @override
  State<PracticeHubScreen> createState() => _PracticeHubScreenState();
}

class _PracticeHubScreenState extends State<PracticeHubScreen> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialSubTab.clamp(0, 3);
  }

  @override
  void didUpdateWidget(covariant PracticeHubScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.subTabRevision != oldWidget.subTabRevision) {
      setState(() => _selectedTab = widget.initialSubTab.clamp(0, 3));
    }
  }

  @override
  Widget build(BuildContext context) {
    const labels = <String>['Pairs', 'Quiz', 'Twisters', 'Saved'];
    const icons = <IconData>[
      Icons.compare_arrows_rounded,
      Icons.quiz_rounded,
      Icons.speed_rounded,
      Icons.bookmark_rounded,
    ];

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Practice Studio',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Interactive drills for clarity, stress, and pacing.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: List<Widget>.generate(labels.length, (index) {
                      final selected = _selectedTab == index;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTab = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Theme.of(context).colorScheme.surface
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: selected
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.06),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  icons[index],
                                  size: 18,
                                  color: selected
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  labels[index],
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: selected
                                        ? Theme.of(context).colorScheme.onSurface
                                        : Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: switch (_selectedTab) {
                0 => _MinimalPairsTab(
                    key: const ValueKey('pairs'),
                    onOpenResource: widget.onOpenResource,
                  ),
                1 => const _StressQuizTab(key: ValueKey('quiz')),
                2 => _TwisterPacerTab(
                    key: const ValueKey('twisters'),
                    onOpenResource: widget.onOpenResource,
                  ),
                _ => _SavedDrillsTab(
                    key: const ValueKey('saved'),
                    onOpenResource: widget.onOpenResource,
                  ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── 1. MINIMAL PAIRS ────────────────────────────────────────────────────────
class _MinimalPairsTab extends StatefulWidget {
  const _MinimalPairsTab({super.key, required this.onOpenResource});

  final ValueChanged<PracticeResource> onOpenResource;

  @override
  State<_MinimalPairsTab> createState() => _MinimalPairsTabState();
}

class _MinimalPairsTabState extends State<_MinimalPairsTab> {
  final Map<int, int> _focusedSide = <int, int>{};

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      itemCount: minimalPairSets.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final pair = minimalPairSets[index];
        final side = _focusedSide[index] ?? 0;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      pair.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    Text(
                      'Tap to compare',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _PairTile(
                        word: pair.leftWord,
                        ipa: pair.leftIpa,
                        active: side == 0,
                        color: AppColors.indigo,
                        isDark: isDark,
                        onTap: () => setState(() => _focusedSide[index] = 0),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        'vs',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                    Expanded(
                      child: _PairTile(
                        word: pair.rightWord,
                        ipa: pair.rightIpa,
                        active: side == 1,
                        color: AppColors.teal,
                        isDark: isDark,
                        onTap: () => setState(() => _focusedSide[index] = 1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pair.contrastTip,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              color: colors.onSurface,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '"${pair.examplePairSentence}"',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      final resource = store.resourceById(pair.resourceId);
                      if (resource != null) {
                        widget.onOpenResource(resource);
                      }
                    },
                    icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                    label: const Text('Open Full Drill'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PairTile extends StatelessWidget {
  const _PairTile({
    required this.word,
    required this.ipa,
    required this.active,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  final String word;
  final String ipa;
  final bool active;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = active
        ? color.withValues(alpha: isDark ? 0.28 : 0.12)
        : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4);
    final border = active
        ? color
        : Theme.of(context).colorScheme.outlineVariant;
    final accent = isDark ? Color.lerp(color, Colors.white, 0.36)! : color;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: active ? 1.6 : 1),
        ),
        child: Column(
          children: [
            Text(
              word,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: active ? accent : null,
                  ),
            ),
            const SizedBox(height: 3),
            Text(
              ipa,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: active
                    ? accent
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 2. STRESS QUIZ ──────────────────────────────────────────────────────────
class _StressQuizTab extends StatefulWidget {
  const _StressQuizTab({super.key});

  @override
  State<_StressQuizTab> createState() => _StressQuizTabState();
}

class _StressQuizTabState extends State<_StressQuizTab> {
  int _index = 0;
  int? _picked;
  int _score = 0;
  bool _finished = false;
  bool _recorded = false;

  void _pickSyllable(int syllableIndex, StressQuizQuestion question) {
    if (_picked != null) return;
    setState(() {
      _picked = syllableIndex;
      if (syllableIndex == question.stressedIndex) {
        _score++;
      }
    });
  }

  void _next(BuildContext context) {
    if (_index + 1 >= stressQuizQuestions.length) {
      setState(() => _finished = true);
      if (!_recorded) {
        _recorded = true;
        SpeakoraScope.of(context).recordQuizResult(_score);
      }
    } else {
      setState(() {
        _index++;
        _picked = null;
      });
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _picked = null;
      _score = 0;
      _finished = false;
      _recorded = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_finished) {
      final total = stressQuizQuestions.length;
      final ratio = _score / total;
      final message = ratio >= 0.85
          ? 'Outstanding rhythm!'
          : ratio >= 0.5
              ? 'Strong progress — keep listening for stress peaks.'
              : 'Good warm-up! Review Suffix Stress Shifts in Library.';

      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  ProgressRing(
                    progress: ratio,
                    size: 98,
                    strokeWidth: 8,
                    color: ratio >= 0.5 ? AppColors.teal : AppColors.amber,
                    child: Text(
                      '$_score/$total',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Quiz Complete',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Best score: ${store.quizBestScore}/$total  ·  +${_score * 15} XP',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _restart,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Play Again'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final question = stressQuizQuestions[_index];
    final answered = _picked != null;
    final isCorrect = _picked == question.stressedIndex;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        Row(
          children: [
            Text(
              'Question ${_index + 1} of ${stressQuizQuestions.length}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const Spacer(),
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
            value: (_index + (answered ? 1 : 0)) / stressQuizQuestions.length,
            minHeight: 7,
            backgroundColor: colors.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tap the primary stressed syllable',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  question.word,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  answered ? question.ipa : question.hint,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: answered ? colors.primary : null,
                        fontWeight: answered ? FontWeight.w700 : null,
                      ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: List<Widget>.generate(
                    question.syllables.length,
                    (sIndex) {
                      final syllable = question.syllables[sIndex];
                      final isTarget = sIndex == question.stressedIndex;
                      final isPicked = sIndex == _picked;

                      Color bg = colors.surfaceContainerHighest;
                      Color fg = colors.onSurface;
                      Color border = colors.outlineVariant;

                      if (answered) {
                        if (isTarget) {
                          bg = AppColors.teal.withValues(
                            alpha: isDark ? 0.30 : 0.16,
                          );
                          fg = isDark
                              ? Color.lerp(AppColors.teal, Colors.white, 0.38)!
                              : AppColors.teal;
                          border = AppColors.teal;
                        } else if (isPicked && !isTarget) {
                          bg = AppColors.coral.withValues(
                            alpha: isDark ? 0.28 : 0.14,
                          );
                          fg = isDark
                              ? Color.lerp(AppColors.coral, Colors.white, 0.36)!
                              : AppColors.coral;
                          border = AppColors.coral;
                        }
                      }

                      return InkWell(
                        onTap: () => _pickSyllable(sIndex, question),
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: border,
                              width: answered && (isTarget || isPicked) ? 1.8 : 1,
                            ),
                          ),
                          child: Text(
                            answered && isTarget
                                ? syllable.toUpperCase()
                                : syllable,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: fg,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (answered) ...[
                  const SizedBox(height: 18),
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
                        Row(
                          children: [
                            Icon(
                              isCorrect
                                  ? Icons.check_circle_rounded
                                  : Icons.info_rounded,
                              size: 18,
                              color: isCorrect ? AppColors.teal : AppColors.coral,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isCorrect
                                  ? 'Spot on!'
                                  : 'Check the highlighted beat',
                              style: TextStyle(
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
                          ],
                        ),
                        const SizedBox(height: 6),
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
                      onPressed: () => _next(context),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        _index + 1 >= stressQuizQuestions.length
                            ? 'See Results'
                            : 'Next Word',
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
}

// ── 3. TONGUE TWISTER PACER ─────────────────────────────────────────────────
class _TwisterPacerTab extends StatefulWidget {
  const _TwisterPacerTab({super.key, required this.onOpenResource});

  final ValueChanged<PracticeResource> onOpenResource;

  @override
  State<_TwisterPacerTab> createState() => _TwisterPacerTabState();
}

class _TwisterPacerTabState extends State<_TwisterPacerTab> {
  int _presetIndex = 0;
  int _speedIndex = 1; // 0 = Slow, 1 = Natural, 2 = Brisk
  int _activeWord = -1;
  int _rounds = 0;
  bool _running = false;
  Timer? _timer;

  static const _speeds = <({String label, int ms})>[
    (label: 'Slow 0.7×', ms: 650),
    (label: 'Natural 1.0×', ms: 430),
    (label: 'Brisk 1.3×', ms: 290),
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<String> get _words => twisterPresets[_presetIndex].text.split(' ');

  void _togglePlay() {
    if (_running) {
      _pause();
    } else {
      _start();
    }
  }

  void _start() {
    _timer?.cancel();
    setState(() {
      _running = true;
      if (_activeWord < 0 || _activeWord >= _words.length) {
        _activeWord = 0;
      }
    });
    final interval = Duration(milliseconds: _speeds[_speedIndex].ms);
    _timer = Timer.periodic(interval, (_) {
      if (!mounted) return;
      setState(() {
        if (_activeWord + 1 >= _words.length) {
          _activeWord = 0;
          _rounds++;
        } else {
          _activeWord++;
        }
      });
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _activeWord = -1;
      _rounds = 0;
    });
  }

  void _selectPreset(int idx) {
    _timer?.cancel();
    setState(() {
      _presetIndex = idx;
      _running = false;
      _activeWord = -1;
      _rounds = 0;
    });
  }

  void _selectSpeed(int idx) {
    final wasRunning = _running;
    _timer?.cancel();
    setState(() => _speedIndex = idx);
    if (wasRunning) {
      _start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final preset = twisterPresets[_presetIndex];
    final colors = Theme.of(context).colorScheme;
    final words = _words;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        // Preset switcher
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: twisterPresets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = twisterPresets[index];
              return ChoiceChip(
                label: Text(item.title),
                selected: _presetIndex == index,
                onSelected: (_) => _selectPreset(index),
                showCheckmark: false,
              );
            },
          ),
        ),
        const SizedBox(height: 14),

        // Teleprompter card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF4C1D95),
                Color(0xFF9D174D),
              ],
            ),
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
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      preset.focusBadge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Rounds: $_rounds',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: List<Widget>.generate(words.length, (idx) {
                  final active = idx == _activeWord;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      words[idx],
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: active ? const Color(0xFF4C1D95) : Colors.white,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              Center(
                child: AnimatedWaveform(
                  active: _running,
                  barCount: 18,
                  height: 32,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _togglePlay,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF4C1D95),
                      ),
                      icon: Icon(
                        _running
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(_running ? 'Pause Pacer' : 'Start Pacer'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    onPressed: _reset,
                    tooltip: 'Reset',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Tempo selector
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Guided Tempo',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Visual beat pacing — speak each highlighted word clearly aloud.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List<Widget>.generate(_speeds.length, (idx) {
                    return ChoiceChip(
                      label: Text(_speeds[idx].label),
                      selected: _speedIndex == idx,
                      onSelected: (_) => _selectSpeed(idx),
                      showCheckmark: false,
                    );
                  }),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.tips_and_updates_rounded,
                        size: 18,
                        color: AppColors.amber,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          preset.tip,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 13,
                                color: colors.onSurface,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      final resource = store.resourceById(preset.resourceId);
                      if (resource != null) {
                        widget.onOpenResource(resource);
                      }
                    },
                    icon: const Icon(Icons.menu_book_rounded, size: 17),
                    label: const Text('Open Full Guide'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── 4. SAVED DRILLS ─────────────────────────────────────────────────────────
class _SavedDrillsTab extends StatelessWidget {
  const _SavedDrillsTab({super.key, required this.onOpenResource});

  final ValueChanged<PracticeResource> onOpenResource;

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final saved = store.bookmarkedResources;
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        Row(
          children: [
            Text(
              'Bookmarked (${saved.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => showAddResourceSheet(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Custom'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (saved.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
              child: Column(
                children: [
                  Icon(
                    Icons.bookmark_border_rounded,
                    size: 42,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No saved drills yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Bookmark any pronunciation resource from the Library or create your own custom card.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => showAddResourceSheet(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Create Custom Card'),
                  ),
                ],
              ),
            ),
          )
        else
          ...saved.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ResourceCard(
                resource: item,
                onTap: () => onOpenResource(item),
              ),
            ),
          ),
      ],
    );
  }
}
