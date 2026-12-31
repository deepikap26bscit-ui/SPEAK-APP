import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/vocabulary_data.dart';
import '../providers/speakora_store.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/waveform_painter.dart';

class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({super.key});

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  final _searchCtrl = TextEditingController();
  VocabCategory? _selectedCategory;
  bool _savedOnly = false;
  bool _learnedOnly = false;
  int _selectedIndex = 0;
  int _speedIndex = 1;
  String? _speakingId;
  String? _speakingLabel;
  bool _playingAll = false;
  Timer? _pulseTimer;
  Timer? _sequenceTimer;

  static const _speeds = <({String label, double rate})>[
    (label: 'Slow', rate: 0.65),
    (label: 'Normal', rate: 0.85),
    (label: 'Clear', rate: 1.0),
  ];

  @override
  void dispose() {
    _pulseTimer?.cancel();
    _sequenceTimer?.cancel();
    _searchCtrl.dispose();
    SpeechService.stop();
    super.dispose();
  }

  double get _currentRate => _speeds[_speedIndex].rate;

  VocabEntry get _selectedEntry => vocabularyEntries[_selectedIndex];

  Future<void> _speakWord(
    VocabEntry entry, {
    required String spokenText,
    required String label,
    bool stopSequence = true,
  }) async {
    if (stopSequence && _playingAll) {
      _stopPlayAll();
    }

    final idx = vocabularyEntries.indexWhere((e) => e.id == entry.id);
    _pulseTimer?.cancel();
    setState(() {
      if (idx != -1) _selectedIndex = idx;
      _speakingId = entry.id;
      _speakingLabel = label;
    });

    SpeakoraScope.of(context).markVocabLearned(entry.id);
    await SpeechService.speak(spokenText, rate: _currentRate);

    _pulseTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      if (_speakingId == entry.id && !_playingAll) {
        setState(() {
          _speakingId = null;
          _speakingLabel = null;
        });
      }
    });
  }

  void _togglePlayAll(List<VocabEntry> items) {
    if (_playingAll) {
      _stopPlayAll();
      return;
    }
    if (items.isEmpty) return;

    setState(() => _playingAll = true);
    _playSequenceItem(items, 0);
  }

  void _playSequenceItem(List<VocabEntry> items, int index) {
    if (!mounted || !_playingAll) return;
    if (index >= items.length) {
      _stopPlayAll();
      return;
    }

    final entry = items[index];
    _speakWord(
      entry,
      spokenText: '${entry.word}. ${entry.meaning}',
      label: 'Playing ${index + 1}/${items.length}',
      stopSequence: false,
    );

    _sequenceTimer?.cancel();
    _sequenceTimer = Timer(const Duration(milliseconds: 3400), () {
      if (!mounted || !_playingAll) return;
      _playSequenceItem(items, index + 1);
    });
  }

  void _stopPlayAll() {
    _sequenceTimer?.cancel();
    _pulseTimer?.cancel();
    SpeechService.stop();
    setState(() {
      _playingAll = false;
      _speakingId = null;
      _speakingLabel = null;
    });
  }

  void _stepSelection(int delta) {
    final next = (_selectedIndex + delta) % vocabularyEntries.length;
    final wrapped = next < 0 ? vocabularyEntries.length - 1 : next;
    final entry = vocabularyEntries[wrapped];
    _speakWord(
      entry,
      spokenText: entry.spokenWord,
      label: entry.word,
    );
  }

  List<VocabEntry> _filtered(SpeakoraStore store) {
    final query = _searchCtrl.text.trim().toLowerCase();
    return vocabularyEntries.where((entry) {
      if (_selectedCategory != null && entry.category != _selectedCategory) {
        return false;
      }
      if (_savedOnly && !store.isVocabBookmarked(entry.id)) return false;
      if (_learnedOnly && !store.isVocabLearned(entry.id)) return false;
      if (query.isNotEmpty) {
        final haystack = <String>[
          entry.word,
          entry.partOfSpeech,
          entry.ipa,
          entry.phoneticGuide,
          entry.meaning,
          entry.example,
          entry.category.label,
          ...entry.synonyms,
        ].join(' ').toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = _selectedEntry;
    final filtered = _filtered(store);
    final learnedCount = store.learnedVocabCount;
    final total = vocabularyEntries.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary Builder'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              onPressed: () => _togglePlayAll(filtered),
              style: FilledButton.styleFrom(
                backgroundColor:
                    _playingAll ? colors.errorContainer : colors.primaryContainer,
                foregroundColor: _playingAll
                    ? colors.onErrorContainer
                    : colors.onPrimaryContainer,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              icon: Icon(
                _playingAll ? Icons.stop_rounded : Icons.play_arrow_rounded,
                size: 18,
              ),
              label: Text(_playingAll ? 'Stop' : 'Play All'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final horizontalPad = width >= 600 ? 28.0 : 16.0;
            final twoColumns = width >= 720;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1140),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    8,
                    horizontalPad,
                    32,
                  ),
                  children: [
                    // Spotlight Word Card
                    _SpotlightVocabCard(
                      entry: selected,
                      isSpeaking: _speakingId == selected.id,
                      speakingLabel:
                          _speakingId == selected.id ? _speakingLabel : null,
                      isLearned: store.isVocabLearned(selected.id),
                      isSaved: store.isVocabBookmarked(selected.id),
                      onPlayWord: () => _speakWord(
                        selected,
                        spokenText: selected.spokenWord,
                        label: selected.word,
                      ),
                      onPlayExample: () => _speakWord(
                        selected,
                        spokenText: selected.spokenExample,
                        label: 'Example sentence',
                      ),
                      onPlayMeaning: () => _speakWord(
                        selected,
                        spokenText: selected.spokenDefinition,
                        label: 'Word & meaning',
                      ),
                      onToggleLearned: () =>
                          store.toggleVocabLearned(selected.id),
                      onToggleSaved: () =>
                          store.toggleVocabBookmark(selected.id),
                      onPrev: () => _stepSelection(-1),
                      onNext: () => _stepSelection(1),
                    ),
                    const SizedBox(height: 14),

                    // Progress & Speed Bar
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
                                        'Vocabulary Progress',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge,
                                      ),
                                      Text(
                                        '$learnedCount of $total words practiced',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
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
                                    '${((learnedCount / total) * 100).round()}%',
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
                                value: (learnedCount / total).clamp(0.0, 1.0),
                                minHeight: 7,
                                backgroundColor: colors.surfaceContainerHighest,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.indigo,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.speed_rounded,
                                      size: 16,
                                      color: colors.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'Audio speed:',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                                ...List<Widget>.generate(_speeds.length, (idx) {
                                  return ChoiceChip(
                                    label: Text(_speeds[idx].label),
                                    selected: _speedIndex == idx,
                                    onSelected: (_) =>
                                        setState(() => _speedIndex = idx),
                                    showCheckmark: false,
                                  );
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Search bar
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText:
                            'Search words, meanings, synonyms, or examples...',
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

                    // Category & status chips
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: const Text('All'),
                              selected: _selectedCategory == null &&
                                  !_savedOnly &&
                                  !_learnedOnly,
                              onSelected: (_) => setState(() {
                                _selectedCategory = null;
                                _savedOnly = false;
                                _learnedOnly = false;
                              }),
                              showCheckmark: false,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              avatar: Icon(
                                _savedOnly
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                size: 15,
                                color: _savedOnly
                                    ? Colors.white
                                    : colors.secondary,
                              ),
                              label: const Text('Saved'),
                              selected: _savedOnly,
                              onSelected: (v) => setState(() => _savedOnly = v),
                              showCheckmark: false,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: const Text('Learned'),
                              selected: _learnedOnly,
                              onSelected: (v) =>
                                  setState(() => _learnedOnly = v),
                              showCheckmark: false,
                            ),
                          ),
                          ...VocabCategory.values.map((cat) {
                            final active = _selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                avatar: Icon(
                                  cat.icon,
                                  size: 15,
                                  color: active ? Colors.white : cat.accentColor,
                                ),
                                label: Text(cat.label),
                                selected: active,
                                onSelected: (_) => setState(
                                  () => _selectedCategory = active ? null : cat,
                                ),
                                showCheckmark: false,
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Word list / responsive 2-column grid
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
                                'No matching words found',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              TextButton(
                                onPressed: () => setState(() {
                                  _searchCtrl.clear();
                                  _selectedCategory = null;
                                  _savedOnly = false;
                                  _learnedOnly = false;
                                }),
                                child: const Text('Reset filters'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (twoColumns)
                      _buildTwoColumnCards(filtered, store, isDark)
                    else
                      ...filtered.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _VocabWordCard(
                            entry: entry,
                            isSelected: entry.id == selected.id,
                            isSpeaking: _speakingId == entry.id,
                            isLearned: store.isVocabLearned(entry.id),
                            isSaved: store.isVocabBookmarked(entry.id),
                            isDark: isDark,
                            onSelect: () => _speakWord(
                              entry,
                              spokenText: entry.spokenWord,
                              label: entry.word,
                            ),
                            onPlayWord: () => _speakWord(
                              entry,
                              spokenText: entry.spokenWord,
                              label: entry.word,
                            ),
                            onPlayExample: () => _speakWord(
                              entry,
                              spokenText: entry.spokenExample,
                              label: 'Example sentence',
                            ),
                            onToggleLearned: () =>
                                store.toggleVocabLearned(entry.id),
                            onToggleSaved: () =>
                                store.toggleVocabBookmark(entry.id),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTwoColumnCards(
    List<VocabEntry> items,
    SpeakoraStore store,
    bool isDark,
  ) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      final left = items[i];
      final right = i + 1 < items.length ? items[i + 1] : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _VocabWordCard(
                  entry: left,
                  isSelected: left.id == _selectedEntry.id,
                  isSpeaking: _speakingId == left.id,
                  isLearned: store.isVocabLearned(left.id),
                  isSaved: store.isVocabBookmarked(left.id),
                  isDark: isDark,
                  onSelect: () => _speakWord(
                    left,
                    spokenText: left.spokenWord,
                    label: left.word,
                  ),
                  onPlayWord: () => _speakWord(
                    left,
                    spokenText: left.spokenWord,
                    label: left.word,
                  ),
                  onPlayExample: () => _speakWord(
                    left,
                    spokenText: left.spokenExample,
                    label: 'Example sentence',
                  ),
                  onToggleLearned: () => store.toggleVocabLearned(left.id),
                  onToggleSaved: () => store.toggleVocabBookmark(left.id),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: right == null
                    ? const SizedBox.shrink()
                    : _VocabWordCard(
                        entry: right,
                        isSelected: right.id == _selectedEntry.id,
                        isSpeaking: _speakingId == right.id,
                        isLearned: store.isVocabLearned(right.id),
                        isSaved: store.isVocabBookmarked(right.id),
                        isDark: isDark,
                        onSelect: () => _speakWord(
                          right,
                          spokenText: right.spokenWord,
                          label: right.word,
                        ),
                        onPlayWord: () => _speakWord(
                          right,
                          spokenText: right.spokenWord,
                          label: right.word,
                        ),
                        onPlayExample: () => _speakWord(
                          right,
                          spokenText: right.spokenExample,
                          label: 'Example sentence',
                        ),
                        onToggleLearned: () =>
                            store.toggleVocabLearned(right.id),
                        onToggleSaved: () =>
                            store.toggleVocabBookmark(right.id),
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

class _SpotlightVocabCard extends StatelessWidget {
  const _SpotlightVocabCard({
    required this.entry,
    required this.isSpeaking,
    required this.speakingLabel,
    required this.isLearned,
    required this.isSaved,
    required this.onPlayWord,
    required this.onPlayExample,
    required this.onPlayMeaning,
    required this.onToggleLearned,
    required this.onToggleSaved,
    required this.onPrev,
    required this.onNext,
  });

  final VocabEntry entry;
  final bool isSpeaking;
  final String? speakingLabel;
  final bool isLearned;
  final bool isSaved;
  final VoidCallback onPlayWord;
  final VoidCallback onPlayExample;
  final VoidCallback onPlayMeaning;
  final VoidCallback onToggleLearned;
  final VoidCallback onToggleSaved;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final accent = entry.accentColor;
    final deep = Color.lerp(accent, const Color(0xFF171625), 0.36)!;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      padding: const EdgeInsets.all(20),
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
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${entry.category.label.toUpperCase()} · ${entry.partOfSpeech.toUpperCase()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const Spacer(),
              IconButton.filledTonal(
                tooltip: isSaved ? 'Remove bookmark' : 'Save word',
                onPressed: onToggleSaved,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(34, 34),
                  padding: EdgeInsets.zero,
                ),
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 18,
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                tooltip: 'Previous word',
                onPressed: onPrev,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(34, 34),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                tooltip: 'Next word',
                onPressed: onNext,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(34, 34),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            entry.word,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${entry.ipa}  ·  ${entry.phoneticGuide}',
            style: const TextStyle(
              color: Color(0xF0FFFFFF),
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            entry.meaning,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '"${entry.example}"',
              style: const TextStyle(
                color: Color(0xF2FFFFFF),
                fontSize: 13.5,
                fontStyle: FontStyle.italic,
                height: 1.38,
              ),
            ),
          ),
          if (isSpeaking && speakingLabel != null) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AnimatedWaveform(
                  active: true,
                  barCount: 6,
                  height: 16,
                  barWidth: 2.5,
                  spacing: 2,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  'Speaking: $speakingLabel',
                  style: const TextStyle(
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
            children: [
              FilledButton.icon(
                onPressed: onPlayWord,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: accent,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                ),
                icon: const Icon(Icons.volume_up_rounded, size: 19),
                label: const Text('Pronounce'),
              ),
              OutlinedButton.icon(
                onPressed: onPlayExample,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.55)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.record_voice_over_rounded, size: 18),
                label: const Text('Example'),
              ),
              OutlinedButton.icon(
                onPressed: onPlayMeaning,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: const Text('Meaning'),
              ),
              InkWell(
                onTap: onToggleLearned,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isLearned
                        ? AppColors.teal.withValues(alpha: 0.9)
                        : Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isLearned
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isLearned ? 'Learned' : 'Mark Learned',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VocabWordCard extends StatelessWidget {
  const _VocabWordCard({
    required this.entry,
    required this.isSelected,
    required this.isSpeaking,
    required this.isLearned,
    required this.isSaved,
    required this.isDark,
    required this.onSelect,
    required this.onPlayWord,
    required this.onPlayExample,
    required this.onToggleLearned,
    required this.onToggleSaved,
  });

  final VocabEntry entry;
  final bool isSelected;
  final bool isSpeaking;
  final bool isLearned;
  final bool isSaved;
  final bool isDark;
  final VoidCallback onSelect;
  final VoidCallback onPlayWord;
  final VoidCallback onPlayExample;
  final VoidCallback onToggleLearned;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = entry.accentColor;
    final fg = isDark ? Color.lerp(accent, Colors.white, 0.36)! : accent;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: isSpeaking || isSelected ? accent : colors.outlineVariant,
          width: isSpeaking || isSelected ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                entry.word,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: isSpeaking || isSelected
                                          ? fg
                                          : null,
                                    ),
                              ),
                            ),
                            if (isLearned) ...[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.check_circle_rounded,
                                size: 17,
                                color: isDark
                                    ? const Color(0xFF3CCAB6)
                                    : AppColors.teal,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${entry.ipa}  ·  ${entry.phoneticGuide}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: fg,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isSaved ? 'Remove bookmark' : 'Save word',
                    visualDensity: VisualDensity.compact,
                    onPressed: onToggleSaved,
                    icon: Icon(
                      isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color:
                          isSaved ? colors.secondary : colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _TinyTag(
                    label: entry.partOfSpeech,
                    color: accent,
                    isDark: isDark,
                  ),
                  _TinyTag(
                    label: entry.level.label,
                    color: entry.level.color,
                    isDark: isDark,
                  ),
                  _TinyTag(
                    label: entry.category.label,
                    color: colors.onSurfaceVariant,
                    isDark: isDark,
                    neutral: true,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                entry.meaning,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurface,
                      fontSize: 14,
                    ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '"${entry.example}"',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                ),
              ),
              if (entry.synonyms.isNotEmpty) ...[
                const SizedBox(height: 9),
                Text(
                  'Synonyms: ${entry.synonyms.join(', ')}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                      ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: onPlayWord,
                      style: FilledButton.styleFrom(
                        backgroundColor: isSpeaking
                            ? accent
                            : accent.withValues(alpha: isDark ? 0.26 : 0.12),
                        foregroundColor: isSpeaking ? Colors.white : fg,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      icon: Icon(
                        isSpeaking
                            ? Icons.graphic_eq_rounded
                            : Icons.volume_up_rounded,
                        size: 17,
                      ),
                      label: const Text('Word'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onPlayExample,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(
                        Icons.record_voice_over_rounded,
                        size: 17,
                      ),
                      label: const Text('Example'),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: isLearned ? 'Mark unlearned' : 'Mark learned',
                    onPressed: onToggleLearned,
                    icon: Icon(
                      isLearned
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                      color: isLearned
                          ? (isDark ? const Color(0xFF3CCAB6) : AppColors.teal)
                          : colors.onSurfaceVariant,
                    ),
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

class _TinyTag extends StatelessWidget {
  const _TinyTag({
    required this.label,
    required this.color,
    required this.isDark,
    this.neutral = false,
  });

  final String label;
  final Color color;
  final bool isDark;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    final bg = neutral
        ? Theme.of(context).colorScheme.surfaceContainerHighest
        : color.withValues(alpha: isDark ? 0.20 : 0.11);
    final fg = neutral
        ? color
        : (isDark ? Color.lerp(color, Colors.white, 0.36)! : color);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
