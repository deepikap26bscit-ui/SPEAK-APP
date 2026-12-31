import 'package:material_ui/material_ui.dart';

import '../data/beginner_activities_data.dart';
import '../providers/speakora_store.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import 'alphabet_screen.dart';
import 'daily_sentences_screen.dart';
import 'speaking_practice_screen.dart';
import 'word_of_the_day_screen.dart';

class BeginnerActivitiesScreen extends StatefulWidget {
  const BeginnerActivitiesScreen({super.key});

  @override
  State<BeginnerActivitiesScreen> createState() =>
      _BeginnerActivitiesScreenState();
}

class _BeginnerActivitiesScreenState extends State<BeginnerActivitiesScreen> {
  int _selectedActivity = 0;

  @override
  void dispose() {
    SpeechService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final tabs = <({IconData icon, String label, String id})>[
      (icon: Icons.extension_rounded, label: 'Build', id: 'act_sentence'),
      (icon: Icons.sort_by_alpha_rounded, label: 'Vowels', id: 'act_vowels'),
      (icon: Icons.compare_arrows_rounded, label: 'Match', id: 'act_match'),
      (icon: Icons.checklist_rounded, label: 'Routine', id: 'act_routine'),
    ];
    final doneCount = tabs.where((t) => store.isActivityCompleted(t.id)).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beginner Activities'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Activity progress bar
                      Row(
                        children: [
                          Text(
                            'Guided Starter Progress',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const Spacer(),
                          Text(
                            '$doneCount / 4 completed',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: doneCount / 4.0,
                          minHeight: 7,
                          backgroundColor: colors.surfaceContainerHighest,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.teal,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Segmented Activity Selector
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: List<Widget>.generate(tabs.length, (idx) {
                            final selected = _selectedActivity == idx;
                            final completed =
                                store.isActivityCompleted(tabs[idx].id);
                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  SpeechService.stop();
                                  setState(() => _selectedActivity = idx);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 9),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? colors.surface
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: selected
                                        ? [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.06),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        completed
                                            ? Icons.check_circle_rounded
                                            : tabs[idx].icon,
                                        size: 18,
                                        color: completed
                                            ? AppColors.teal
                                            : (selected
                                                ? colors.primary
                                                : colors.onSurfaceVariant),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        tabs[idx].label,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: selected
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          color: selected
                                              ? colors.onSurface
                                              : colors.onSurfaceVariant,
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
                    child: switch (_selectedActivity) {
                      0 => const _SentenceBuilderActivity(
                          key: ValueKey('sentence_builder'),
                        ),
                      1 => const _VowelSorterActivity(
                          key: ValueKey('vowel_sorter'),
                        ),
                      2 => const _WordMatchActivity(
                          key: ValueKey('word_match'),
                        ),
                      _ => const _StarterRoutineActivity(
                          key: ValueKey('starter_routine'),
                        ),
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── 1. SENTENCE BUILDER ACTIVITY ────────────────────────────────────────────
class _SentenceBuilderActivity extends StatefulWidget {
  const _SentenceBuilderActivity({super.key});

  @override
  State<_SentenceBuilderActivity> createState() =>
      _SentenceBuilderActivityState();
}

class _SentenceBuilderActivityState extends State<_SentenceBuilderActivity> {
  int _index = 0;
  final List<int> _chosenOrder = <int>[];
  bool? _isCorrect;
  bool _showHint = false;
  bool _finished = false;
  int _solved = 0;

  SentenceBuildPuzzle get _puzzle => sentenceBuildPuzzles[_index];

  void _pickWord(int poolIndex) {
    if (_isCorrect == true || _chosenOrder.contains(poolIndex)) return;
    setState(() {
      _chosenOrder.add(poolIndex);
      _isCorrect = null;
    });
  }

  void _removeWord(int poolIndex) {
    if (_isCorrect == true) return;
    setState(() {
      _chosenOrder.remove(poolIndex);
      _isCorrect = null;
    });
  }

  void _clearSelection() {
    setState(() {
      _chosenOrder.clear();
      _isCorrect = null;
    });
  }

  void _checkAnswer() {
    if (_chosenOrder.length != _puzzle.shuffledWords.length) return;
    final built =
        _chosenOrder.map((i) => _puzzle.shuffledWords[i]).join(' ');
    final correct = built == _puzzle.fullSentence;
    setState(() {
      _isCorrect = correct;
      if (correct) _solved++;
    });
    if (correct) {
      SpeechService.speak(_puzzle.fullSentence, rate: 0.85);
    }
  }

  void _nextPuzzle() {
    if (_index + 1 >= sentenceBuildPuzzles.length) {
      SpeakoraScope.of(context).markActivityCompleted('act_sentence');
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _chosenOrder.clear();
      _isCorrect = null;
      _showHint = false;
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _chosenOrder.clear();
      _isCorrect = null;
      _showHint = false;
      _finished = false;
      _solved = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_finished) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _ActivityDoneCard(
            title: 'Sentence Builder Complete!',
            subtitle:
                'You built all ${sentenceBuildPuzzles.length} beginner English sentences.',
            scoreText: '$_solved / ${sentenceBuildPuzzles.length}',
            onReplay: _restart,
          ),
        ],
      );
    }

    final puzzle = _puzzle;
    final allPlaced = _chosenOrder.length == puzzle.shuffledWords.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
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
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'PUZZLE ${_index + 1}/${sentenceBuildPuzzles.length}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton.filledTonal(
                      tooltip: 'Listen to sentence',
                      onPressed: () =>
                          SpeechService.speak(puzzle.fullSentence, rate: 0.8),
                      icon: const Icon(Icons.volume_up_rounded, size: 19),
                    ),
                    const SizedBox(width: 6),
                    TextButton.icon(
                      onPressed: () => setState(() => _showHint = !_showHint),
                      icon: const Icon(Icons.lightbulb_outline_rounded, size: 17),
                      label: const Text('Hint'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Tap words in order to:',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  puzzle.goal,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (_showHint) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                          AppColors.amber.withValues(alpha: isDark ? 0.2 : 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Hint: ${puzzle.hint}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                // Answer slot box
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 68),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _isCorrect == true
                        ? AppColors.teal.withValues(alpha: isDark ? 0.2 : 0.1)
                        : (_isCorrect == false
                            ? AppColors.coral
                                .withValues(alpha: isDark ? 0.2 : 0.1)
                            : colors.surfaceContainerHighest
                                .withValues(alpha: 0.6)),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _isCorrect == true
                          ? AppColors.teal
                          : (_isCorrect == false
                              ? AppColors.coral
                              : colors.outlineVariant),
                      width: _isCorrect != null ? 1.6 : 1,
                    ),
                  ),
                  child: _chosenOrder.isEmpty
                      ? Center(
                          child: Text(
                            'Your sentence appears here...',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _chosenOrder.map((poolIdx) {
                            return ActionChip(
                              label: Text(
                                puzzle.shuffledWords[poolIdx],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onPressed: () => _removeWord(poolIdx),
                            );
                          }).toList(),
                        ),
                ),
                const SizedBox(height: 16),

                // Word Bank
                Text(
                  'Word Bank',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List<Widget>.generate(
                    puzzle.shuffledWords.length,
                    (poolIdx) {
                      final used = _chosenOrder.contains(poolIdx);
                      return FilledButton.tonal(
                        onPressed: used ? null : () => _pickWord(poolIdx),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        child: Text(puzzle.shuffledWords[poolIdx]),
                      );
                    },
                  ),
                ),

                if (_isCorrect != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    _isCorrect!
                        ? 'Correct! "${puzzle.fullSentence}"'
                        : 'Almost! Tap a placed word to remove it or press Clear.',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _isCorrect! ? AppColors.teal : AppColors.coral,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: _chosenOrder.isEmpty ? null : _clearSelection,
                      child: const Text('Clear'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _isCorrect == true
                          ? FilledButton.icon(
                              onPressed: _nextPuzzle,
                              icon: const Icon(Icons.arrow_forward_rounded),
                              label: Text(
                                _index + 1 >= sentenceBuildPuzzles.length
                                    ? 'Finish Activity'
                                    : 'Next Sentence',
                              ),
                            )
                          : FilledButton.icon(
                              onPressed: allPlaced ? _checkAnswer : null,
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Check Answer'),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── 2. VOWEL VS CONSONANT SORTER ────────────────────────────────────────────
class _VowelSorterActivity extends StatefulWidget {
  const _VowelSorterActivity({super.key});

  @override
  State<_VowelSorterActivity> createState() => _VowelSorterActivityState();
}

class _VowelSorterActivityState extends State<_VowelSorterActivity> {
  int _index = 0;
  int _score = 0;
  bool? _pickedVowel;
  bool _finished = false;

  LetterSortRound get _round => letterSortRounds[_index];

  void _choose(bool isVowel) {
    if (_pickedVowel != null) return;
    setState(() {
      _pickedVowel = isVowel;
      if (isVowel == _round.isVowel) _score++;
    });
    SpeechService.speak(_round.letter, rate: 0.78);
  }

  void _next() {
    if (_index + 1 >= letterSortRounds.length) {
      SpeakoraScope.of(context).markActivityCompleted('act_vowels');
      setState(() => _finished = true);
    } else {
      setState(() {
        _index++;
        _pickedVowel = null;
      });
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _pickedVowel = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_finished) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _ActivityDoneCard(
            title: 'Vowel Sorter Complete!',
            subtitle: 'Remember the 5 English vowels: A, E, I, O, U.',
            scoreText: '$_score / ${letterSortRounds.length}',
            onReplay: _restart,
          ),
        ],
      );
    }

    final round = _round;
    final answered = _pickedVowel != null;
    final correct = _pickedVowel == round.isVowel;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      'Letter ${_index + 1} of ${letterSortRounds.length}',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const Spacer(),
                    Text(
                      'Score: $_score',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.indigo,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      colors: [AppColors.indigo, AppColors.teal],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      round.letter,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 56,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () =>
                      SpeechService.speak(round.letter, rate: 0.78),
                  icon: const Icon(Icons.volume_up_rounded, size: 19),
                  label: Text('Hear "${round.letter}"'),
                ),
                const SizedBox(height: 6),
                Text(
                  'Is "${round.letter}" a Vowel or a Consonant?',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: answered ? null : () => _choose(true),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.indigo,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Vowel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: answered ? null : () => _choose(false),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.coral,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Consonant'),
                      ),
                    ),
                  ],
                ),
                if (answered) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: (correct ? AppColors.teal : AppColors.coral)
                          .withValues(alpha: isDark ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${correct ? 'Correct!' : 'Good try!'} ${round.tip}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: correct ? AppColors.teal : AppColors.coral,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _next,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        _index + 1 >= letterSortRounds.length
                            ? 'Finish Activity'
                            : 'Next Letter',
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

// ── 3. MATCH WORD TO MEANING ────────────────────────────────────────────────
class _WordMatchActivity extends StatefulWidget {
  const _WordMatchActivity({super.key});

  @override
  State<_WordMatchActivity> createState() => _WordMatchActivityState();
}

class _WordMatchActivityState extends State<_WordMatchActivity> {
  int _index = 0;
  int _score = 0;
  int? _picked;
  bool _finished = false;

  BeginnerWordMatch get _item => beginnerWordMatches[_index];

  void _pick(int idx) {
    if (_picked != null) return;
    setState(() {
      _picked = idx;
      if (idx == _item.correctIndex) _score++;
    });
  }

  void _next() {
    if (_index + 1 >= beginnerWordMatches.length) {
      SpeakoraScope.of(context).markActivityCompleted('act_match');
      setState(() => _finished = true);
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
      _score = 0;
      _picked = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_finished) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _ActivityDoneCard(
            title: 'Word Match Complete!',
            subtitle: 'You matched beginner English words to their meanings.',
            scoreText: '$_score / ${beginnerWordMatches.length}',
            onReplay: _restart,
          ),
        ],
      );
    }

    final item = _item;
    final answered = _picked != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Word ${_index + 1} of ${beginnerWordMatches.length}',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const Spacer(),
                    FilledButton.tonalIcon(
                      onPressed: () => SpeechService.speak(item.word, rate: 0.8),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                      ),
                      icon: const Icon(Icons.volume_up_rounded, size: 17),
                      label: const Text('Hear Word'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  item.word,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                Text(
                  item.pronunciation,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.violet,
                  ),
                ),
                const SizedBox(height: 14),
                ...List<Widget>.generate(item.options.length, (optIdx) {
                  final isTarget = optIdx == item.correctIndex;
                  final isPicked = optIdx == _picked;
                  Color bg = colors.surfaceContainerHighest
                      .withValues(alpha: isDark ? 0.5 : 0.6);
                  Color border = colors.outlineVariant;
                  if (answered) {
                    if (isTarget) {
                      bg = AppColors.teal.withValues(alpha: isDark ? 0.28 : 0.14);
                      border = AppColors.teal;
                    } else if (isPicked && !isTarget) {
                      bg = AppColors.coral
                          .withValues(alpha: isDark ? 0.26 : 0.14);
                      border = AppColors.coral;
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: InkWell(
                      onTap: () => _pick(optIdx),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: border,
                            width: answered && (isTarget || isPicked) ? 1.6 : 1,
                          ),
                        ),
                        child: Text(
                          item.options[optIdx],
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),
                  );
                }),
                if (answered) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Example: "${item.example}"',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _next,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        _index + 1 >= beginnerWordMatches.length
                            ? 'Finish Activity'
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

// ── 4. 3-MINUTE GUIDED BEGINNER ROUTINE ─────────────────────────────────────
class _StarterRoutineActivity extends StatefulWidget {
  const _StarterRoutineActivity({super.key});

  @override
  State<_StarterRoutineActivity> createState() => _StarterRoutineActivityState();
}

class _StarterRoutineActivityState extends State<_StarterRoutineActivity> {
  final Set<int> _checked = <int>{};

  void _toggleStep(int index) {
    setState(() {
      if (_checked.contains(index)) {
        _checked.remove(index);
      } else {
        _checked.add(index);
      }
    });
    if (_checked.length == 4) {
      SpeakoraScope.of(context).markActivityCompleted('act_routine');
    }
  }

  void _open(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = <({
      String title,
      String subtitle,
      String buttonLabel,
      IconData icon,
      Color color,
      VoidCallback onOpen,
    })>[
      (
        title: 'Step 1 · Learn 3 Letters',
        subtitle: 'Tap the speaker button for A, B, and C.',
        buttonLabel: 'Open A–Z Audio',
        icon: Icons.sort_by_alpha_rounded,
        color: AppColors.teal,
        onOpen: () => _open(const AlphabetScreen()),
      ),
      (
        title: 'Step 2 · Today’s Word',
        subtitle: 'Listen slowly and read today’s example aloud.',
        buttonLabel: 'Word of the Day',
        icon: Icons.auto_awesome_rounded,
        color: AppColors.amber,
        onOpen: () => _open(const WordOfTheDayScreen()),
      ),
      (
        title: 'Step 3 · Daily Phrases',
        subtitle: 'Practice two polite everyday sentences with audio.',
        buttonLabel: 'Daily Sentences',
        icon: Icons.chat_bubble_rounded,
        color: AppColors.indigo,
        onOpen: () => _open(const DailySentencesScreen()),
      ),
      (
        title: 'Step 4 · Speak Aloud',
        subtitle: 'Read one simple sentence into your microphone.',
        buttonLabel: 'Speaking Mic',
        icon: Icons.mic_rounded,
        color: AppColors.violet,
        onOpen: () => _open(const SpeakingPracticeScreen()),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        if (_checked.length == 4)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              color: AppColors.teal.withValues(alpha: 0.14),
              child: const ListTile(
                leading: Icon(Icons.emoji_events_rounded, color: AppColors.teal),
                title: Text(
                  'Starter Routine Complete!',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text('Awesome job finishing all 4 guided steps.'),
              ),
            ),
          ),
        ...List<Widget>.generate(steps.length, (idx) {
          final step = steps[idx];
          final done = _checked.contains(idx);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: done,
                          onChanged: (_) => _toggleStep(idx),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                step.subtitle,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: step.onOpen,
                        icon: Icon(step.icon, size: 18, color: step.color),
                        label: Text(step.buttonLabel),
                      ),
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

class _ActivityDoneCard extends StatelessWidget {
  const _ActivityDoneCard({
    required this.title,
    required this.subtitle,
    required this.scoreText,
    required this.onReplay,
  });

  final String title;
  final String subtitle;
  final String scoreText;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 32,
              backgroundColor: AppColors.teal,
              foregroundColor: Colors.white,
              child: Icon(Icons.emoji_events_rounded, size: 32),
            ),
            const SizedBox(height: 14),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Text(
              scoreText,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onReplay,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Play Again'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
