import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/alphabet_data.dart';
import '../providers/speakora_store.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/waveform_painter.dart';

enum _AlphabetFilter {
  all,
  vowels,
  consonants,
  learned;

  String get label => switch (this) {
        _AlphabetFilter.all => 'All (26)',
        _AlphabetFilter.vowels => 'Vowels (5)',
        _AlphabetFilter.consonants => 'Consonants (21)',
        _AlphabetFilter.learned => 'Learned',
      };
}

class AlphabetScreen extends StatefulWidget {
  const AlphabetScreen({super.key});

  @override
  State<AlphabetScreen> createState() => _AlphabetScreenState();
}

class _AlphabetScreenState extends State<AlphabetScreen> {
  final _searchCtrl = TextEditingController();
  _AlphabetFilter _filter = _AlphabetFilter.all;
  int _selectedIndex = 0;
  int _speedIndex = 1; // 0 = Slow, 1 = Normal, 2 = Clear
  String? _speakingLetter;
  String? _activeActionLabel;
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

  AlphabetEntry get _selectedEntry => alphabetEntries[_selectedIndex];

  Future<void> _speakEntry(
    AlphabetEntry entry, {
    required String spokenText,
    required String actionLabel,
    double? overrideRate,
    bool stopSequence = true,
  }) async {
    if (stopSequence && _playingAll) {
      _stopPlayAll();
    }

    final idx = alphabetEntries.indexWhere((e) => e.letter == entry.letter);
    _pulseTimer?.cancel();
    setState(() {
      if (idx != -1) _selectedIndex = idx;
      _speakingLetter = entry.letter;
      _activeActionLabel = actionLabel;
    });

    SpeakoraScope.of(context).markLetterLearned(entry.letter);
    await SpeechService.speak(spokenText, rate: overrideRate ?? _currentRate);

    _pulseTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      if (_speakingLetter == entry.letter && !_playingAll) {
        setState(() {
          _speakingLetter = null;
          _activeActionLabel = null;
        });
      }
    });
  }

  void _togglePlayAll() {
    if (_playingAll) {
      _stopPlayAll();
      return;
    }

    setState(() {
      _playingAll = true;
      _selectedIndex = 0;
    });
    _speakSequenceStep(0);
  }

  void _speakSequenceStep(int index) {
    if (!mounted || !_playingAll) return;
    if (index >= alphabetEntries.length) {
      _stopPlayAll();
      return;
    }

    final entry = alphabetEntries[index];
    _speakEntry(
      entry,
      spokenText: '${entry.letter}. ${entry.exampleWord}.',
      actionLabel: 'Playing A–Z (${index + 1}/26)',
      stopSequence: false,
    );

    _sequenceTimer?.cancel();
    _sequenceTimer = Timer(const Duration(milliseconds: 1900), () {
      if (!mounted || !_playingAll) return;
      _speakSequenceStep(index + 1);
    });
  }

  void _stopPlayAll() {
    _sequenceTimer?.cancel();
    _pulseTimer?.cancel();
    SpeechService.stop();
    setState(() {
      _playingAll = false;
      _speakingLetter = null;
      _activeActionLabel = null;
    });
  }

  void _stepSelection(int delta) {
    final next = (_selectedIndex + delta) % alphabetEntries.length;
    final wrapped = next < 0 ? alphabetEntries.length - 1 : next;
    final entry = alphabetEntries[wrapped];
    _speakEntry(
      entry,
      spokenText: entry.spokenLetter,
      actionLabel: 'Letter ${entry.letter}',
    );
  }

  List<AlphabetEntry> _filteredEntries(SpeakoraStore store) {
    final query = _searchCtrl.text.trim().toLowerCase();
    return alphabetEntries.where((entry) {
      switch (_filter) {
        case _AlphabetFilter.vowels:
          if (!entry.isVowel) return false;
        case _AlphabetFilter.consonants:
          if (entry.isVowel) return false;
        case _AlphabetFilter.learned:
          if (!store.isLetterLearned(entry.letter)) return false;
        case _AlphabetFilter.all:
          break;
      }
      if (query.isNotEmpty) {
        final haystack =
            '${entry.letter} ${entry.pronunciationName} ${entry.ipa} ${entry.exampleWord} ${entry.phonicsCue}'
                .toLowerCase();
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
    final learnedCount = store.learnedLettersCount;
    final filtered = _filteredEntries(store);

    return Scaffold(
      appBar: AppBar(
        title: const Text('English Alphabet (A–Z)'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              onPressed: _togglePlayAll,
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
              label: Text(_playingAll ? 'Stop' : 'Play A–Z'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final horizontalPad = width >= 600 ? 28.0 : 16.0;
            final columns = width >= 1040
                ? 5
                : width >= 780
                    ? 4
                    : width >= 480
                        ? 3
                        : 2;
            const spacing = 11.0;
            final contentWidth =
                width.clamp(0.0, 1140.0) - (horizontalPad * 2);
            final cardWidth =
                (contentWidth - spacing * (columns - 1)) / columns;
            final aspectRatio = (cardWidth / 154.0).clamp(0.95, 1.55);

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
                    // Spotlight active letter card
                    _SpotlightLetterCard(
                      entry: selected,
                      isSpeaking: _speakingLetter == selected.letter,
                      activeActionLabel: _speakingLetter == selected.letter
                          ? _activeActionLabel
                          : null,
                      isLearned: store.isLetterLearned(selected.letter),
                      isDark: isDark,
                      onPlayLetter: () => _speakEntry(
                        selected,
                        spokenText: selected.spokenLetter,
                        actionLabel: 'Letter "${selected.letter}"',
                      ),
                      onPlayExample: () => _speakEntry(
                        selected,
                        spokenText: selected.spokenExample,
                        actionLabel: '${selected.letter} for ${selected.exampleWord}',
                      ),
                      onPlaySlow: () => _speakEntry(
                        selected,
                        spokenText: selected.spokenSlowSpelling,
                        actionLabel: 'Slow pronunciation',
                        overrideRate: 0.60,
                      ),
                      onPrev: () => _stepSelection(-1),
                      onNext: () => _stepSelection(1),
                      onToggleLearned: () =>
                          store.toggleLetterLearned(selected.letter),
                    ),
                    const SizedBox(height: 14),

                    // Progress + Speed control bar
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
                                        'Alphabet Progress',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge,
                                      ),
                                      Text(
                                        '$learnedCount of 26 letters practiced',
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
                                    '${((learnedCount / 26) * 100).round()}%',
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
                                value: (learnedCount / 26).clamp(0.0, 1.0),
                                minHeight: 7,
                                backgroundColor: colors.surfaceContainerHighest,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.teal,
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
                        hintText: 'Search letter, sound, or word (e.g., A, Apple, ZEE)...',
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

                    // Filter chips
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: _AlphabetFilter.values.map((f) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(f.label),
                              selected: _filter == f,
                              onSelected: (_) => setState(() => _filter = f),
                              showCheckmark: false,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Responsive A-Z Grid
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
                                Icons.sort_by_alpha_rounded,
                                size: 40,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No letters match this filter',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              TextButton(
                                onPressed: () => setState(() {
                                  _searchCtrl.clear();
                                  _filter = _AlphabetFilter.all;
                                }),
                                child: const Text('Show all 26 letters'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: spacing,
                          mainAxisSpacing: spacing,
                          childAspectRatio: aspectRatio,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final entry = filtered[index];
                          final isSelected = entry.letter == selected.letter;
                          final isSpeaking = _speakingLetter == entry.letter;
                          final isLearned = store.isLetterLearned(entry.letter);

                          return _AlphabetCard(
                            entry: entry,
                            isSelected: isSelected,
                            isSpeaking: isSpeaking,
                            isLearned: isLearned,
                            isDark: isDark,
                            onSelect: () => _speakEntry(
                              entry,
                              spokenText: entry.spokenLetter,
                              actionLabel: 'Letter "${entry.letter}"',
                            ),
                            onPlayAudio: () => _speakEntry(
                              entry,
                              spokenText: entry.spokenExample,
                              actionLabel:
                                  '${entry.letter} for ${entry.exampleWord}',
                            ),
                          );
                        },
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
}

class _SpotlightLetterCard extends StatelessWidget {
  const _SpotlightLetterCard({
    required this.entry,
    required this.isSpeaking,
    required this.activeActionLabel,
    required this.isLearned,
    required this.isDark,
    required this.onPlayLetter,
    required this.onPlayExample,
    required this.onPlaySlow,
    required this.onPrev,
    required this.onNext,
    required this.onToggleLearned,
  });

  final AlphabetEntry entry;
  final bool isSpeaking;
  final String? activeActionLabel;
  final bool isLearned;
  final bool isDark;
  final VoidCallback onPlayLetter;
  final VoidCallback onPlayExample;
  final VoidCallback onPlaySlow;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToggleLearned;

  @override
  Widget build(BuildContext context) {
    final accent = entry.accentColor;
    final deep = Color.lerp(accent, const Color(0xFF171625), 0.34)!;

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
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: isDark ? 0.22 : 0.26),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top badges & prev/next controls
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
                  entry.isVowel ? 'VOWEL' : 'CONSONANT',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onToggleLearned,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: isLearned
                        ? AppColors.teal.withValues(alpha: 0.9)
                        : Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isLearned
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isLearned ? 'Learned' : 'Mark',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              IconButton.filledTonal(
                tooltip: 'Previous letter',
                onPressed: onPrev,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(34, 34),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                tooltip: 'Next letter',
                onPressed: onNext,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(34, 34),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Giant letter showcase + pronunciation info
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 92,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
                child: Center(
                  child: Text(
                    '${entry.letter}${entry.lowercase}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.pronunciationName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${entry.ipa}  ·  ${entry.phonicsCue}',
                      style: const TextStyle(
                        color: Color(0xF0FFFFFF),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Example: ${entry.exampleWord}  (${entry.exampleIpa})',
                      style: const TextStyle(
                        color: Color(0xE0FFFFFF),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            entry.tip,
            style: const TextStyle(
              color: Color(0xE6FFFFFF),
              fontSize: 13,
              height: 1.38,
            ),
          ),

          if (isSpeaking && activeActionLabel != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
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
                  const SizedBox(width: 9),
                  Text(
                    'Speaking: $activeActionLabel',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),
          // Working audio action buttons
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: onPlayLetter,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: accent,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                ),
                icon: const Icon(Icons.volume_up_rounded, size: 19),
                label: Text('Listen "${entry.letter}"'),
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
                label: Text(entry.exampleWord),
              ),
              OutlinedButton.icon(
                onPressed: onPlaySlow,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.slow_motion_video_rounded, size: 18),
                label: const Text('Slow Guide'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AlphabetCard extends StatelessWidget {
  const _AlphabetCard({
    required this.entry,
    required this.isSelected,
    required this.isSpeaking,
    required this.isLearned,
    required this.isDark,
    required this.onSelect,
    required this.onPlayAudio,
  });

  final AlphabetEntry entry;
  final bool isSelected;
  final bool isSpeaking;
  final bool isLearned;
  final bool isDark;
  final VoidCallback onSelect;
  final VoidCallback onPlayAudio;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = entry.accentColor;
    final fg = isDark ? Color.lerp(accent, Colors.white, 0.36)! : accent;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSpeaking || isSelected ? accent : colors.outlineVariant,
          width: isSpeaking || isSelected ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.letter}${entry.lowercase}',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                      color: isSpeaking || isSelected ? fg : colors.onSurface,
                    ),
                  ),
                  const Spacer(),
                  if (isLearned)
                    Padding(
                      padding: const EdgeInsets.only(right: 4, top: 2),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: isDark ? const Color(0xFF3CCAB6) : AppColors.teal,
                      ),
                    ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      entry.isVowel ? 'V' : 'C',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                entry.pronunciationName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 12.5,
                      color: fg,
                    ),
              ),
              Text(
                '${entry.ipa} · ${entry.exampleWord}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                    ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isSpeaking ? 'Playing...' : 'Tap to hear',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: isSpeaking ? fg : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Play audio for ${entry.letter}',
                    onPressed: onPlayAudio,
                    style: IconButton.styleFrom(
                      backgroundColor: isSpeaking
                          ? accent
                          : accent.withValues(alpha: isDark ? 0.26 : 0.14),
                      foregroundColor: isSpeaking ? Colors.white : fg,
                      minimumSize: const Size(34, 34),
                      padding: EdgeInsets.zero,
                    ),
                    icon: Icon(
                      isSpeaking
                          ? Icons.graphic_eq_rounded
                          : Icons.volume_up_rounded,
                      size: 18,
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
