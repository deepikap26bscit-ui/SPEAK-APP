import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/daily_sentences_data.dart';
import '../data/pronunciation_words_data.dart';
import '../data/vocabulary_data.dart';
import '../data/word_of_the_day_data.dart';
import '../models/practice_resource.dart';
import '../providers/speakora_store.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import 'daily_sentences_screen.dart';
import 'practice_screen.dart';
import 'pronunciation_words_screen.dart';
import 'vocabulary_screen.dart';
import 'word_of_the_day_screen.dart';

enum _FavouriteFilter {
  all,
  words,
  sentences,
  guides;

  String get label => switch (this) {
        _FavouriteFilter.all => 'All',
        _FavouriteFilter.words => 'Words',
        _FavouriteFilter.sentences => 'Sentences',
        _FavouriteFilter.guides => 'Guides',
      };
}

class _SavedItem {
  const _SavedItem({
    required this.id,
    required this.kindLabel,
    required this.filter,
    required this.title,
    required this.pronunciation,
    required this.meaning,
    required this.accent,
    required this.onRemove,
    required this.onOpen,
    this.example,
    this.spokenText,
  });

  final String id;
  final String kindLabel;
  final _FavouriteFilter filter;
  final String title;
  final String pronunciation;
  final String meaning;
  final Color accent;
  final VoidCallback onRemove;
  final VoidCallback onOpen;
  final String? example;
  final String? spokenText;
}

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final _searchCtrl = TextEditingController();
  _FavouriteFilter _filter = _FavouriteFilter.all;
  String? _speakingId;
  Timer? _pulseTimer;

  @override
  void dispose() {
    _pulseTimer?.cancel();
    _searchCtrl.dispose();
    SpeechService.stop();
    super.dispose();
  }

  Future<void> _speak(_SavedItem item) async {
    final text = item.spokenText;
    if (text == null || text.isEmpty) return;
    _pulseTimer?.cancel();
    setState(() => _speakingId = item.id);
    await SpeechService.speak(text, rate: 0.85);
    _pulseTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted && _speakingId == item.id) {
        setState(() => _speakingId = null);
      }
    });
  }

  void _open(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  List<_SavedItem> _buildItems(SpeakoraStore store) {
    final items = <_SavedItem>[];

    // Saved Vocabulary Words
    for (final v in vocabularyEntries) {
      if (store.isVocabBookmarked(v.id)) {
        items.add(
          _SavedItem(
            id: v.id,
            kindLabel: 'Vocabulary Word',
            filter: _FavouriteFilter.words,
            title: v.word,
            pronunciation: '${v.phoneticGuide} · ${v.ipa}',
            meaning: v.meaning,
            example: v.example,
            spokenText: v.spokenWord,
            accent: AppColors.violet,
            onRemove: () => store.toggleVocabBookmark(v.id),
            onOpen: () => _open(const VocabularyScreen()),
          ),
        );
      }
    }

    // Saved Pronunciation Words
    for (final p in pronunciationWordEntries) {
      if (store.isPronunciationBookmarked(p.id)) {
        items.add(
          _SavedItem(
            id: p.id,
            kindLabel: 'Pronunciation Word',
            filter: _FavouriteFilter.words,
            title: p.word,
            pronunciation: '${p.phoneticGuide} · ${p.ipa}',
            meaning: p.meaning,
            example: p.example,
            spokenText: p.spokenWord,
            accent: AppColors.coral,
            onRemove: () => store.togglePronunciationBookmark(p.id),
            onOpen: () => _open(const PronunciationWordsScreen()),
          ),
        );
      }
    }

    // Saved Daily Words of the Day
    for (final d in dailyWordEntries) {
      if (store.isDailyWordBookmarked(d.id)) {
        items.add(
          _SavedItem(
            id: d.id,
            kindLabel: 'Word of the Day',
            filter: _FavouriteFilter.words,
            title: d.word,
            pronunciation: '${d.phoneticGuide} · ${d.ipa}',
            meaning: d.meaning,
            example: d.example,
            spokenText: d.spokenWord,
            accent: AppColors.amber,
            onRemove: () => store.toggleDailyWordBookmark(d.id),
            onOpen: () => _open(const WordOfTheDayScreen()),
          ),
        );
      }
    }

    // Saved Daily-Use Sentences
    for (final s in dailySentenceEntries) {
      if (store.isDailySentenceBookmarked(s.id)) {
        items.add(
          _SavedItem(
            id: s.id,
            kindLabel: 'Daily Sentence',
            filter: _FavouriteFilter.sentences,
            title: s.sentence,
            pronunciation: '${s.pronunciationGuide} · ${s.ipa}',
            meaning: s.meaning,
            example: 'Reply: "${s.replyExample}"',
            spokenText: s.spokenFull,
            accent: AppColors.teal,
            onRemove: () => store.toggleDailySentenceBookmark(s.id),
            onOpen: () => _open(const DailySentencesScreen()),
          ),
        );
      }
    }

    // Saved Practice Guides
    for (final PracticeResource r in store.bookmarkedResources) {
      items.add(
        _SavedItem(
          id: r.id,
          kindLabel: 'Practice Guide',
          filter: _FavouriteFilter.guides,
          title: r.title,
          pronunciation: '${r.ipaSymbol} · ${r.category.label}',
          meaning: r.subtitle,
          spokenText: r.title,
          accent: AppColors.indigo,
          onRemove: () => store.toggleBookmark(r.id),
          onOpen: () => _open(PracticeScreen(resource: r)),
        ),
      );
    }

    return items;
  }

  void _removeWithUndo(_SavedItem item) {
    item.onRemove();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed "${item.title}" from favourites'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: item.onRemove,
        ),
      ),
    );
  }

  Future<void> _confirmClearAll(SpeakoraStore store) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove All Saved Items?'),
        content: const Text(
          'This removes all favourite words, sentences, and saved guides from your favourites list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Remove All'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      store.clearAllFavourites();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allItems = _buildItems(store);
    final query = _searchCtrl.text.trim().toLowerCase();

    final visible = allItems.where((item) {
      if (_filter != _FavouriteFilter.all && item.filter != _filter) {
        return false;
      }
      if (query.isNotEmpty) {
        final hay =
            '${item.title} ${item.pronunciation} ${item.meaning} ${item.kindLabel}'
                .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    int countFor(_FavouriteFilter f) {
      if (f == _FavouriteFilter.all) return allItems.length;
      return allItems.where((i) => i.filter == f).length;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Favourites'),
        actions: [
          if (allItems.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClearAll(store),
              style: TextButton.styleFrom(foregroundColor: colors.error),
              child: const Text('Clear All'),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
              children: [
                if (allItems.isNotEmpty) ...[
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search your saved words & sentences...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: query.isEmpty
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
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _FavouriteFilter.values.map((f) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('${f.label} (${countFor(f)})'),
                            selected: _filter == f,
                            onSelected: (_) => setState(() => _filter = f),
                            showCheckmark: false,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                if (allItems.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 40,
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: AppColors.rose.withValues(
                                alpha: isDark ? 0.24 : 0.12,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.favorite_border_rounded,
                              size: 34,
                              color: AppColors.rose,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No favourites saved yet',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap the bookmark or heart icon on any word, daily sentence, or practice guide to save it here.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 20),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              FilledButton.tonalIcon(
                                onPressed: () =>
                                    _open(const VocabularyScreen()),
                                icon: const Icon(Icons.menu_book_rounded,
                                    size: 18),
                                label: const Text('Vocabulary'),
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () =>
                                    _open(const DailySentencesScreen()),
                                icon: const Icon(Icons.chat_bubble_rounded,
                                    size: 18),
                                label: const Text('Daily Sentences'),
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () =>
                                    _open(const PronunciationWordsScreen()),
                                icon: const Icon(
                                    Icons.record_voice_over_rounded,
                                    size: 18),
                                label: const Text('Pronunciation'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                else if (visible.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        children: [
                          Icon(
                            Icons.filter_list_off_rounded,
                            size: 38,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No saved items match this filter',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _filter = _FavouriteFilter.all);
                            },
                            child: const Text('Show all saved items'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...visible.map((item) {
                    final speaking = _speakingId == item.id;
                    final fg = isDark
                        ? Color.lerp(item.accent, Colors.white, 0.36)!
                        : item.accent;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color:
                                speaking ? item.accent : colors.outlineVariant,
                            width: speaking ? 1.7 : 1,
                          ),
                        ),
                        child: InkWell(
                          onTap: item.onOpen,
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
                                        color: item.accent.withValues(
                                          alpha: isDark ? 0.24 : 0.12,
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        item.kindLabel.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.6,
                                          color: fg,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    if (item.spokenText != null)
                                      IconButton.filledTonal(
                                        tooltip: 'Listen',
                                        onPressed: () => _speak(item),
                                        style: IconButton.styleFrom(
                                          backgroundColor: speaking
                                              ? item.accent
                                              : item.accent.withValues(
                                                  alpha: isDark ? 0.24 : 0.12,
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
                                    const SizedBox(width: 6),
                                    IconButton(
                                      tooltip: 'Remove from favourites',
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => _removeWithUndo(item),
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        color: colors.error,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontSize: 16.5),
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
                                const SizedBox(height: 5),
                                Text(
                                  item.meaning,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: colors.onSurface),
                                ),
                                if (item.example != null) ...[
                                  const SizedBox(height: 5),
                                  Text(
                                    item.example!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(fontStyle: FontStyle.italic),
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
            ),
          ),
        ),
      ),
    );
  }
}
