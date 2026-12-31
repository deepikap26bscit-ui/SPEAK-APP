import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/grammar_data.dart';
import '../providers/speakora_store.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';

class GrammarScreen extends StatefulWidget {
  const GrammarScreen({super.key});

  @override
  State<GrammarScreen> createState() => _GrammarScreenState();
}

class _GrammarScreenState extends State<GrammarScreen> {
  final _searchCtrl = TextEditingController();
  GrammarCategory? _selectedCategory;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<GrammarLesson> _filtered() {
    final query = _searchCtrl.text.trim().toLowerCase();
    return grammarLessons.where((lesson) {
      if (_selectedCategory != null && lesson.category != _selectedCategory) {
        return false;
      }
      if (query.isNotEmpty) {
        final hay = <String>[
          lesson.title,
          lesson.formulaBadge,
          lesson.summary,
          lesson.explanation,
          lesson.category.label,
          ...lesson.rules,
          ...lesson.examples.map((e) => e.correct),
        ].join(' ').toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();
  }

  void _openLesson(int globalIndex) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GrammarLessonScreen(initialIndex: globalIndex),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final doneCount = store.completedGrammarCount;
    final total = grammarLessons.length;
    final filtered = _filtered();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Basic English Grammar'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final horizontalPad = width >= 600 ? 28.0 : 16.0;
            final twoColumns = width >= 720;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    8,
                    horizontalPad,
                    32,
                  ),
                  children: [
                    // Progress Header Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF1E3A5F),
                            AppColors.indigo,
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
                                child: const Text(
                                  'SIMPLE EXPLANATIONS & EXAMPLES',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '$doneCount/$total',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Master Everyday Grammar',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Clear rules, real-life examples with audio, and quick practice checks.',
                            style: TextStyle(
                              color: Color(0xFFE5E3FF),
                              fontSize: 13.5,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: (doneCount / total).clamp(0.0, 1.0),
                              minHeight: 7,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.2),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFFFFD3C4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Search Bar
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText:
                            'Search grammar topics (e.g., tense, articles, plural)...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchCtrl.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close_rounded),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Category Filter Chips
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('All ($total)'),
                              selected: _selectedCategory == null,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = null),
                              showCheckmark: false,
                            ),
                          ),
                          ...GrammarCategory.values.map((cat) {
                            final selected = _selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                avatar: Icon(
                                  cat.icon,
                                  size: 15,
                                  color:
                                      selected ? Colors.white : cat.accentColor,
                                ),
                                label: Text(cat.label),
                                selected: selected,
                                onSelected: (_) => setState(
                                  () => _selectedCategory =
                                      selected ? null : cat,
                                ),
                                showCheckmark: false,
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (filtered.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 34,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.menu_book_rounded,
                                size: 42,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No matching grammar lessons',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              TextButton(
                                onPressed: () => setState(() {
                                  _searchCtrl.clear();
                                  _selectedCategory = null;
                                }),
                                child: const Text('Show all lessons'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (twoColumns)
                      _buildTwoColumn(filtered, store, isDark)
                    else
                      ...filtered.map((lesson) {
                        final globalIdx = grammarLessons
                            .indexWhere((l) => l.id == lesson.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 11),
                          child: _GrammarLessonCard(
                            lesson: lesson,
                            completed: store.isGrammarCompleted(lesson.id),
                            isDark: isDark,
                            onTap: () => _openLesson(globalIdx),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTwoColumn(
    List<GrammarLesson> items,
    SpeakoraStore store,
    bool isDark,
  ) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      final left = items[i];
      final right = i + 1 < items.length ? items[i + 1] : null;
      final leftIdx = grammarLessons.indexWhere((l) => l.id == left.id);
      final rightIdx = right == null
          ? -1
          : grammarLessons.indexWhere((l) => l.id == right.id);
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _GrammarLessonCard(
                  lesson: left,
                  completed: store.isGrammarCompleted(left.id),
                  isDark: isDark,
                  onTap: () => _openLesson(leftIdx),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: right == null
                    ? const SizedBox.shrink()
                    : _GrammarLessonCard(
                        lesson: right,
                        completed: store.isGrammarCompleted(right.id),
                        isDark: isDark,
                        onTap: () => _openLesson(rightIdx),
                      ),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _GrammarLessonCard extends StatelessWidget {
  const _GrammarLessonCard({
    required this.lesson,
    required this.completed,
    required this.isDark,
    required this.onTap,
  });

  final GrammarLesson lesson;
  final bool completed;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = lesson.accentColor;
    final fg = isDark ? Color.lerp(accent, Colors.white, 0.36)! : accent;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: completed
              ? AppColors.teal.withValues(alpha: 0.55)
              : colors.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      lesson.formulaBadge,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (completed)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 19,
                      color: isDark ? const Color(0xFF3CCAB6) : AppColors.teal,
                    )
                  else
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                lesson.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                lesson.summary,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 13.5,
                    ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(lesson.category.icon, size: 14, color: fg),
                  const SizedBox(width: 5),
                  Text(
                    lesson.category.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${lesson.examples.length} examples',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GrammarLessonScreen extends StatefulWidget {
  const GrammarLessonScreen({super.key, required this.initialIndex});

  final int initialIndex;

  @override
  State<GrammarLessonScreen> createState() => _GrammarLessonScreenState();
}

class _GrammarLessonScreenState extends State<GrammarLessonScreen> {
  late int _index;
  int? _pickedOption;
  int? _speakingExampleIndex;
  Timer? _pulseTimer;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, grammarLessons.length - 1);
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    SpeechService.stop();
    super.dispose();
  }

  GrammarLesson get _lesson => grammarLessons[_index];

  Future<void> _speakExample(int exampleIdx, String text) async {
    _pulseTimer?.cancel();
    setState(() => _speakingExampleIndex = exampleIdx);
    await SpeechService.speak(text, rate: 0.85);
    _pulseTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted && _speakingExampleIndex == exampleIdx) {
        setState(() => _speakingExampleIndex = null);
      }
    });
  }

  void _answerQuickCheck(int optionIdx) {
    if (_pickedOption != null) return;
    setState(() => _pickedOption = optionIdx);
    if (optionIdx == _lesson.quickCheck.correctIndex) {
      SpeakoraScope.of(context).markGrammarCompleted(_lesson.id);
    }
  }

  void _goToNext() {
    if (_index + 1 < grammarLessons.length) {
      setState(() {
        _index++;
        _pickedOption = null;
        _speakingExampleIndex = null;
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lesson = _lesson;
    final accent = lesson.accentColor;
    final deep = Color.lerp(accent, const Color(0xFF171625), 0.36)!;
    final completed = store.isGrammarCompleted(lesson.id);
    final check = lesson.quickCheck;
    final answered = _pickedOption != null;
    final isCorrect = _pickedOption == check.correctIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text('Lesson ${_index + 1} of ${grammarLessons.length}'),
        actions: [
          IconButton(
            tooltip: completed ? 'Completed' : 'Mark complete',
            onPressed: () => store.toggleGrammarCompleted(lesson.id),
            icon: Icon(
              completed
                  ? Icons.check_circle_rounded
                  : Icons.check_circle_outline_rounded,
              color: completed
                  ? (isDark ? const Color(0xFF3CCAB6) : AppColors.teal)
                  : null,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
              children: [
                // Header card
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [deep, accent],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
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
                              lesson.category.label.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              lesson.formulaBadge,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        lesson.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        lesson.summary,
                        style: const TextStyle(
                          color: Color(0xECFFFFFF),
                          fontSize: 14.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Simple Explanation
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.lightbulb_rounded,
                                color: AppColors.amber, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Simple Explanation',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          lesson.explanation,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Key Rules
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Easy Rules to Remember',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        ...List<Widget>.generate(lesson.rules.length, (i) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: i == lesson.rules.length - 1 ? 0 : 10,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(
                                      alpha: isDark ? 0.25 : 0.14,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${i + 1}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? Color.lerp(
                                                accent,
                                                Colors.white,
                                                0.35,
                                              )
                                            : accent,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    lesson.rules[i],
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: colors.onSurface,
                                          fontSize: 14,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Clear Examples with audio
                Text(
                  'Examples',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                ...List<Widget>.generate(lesson.examples.length, (i) {
                  final ex = lesson.examples[i];
                  final speaking = _speakingExampleIndex == i;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: AppColors.teal,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    ex.correct,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                IconButton.filledTonal(
                                  tooltip: 'Listen to example',
                                  onPressed: () => _speakExample(i, ex.correct),
                                  style: IconButton.styleFrom(
                                    backgroundColor: speaking
                                        ? accent
                                        : colors.primaryContainer,
                                    foregroundColor: speaking
                                        ? Colors.white
                                        : colors.onPrimaryContainer,
                                    minimumSize: const Size(34, 34),
                                    padding: EdgeInsets.zero,
                                  ),
                                  icon: Icon(
                                    speaking
                                        ? Icons.graphic_eq_rounded
                                        : Icons.volume_up_rounded,
                                    size: 17,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              ex.note,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            if (ex.avoid != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.coral.withValues(
                                    alpha: isDark ? 0.18 : 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Avoid: "${ex.avoid}"',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? const Color(0xFFFFB4A1)
                                        : const Color(0xFF9C2E1B),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),

                // Interactive Quick Check
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick Practice Check',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          check.question,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List<Widget>.generate(
                            check.options.length,
                            (optIdx) {
                              final isTarget = optIdx == check.correctIndex;
                              final isPicked = optIdx == _pickedOption;
                              Color bg = colors.surfaceContainerHighest;
                              Color fg = colors.onSurface;
                              if (answered) {
                                if (isTarget) {
                                  bg = AppColors.teal.withValues(
                                    alpha: isDark ? 0.3 : 0.16,
                                  );
                                  fg = isDark
                                      ? const Color(0xFF66E2D0)
                                      : AppColors.teal;
                                } else if (isPicked && !isTarget) {
                                  bg = AppColors.coral.withValues(
                                    alpha: isDark ? 0.3 : 0.16,
                                  );
                                  fg = isDark
                                      ? const Color(0xFFFFB4A1)
                                      : AppColors.coral;
                                }
                              }

                              return InkWell(
                                onTap: () => _answerQuickCheck(optIdx),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: answered && isTarget
                                          ? AppColors.teal
                                          : (answered && isPicked
                                              ? AppColors.coral
                                              : colors.outlineVariant),
                                    ),
                                  ),
                                  child: Text(
                                    check.options[optIdx],
                                    style: TextStyle(
                                      fontSize: 14,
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
                          const SizedBox(height: 12),
                          Text(
                            isCorrect
                                ? 'Correct! ${check.explanation}'
                                : 'Good try! ${check.explanation}',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: isCorrect
                                  ? (isDark
                                      ? const Color(0xFF66E2D0)
                                      : AppColors.teal)
                                  : (isDark
                                      ? const Color(0xFFFFB4A1)
                                      : AppColors.coral),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => store.toggleGrammarCompleted(lesson.id),
                        icon: Icon(
                          completed
                              ? Icons.check_circle_rounded
                              : Icons.check_rounded,
                          size: 18,
                        ),
                        label: Text(
                          completed ? 'Completed' : 'Mark Complete',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _goToNext,
                        icon: Icon(
                          _index + 1 < grammarLessons.length
                              ? Icons.arrow_forward_rounded
                              : Icons.done_all_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _index + 1 < grammarLessons.length
                              ? 'Next Lesson'
                              : 'All Done',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
