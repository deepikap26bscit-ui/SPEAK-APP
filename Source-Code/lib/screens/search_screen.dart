import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/alphabet_data.dart';
import '../data/pronunciation_words_data.dart';
import '../data/vocabulary_data.dart';
import '../data/word_of_the_day_data.dart';
import '../models/practice_resource.dart';
import '../providers/speakora_store.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import 'alphabet_screen.dart';
import 'practice_screen.dart';
import 'pronunciation_words_screen.dart';
import 'vocabulary_screen.dart';
import 'word_of_the_day_screen.dart';

enum _SearchSource {
  all,
  pronunciation,
  vocabulary,
  dailyWord,
  alphabet,
  guide;

  String get label => switch (this) {
        _SearchSource.all => 'All',
        _SearchSource.pronunciation => 'Pronunciation',
        _SearchSource.vocabulary => 'Vocabulary',
        _SearchSource.dailyWord => 'Daily Words',
        _SearchSource.alphabet => 'Alphabet',
        _SearchSource.guide => 'Guides',
      };

  Color get color => switch (this) {
        _SearchSource.all => AppColors.indigo,
        _SearchSource.pronunciation => AppColors.coral,
        _SearchSource.vocabulary => AppColors.violet,
        _SearchSource.dailyWord => AppColors.amber,
        _SearchSource.alphabet => AppColors.teal,
        _SearchSource.guide => AppColors.sky,
      };
}

class _SearchResult {
  const _SearchResult({
    required this.id,
    required this.source,
    required this.title,
    required this.pronunciation,
    required this.subtitle,
    required this.score,
    this.example,
    this.spokenText,
    this.hint,
    this.resource,
  });

  final String id;
  final _SearchSource source;
  final String title;
  final String pronunciation;
  final String subtitle;
  final int score;
  final String? example;
  final String? spokenText;
  final String? hint;
  final PracticeResource? resource;
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _queryCtrl;
  _SearchSource _sourceFilter = _SearchSource.all;
  String? _speakingId;
  Timer? _pulseTimer;

  static const List<String> _suggestions = <String>[
    'Wednesday',
    'Pronunciation',
    'Grateful',
    'Luminous',
    'Schedule',
    'Articulate',
    '/θ/',
    'Vowels',
    'Comfortable',
    'A',
  ];

  @override
  void initState() {
    super.initState();
    _queryCtrl = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    _queryCtrl.dispose();
    SpeechService.stop();
    super.dispose();
  }

  Future<void> _speakResult(_SearchResult item) async {
    final text = item.spokenText;
    if (text == null || text.isEmpty) return;
    _pulseTimer?.cancel();
    setState(() => _speakingId = item.id);
    await SpeechService.speak(text, rate: 0.85);
    _pulseTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted && _speakingId == item.id) {
        setState(() => _speakingId = null);
      }
    });
  }

  void _openResult(_SearchResult item) {
    final res = item.resource;
    if (res != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PracticeScreen(resource: res)),
      );
      return;
    }
    final screen = switch (item.source) {
      _SearchSource.pronunciation => const PronunciationWordsScreen(),
      _SearchSource.vocabulary => const VocabularyScreen(),
      _SearchSource.dailyWord => const WordOfTheDayScreen(),
      _SearchSource.alphabet => const AlphabetScreen(),
      _ => null,
    };
    if (screen != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => screen),
      );
    }
  }

  int _matchScore(String query, String primary, List<String> secondary) {
    final q = query.toLowerCase();
    final p = primary.toLowerCase();
    if (p == q) return 100;
    if (p.startsWith(q)) return 85;
    if (p.contains(q)) return 70;
    for (final field in secondary) {
      final f = field.toLowerCase();
      if (f == q) return 60;
      if (f.startsWith(q)) return 48;
      if (f.contains(q)) return 35;
    }
    return 0;
  }

  List<_SearchResult> _computeAllMatches(SpeakoraStore store, String rawQuery) {
    final query = rawQuery.trim();
    if (query.isEmpty) return <_SearchResult>[];

    final matches = <_SearchResult>[];

    for (final e in pronunciationWordEntries) {
      final score = _matchScore(query, e.word, <String>[
        e.phoneticGuide,
        e.ipa,
        e.meaning,
        e.commonMistake,
        e.example,
        e.group.label,
      ]);
      if (score > 0) {
        matches.add(
          _SearchResult(
            id: e.id,
            source: _SearchSource.pronunciation,
            title: e.word,
            pronunciation: '${e.phoneticGuide}  ·  ${e.ipa}',
            subtitle: e.meaning,
            example: e.example,
            hint: 'Avoid: ${e.commonMistake}',
            spokenText: e.spokenWord,
            score: score + 2,
          ),
        );
      }
    }

    for (final e in vocabularyEntries) {
      final score = _matchScore(query, e.word, <String>[
        e.phoneticGuide,
        e.ipa,
        e.meaning,
        e.example,
        e.category.label,
        ...e.synonyms,
      ]);
      if (score > 0) {
        matches.add(
          _SearchResult(
            id: e.id,
            source: _SearchSource.vocabulary,
            title: e.word,
            pronunciation: '${e.phoneticGuide}  ·  ${e.ipa}',
            subtitle: e.meaning,
            example: e.example,
            hint: 'Synonyms: ${e.synonyms.join(', ')}',
            spokenText: e.spokenWord,
            score: score + 1,
          ),
        );
      }
    }

    for (final e in dailyWordEntries) {
      final score = _matchScore(query, e.word, <String>[
        e.phoneticGuide,
        e.ipa,
        e.meaning,
        e.example,
        e.memoryTip,
      ]);
      if (score > 0) {
        matches.add(
          _SearchResult(
            id: e.id,
            source: _SearchSource.dailyWord,
            title: e.word,
            pronunciation: '${e.phoneticGuide}  ·  ${e.ipa}',
            subtitle: e.meaning,
            example: e.example,
            hint: e.memoryTip,
            spokenText: e.spokenWord,
            score: score,
          ),
        );
      }
    }

    for (final e in alphabetEntries) {
      final score = _matchScore(query, e.letter, <String>[
        e.pronunciationName,
        e.ipa,
        e.exampleWord,
        e.phonicsCue,
        e.isVowel ? 'vowel' : 'consonant',
      ]);
      if (score > 0) {
        matches.add(
          _SearchResult(
            id: 'alpha_${e.letter}',
            source: _SearchSource.alphabet,
            title: '${e.letter} ${e.lowercase}',
            pronunciation: '${e.pronunciationName}  ·  ${e.ipa}',
            subtitle: '${e.phonicsCue} — Example: ${e.exampleWord}',
            hint: e.tip,
            spokenText: '${e.letter}. ${e.exampleWord}.',
            score: score,
          ),
        );
      }
    }

    for (final r in store.allResources) {
      final score = _matchScore(query, r.title, <String>[
        r.ipaSymbol,
        r.subtitle,
        r.category.label,
        r.level.label,
        ...r.tags,
        ...r.words.map((w) => w.word),
      ]);
      if (score > 0) {
        matches.add(
          _SearchResult(
            id: r.id,
            source: _SearchSource.guide,
            title: r.title,
            pronunciation: '${r.ipaSymbol}  ·  ${r.category.label}',
            subtitle: r.subtitle,
            hint: '${r.level.label} · ${r.durationMinutes} min practice guide',
            spokenText: r.title,
            resource: r,
            score: score,
          ),
        );
      }
    }

    matches.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return a.title.compareTo(b.title);
    });
    return matches;
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = _queryCtrl.text.trim();
    final allMatches = _computeAllMatches(store, query);
    final visible = _sourceFilter == _SearchSource.all
        ? allMatches
        : allMatches.where((m) => m.source == _sourceFilter).toList();

    int countFor(_SearchSource s) {
      if (s == _SearchSource.all) return allMatches.length;
      return allMatches.where((m) => m.source == s).length;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Words & Sounds'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
              children: [
                TextField(
                  controller: _queryCtrl,
                  autofocus: widget.initialQuery.isEmpty,
                  textInputAction: TextInputAction.search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText:
                        'Search English words, IPA, letters, or meanings...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _queryCtrl.clear();
                              setState(() => _sourceFilter = _SearchSource.all);
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 14),

                if (query.isEmpty) ...[
                  Text(
                    'Popular Searches',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _suggestions.map((term) {
                      return ActionChip(
                        avatar: const Icon(Icons.search_rounded, size: 15),
                        label: Text(term),
                        onPressed: () {
                          _queryCtrl.text = term;
                          _queryCtrl.selection = TextSelection.fromPosition(
                            TextPosition(offset: term.length),
                          );
                          setState(() => _sourceFilter = _SearchSource.all);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                  Card(
                    color: colors.surfaceContainerHighest.withValues(
                      alpha: isDark ? 0.5 : 0.72,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.tips_and_updates_rounded,
                            color: colors.primary,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Search across all SPEAKORA content',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Instantly search 20 pronunciation words, 20 vocabulary words, 31 daily words, all 26 A–Z letters, and ${store.allResources.length} practice guides — with instant audio playback.',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  // Source filter chips with live counts
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _SearchSource.values.map((s) {
                        final count = countFor(s);
                        final selected = _sourceFilter == s;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('${s.label} ($count)'),
                            selected: selected,
                            onSelected: (_) =>
                                setState(() => _sourceFilter = s),
                            showCheckmark: false,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${visible.length} relevant ${visible.length == 1 ? 'result' : 'results'} for "$query"',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 10),

                  if (visible.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 34,
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 42,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No matching words or guides',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Try searching a different word, phonetic sound, IPA symbol (like /θ/), or tap a suggestion below.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                OutlinedButton(
                                  onPressed: () {
                                    _queryCtrl.clear();
                                    setState(
                                      () => _sourceFilter = _SearchSource.all,
                                    );
                                  },
                                  child: const Text('Clear Search'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...visible.map((item) {
                      final speaking = _speakingId == item.id;
                      final accent = item.source.color;
                      final fg = isDark
                          ? Color.lerp(accent, Colors.white, 0.36)!
                          : accent;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: speaking ? accent : colors.outlineVariant,
                              width: speaking ? 1.8 : 1,
                            ),
                          ),
                          child: InkWell(
                            onTap: () => _openResult(item),
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: accent.withValues(
                                            alpha: isDark ? 0.24 : 0.12,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          item.source.label.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.6,
                                            color: fg,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton.filledTonal(
                                        tooltip: 'Play audio for ${item.title}',
                                        onPressed: () => _speakResult(item),
                                        style: IconButton.styleFrom(
                                          backgroundColor: speaking
                                              ? accent
                                              : accent.withValues(
                                                  alpha: isDark ? 0.26 : 0.12,
                                                ),
                                          foregroundColor:
                                              speaking ? Colors.white : fg,
                                          minimumSize: const Size(34, 34),
                                          padding: EdgeInsets.zero,
                                        ),
                                        icon: Icon(
                                          speaking
                                              ? Icons.graphic_eq_rounded
                                              : Icons.volume_up_rounded,
                                          size: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.pronunciation,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: fg,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.subtitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: colors.onSurface,
                                          fontSize: 13.5,
                                        ),
                                  ),
                                  if (item.example != null) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      '"${item.example}"',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                  ],
                                  if (item.hint != null) ...[
                                    const SizedBox(height: 5),
                                    Text(
                                      item.hint!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
