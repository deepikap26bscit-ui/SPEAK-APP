import 'package:material_ui/material_ui.dart';

import '../data/daily_sentences_data.dart';
import '../data/grammar_data.dart';
import '../data/listening_data.dart';
import '../data/mcq_quiz_data.dart';
import '../data/pronunciation_words_data.dart';
import '../data/speaking_sentences_data.dart';
import '../data/vocabulary_data.dart';
import '../data/word_of_the_day_data.dart';
import '../models/practice_resource.dart';
import '../providers/speakora_store.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_resource_sheet.dart';
import '../widgets/resource_card.dart';
import 'alphabet_screen.dart';
import 'beginner_activities_screen.dart';
import 'daily_sentences_screen.dart';
import 'grammar_screen.dart';
import 'listening_practice_screen.dart';
import 'mcq_quiz_screen.dart';
import 'pronunciation_words_screen.dart';
import 'speaking_practice_screen.dart';
import 'vocabulary_screen.dart';
import 'word_of_the_day_screen.dart';

enum ResourcePillar {
  all,
  vocabulary,
  pronunciation,
  grammar,
  speaking;

  String get label => switch (this) {
        ResourcePillar.all => 'All',
        ResourcePillar.vocabulary => 'Vocabulary',
        ResourcePillar.pronunciation => 'Pronunciation',
        ResourcePillar.grammar => 'Grammar',
        ResourcePillar.speaking => 'Speaking',
      };

  String get description => switch (this) {
        ResourcePillar.all => 'Every organized learning resource',
        ResourcePillar.vocabulary => 'Words, meanings, daily word & quiz',
        ResourcePillar.pronunciation => 'A–Z audio, tricky words & sound guides',
        ResourcePillar.grammar => 'Rules, tenses, examples & checks',
        ResourcePillar.speaking => 'Mic practice, daily phrases & listening',
      };

  IconData get icon => switch (this) {
        ResourcePillar.all => Icons.grid_view_rounded,
        ResourcePillar.vocabulary => Icons.menu_book_rounded,
        ResourcePillar.pronunciation => Icons.record_voice_over_rounded,
        ResourcePillar.grammar => Icons.rule_rounded,
        ResourcePillar.speaking => Icons.mic_rounded,
      };

  Color get accentColor => switch (this) {
        ResourcePillar.all => AppColors.indigo,
        ResourcePillar.vocabulary => AppColors.violet,
        ResourcePillar.pronunciation => AppColors.coral,
        ResourcePillar.grammar => AppColors.amber,
        ResourcePillar.speaking => AppColors.teal,
      };
}

enum _SortOption {
  recommended,
  alphabetical,
  shortest;

  String get label => switch (this) {
        _SortOption.recommended => 'Recommended',
        _SortOption.alphabetical => 'A – Z',
        _SortOption.shortest => 'Shortest first',
      };
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.onOpenResource,
    this.initialCategory,
    this.categoryRevision = 0,
    this.initialSearchQuery = '',
    this.searchRevision = 0,
  });

  final ValueChanged<PracticeResource> onOpenResource;
  final ResourceCategory? initialCategory;
  final int categoryRevision;
  final String initialSearchQuery;
  final int searchRevision;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _searchCtrl = TextEditingController();
  ResourcePillar _selectedPillar = ResourcePillar.all;
  ResourceCategory? _selectedCategory;
  DifficultyLevel? _selectedLevel;
  bool _savedOnly = false;
  _SortOption _sort = _SortOption.recommended;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    if (_selectedCategory != null) {
      _selectedPillar = ResourcePillar.pronunciation;
    }
    if (widget.initialSearchQuery.isNotEmpty) {
      _searchCtrl.text = widget.initialSearchQuery;
    }
  }

  @override
  void didUpdateWidget(covariant LibraryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.categoryRevision != oldWidget.categoryRevision) {
      setState(() {
        _selectedCategory = widget.initialCategory;
        _selectedPillar = widget.initialCategory == null
            ? ResourcePillar.all
            : ResourcePillar.pronunciation;
        _savedOnly = false;
      });
    }
    if (widget.searchRevision != oldWidget.searchRevision) {
      setState(() {
        _searchCtrl.text = widget.initialSearchQuery;
        _selectedCategory = null;
        _selectedLevel = null;
        _savedOnly = false;
        _selectedPillar = ResourcePillar.pronunciation;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    SpeechService.stop();
    super.dispose();
  }

  void _open(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  void _clearFilters() {
    setState(() {
      _searchCtrl.clear();
      _selectedCategory = null;
      _selectedLevel = null;
      _savedOnly = false;
      _sort = _SortOption.recommended;
    });
  }

  List<PracticeResource> _filteredGuides(SpeakoraStore store) {
    final query = _searchCtrl.text.trim().toLowerCase();
    final items = store.allResources.where((item) {
      if (_selectedCategory != null && item.category != _selectedCategory) {
        return false;
      }
      if (_selectedLevel != null && item.level != _selectedLevel) {
        return false;
      }
      if (_savedOnly && !store.isBookmarked(item.id)) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack = <String>[
          item.title,
          item.subtitle,
          item.ipaSymbol,
          item.category.label,
          item.level.label,
          ...item.tags,
          ...item.words.map((w) => w.word),
        ].join(' ').toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case _SortOption.alphabetical:
        items.sort((a, b) => a.title.compareTo(b.title));
      case _SortOption.shortest:
        items.sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
      case _SortOption.recommended:
        break;
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = _searchCtrl.text.trim().toLowerCase();

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final horizontalPad = width >= 600 ? 28.0 : 18.0;
          final pillarCols = width >= 780 ? 4 : 2;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  16,
                  horizontalPad,
                  28,
                ),
                children: [
                  // Header
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Resource Library',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Organized into Vocabulary, Pronunciation, Grammar & Speaking',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonalIcon(
                        onPressed: () => showAddResourceSheet(context),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 4 Core Pillar Selector Chips
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: ResourcePillar.values.map((pillar) {
                        final selected = _selectedPillar == pillar;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            avatar: Icon(
                              pillar.icon,
                              size: 16,
                              color:
                                  selected ? Colors.white : pillar.accentColor,
                            ),
                            label: Text(pillar.label),
                            selected: selected,
                            onSelected: (_) => setState(() {
                              _selectedPillar = pillar;
                              if (pillar != ResourcePillar.pronunciation) {
                                _selectedCategory = null;
                              }
                            }),
                            showCheckmark: false,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4 Clickable Pillar Cards when browsing All
                  if (_selectedPillar == ResourcePillar.all) ...[
                    Text(
                      'Browse by Category',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: pillarCols,
                      crossAxisSpacing: 11,
                      mainAxisSpacing: 11,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: pillarCols == 4 ? 1.15 : 1.38,
                      children: [
                        _PillarCard(
                          pillar: ResourcePillar.vocabulary,
                          countText:
                              '${vocabularyEntries.length + dailyWordEntries.length} words',
                          progress:
                              (store.learnedVocabCount + store.learnedDailyWordCount) /
                                  (vocabularyEntries.length + dailyWordEntries.length),
                          onTap: () => setState(
                            () => _selectedPillar = ResourcePillar.vocabulary,
                          ),
                        ),
                        _PillarCard(
                          pillar: ResourcePillar.pronunciation,
                          countText:
                              '${pronunciationWordEntries.length + 26 + store.allResources.length} items',
                          progress: (store.learnedPronunciationCount +
                                  store.learnedLettersCount) /
                              (pronunciationWordEntries.length + 26),
                          onTap: () => setState(
                            () => _selectedPillar = ResourcePillar.pronunciation,
                          ),
                        ),
                        _PillarCard(
                          pillar: ResourcePillar.grammar,
                          countText: '${grammarLessons.length} lessons',
                          progress:
                              store.completedGrammarCount / grammarLessons.length,
                          onTap: () => setState(
                            () => _selectedPillar = ResourcePillar.grammar,
                          ),
                        ),
                        _PillarCard(
                          pillar: ResourcePillar.speaking,
                          countText:
                              '${speakingSentences.length + dailySentenceEntries.length + listeningTracks.length} drills',
                          progress: (store.practicedSpeakingCount +
                                  store.learnedDailySentenceCount +
                                  store.completedListeningCount) /
                              (speakingSentences.length +
                                  dailySentenceEntries.length +
                                  listeningTracks.length),
                          onTap: () => setState(
                            () => _selectedPillar = ResourcePillar.speaking,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                  ],

                  // Pillar-specific content views
                  if (_selectedPillar == ResourcePillar.vocabulary)
                    ..._buildVocabularySection(context, store, isDark, query)
                  else if (_selectedPillar == ResourcePillar.grammar)
                    ..._buildGrammarSection(context, store, isDark, query)
                  else if (_selectedPillar == ResourcePillar.speaking)
                    ..._buildSpeakingSection(context, store, isDark, query)
                  else
                    ..._buildPronunciationSection(
                      context,
                      store,
                      colors,
                      isDark,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── 1. VOCABULARY CONTENT ─────────────────────────────────────────────────
  List<Widget> _buildVocabularySection(
    BuildContext context,
    SpeakoraStore store,
    bool isDark,
    String query,
  ) {
    final matchingWords = vocabularyEntries.where((w) {
      if (query.isEmpty) return true;
      return '${w.word} ${w.meaning} ${w.phoneticGuide} ${w.synonyms.join(' ')}'
          .toLowerCase()
          .contains(query);
    }).toList();

    return <Widget>[
      _SectionHeaderBar(
        pillar: ResourcePillar.vocabulary,
        subtitle: 'Build word power with meanings, pronunciation & daily words.',
      ),
      const SizedBox(height: 12),
      _ResourceLinkTile(
        icon: Icons.menu_book_rounded,
        title: 'Vocabulary Builder',
        subtitle:
            '20 everyday, academic, workplace & travel words with audio',
        badge: '${store.learnedVocabCount}/20',
        color: AppColors.violet,
        onTap: () => _open(const VocabularyScreen()),
      ),
      const SizedBox(height: 10),
      _ResourceLinkTile(
        icon: Icons.auto_awesome_rounded,
        title: 'Word of the Day',
        subtitle: '31 rotating daily words with meanings & audio playback',
        badge: '${store.learnedDailyWordCount}/31',
        color: AppColors.amber,
        onTap: () => _open(const WordOfTheDayScreen()),
      ),
      const SizedBox(height: 10),
      _ResourceLinkTile(
        icon: Icons.quiz_rounded,
        title: 'Vocabulary MCQ Quiz',
        subtitle: 'Test meanings and synonyms with instant score review',
        badge: '8 Qs',
        color: AppColors.indigo,
        onTap: () => _open(const McqQuizScreen(initialTopic: McqTopic.vocabulary)),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _searchCtrl,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: 'Filter vocabulary words...',
          prefixIcon: Icon(Icons.search_rounded),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        'Vocabulary Words (${matchingWords.length})',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 10),
      ...matchingWords.map((word) {
        final fg = isDark
            ? Color.lerp(word.accentColor, Colors.white, 0.35)!
            : word.accentColor;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              onTap: () => _open(const VocabularyScreen()),
              title: Text(
                word.word,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text(
                '${word.phoneticGuide} · ${word.ipa}\n${word.meaning}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              isThreeLine: true,
              trailing: IconButton.filledTonal(
                tooltip: 'Listen to ${word.word}',
                onPressed: () => SpeechService.speak(word.word, rate: 0.85),
                style: IconButton.styleFrom(
                  backgroundColor:
                      word.accentColor.withValues(alpha: isDark ? 0.25 : 0.12),
                  foregroundColor: fg,
                ),
                icon: const Icon(Icons.volume_up_rounded, size: 19),
              ),
            ),
          ),
        );
      }),
    ];
  }

  // ── 2. GRAMMAR CONTENT ────────────────────────────────────────────────────
  List<Widget> _buildGrammarSection(
    BuildContext context,
    SpeakoraStore store,
    bool isDark,
    String query,
  ) {
    final matchingLessons = grammarLessons.where((lesson) {
      if (query.isEmpty) return true;
      return '${lesson.title} ${lesson.summary} ${lesson.formulaBadge} ${lesson.category.label}'
          .toLowerCase()
          .contains(query);
    }).toList();

    return <Widget>[
      _SectionHeaderBar(
        pillar: ResourcePillar.grammar,
        subtitle: 'Simple explanations, easy rules, examples & quick checks.',
      ),
      const SizedBox(height: 12),
      _ResourceLinkTile(
        icon: Icons.rule_rounded,
        title: 'Basic English Grammar Hub',
        subtitle: 'All 12 lessons with plain-English rules & audio examples',
        badge: '${store.completedGrammarCount}/12',
        color: AppColors.amber,
        onTap: () => _open(const GrammarScreen()),
      ),
      const SizedBox(height: 10),
      _ResourceLinkTile(
        icon: Icons.extension_rounded,
        title: 'Sentence Builder Activity',
        subtitle: 'Arrange word tiles into correct beginner English sentences',
        badge: '5 puzzles',
        color: AppColors.teal,
        onTap: () => _open(const BeginnerActivitiesScreen()),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _searchCtrl,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: 'Filter grammar lessons (tense, articles, plural)...',
          prefixIcon: Icon(Icons.search_rounded),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        'All Grammar Lessons (${matchingLessons.length})',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 10),
      ...matchingLessons.map((lesson) {
        final globalIdx = grammarLessons.indexWhere((l) => l.id == lesson.id);
        final done = store.isGrammarCompleted(lesson.id);
        final fg = isDark
            ? Color.lerp(lesson.accentColor, Colors.white, 0.35)!
            : lesson.accentColor;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              onTap: () => _open(GrammarLessonScreen(initialIndex: globalIdx)),
              leading: CircleAvatar(
                backgroundColor:
                    lesson.accentColor.withValues(alpha: isDark ? 0.24 : 0.12),
                foregroundColor: fg,
                child: Icon(lesson.category.icon, size: 19),
              ),
              title: Text(
                lesson.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text(
                '${lesson.formulaBadge} · ${lesson.summary}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              trailing: done
                  ? const Icon(Icons.check_circle_rounded, color: AppColors.teal)
                  : const Icon(Icons.chevron_right_rounded),
            ),
          ),
        );
      }),
    ];
  }

  // ── 3. SPEAKING CONTENT ───────────────────────────────────────────────────
  List<Widget> _buildSpeakingSection(
    BuildContext context,
    SpeakoraStore store,
    bool isDark,
    String query,
  ) {
    final matchingPhrases = dailySentenceEntries.where((entry) {
      if (query.isEmpty) return true;
      return '${entry.sentence} ${entry.meaning} ${entry.pronunciationGuide}'
          .toLowerCase()
          .contains(query);
    }).toList();

    return <Widget>[
      _SectionHeaderBar(
        pillar: ResourcePillar.speaking,
        subtitle: 'Microphone speaking, daily-use phrases & listening drills.',
      ),
      const SizedBox(height: 12),
      _ResourceLinkTile(
        icon: Icons.mic_rounded,
        title: 'Speaking Practice (Microphone)',
        subtitle: 'Read 15 simple sentences aloud with instant word accuracy',
        badge: '${store.practicedSpeakingCount}/15',
        color: AppColors.violet,
        onTap: () => _open(const SpeakingPracticeScreen()),
      ),
      const SizedBox(height: 10),
      _ResourceLinkTile(
        icon: Icons.chat_bubble_rounded,
        title: 'Daily-Use English Sentences',
        subtitle: '20 polite everyday phrases with meanings, replies & audio',
        badge: '${store.learnedDailySentenceCount}/20',
        color: AppColors.teal,
        onTap: () => _open(const DailySentencesScreen()),
      ),
      const SizedBox(height: 10),
      _ResourceLinkTile(
        icon: Icons.headphones_rounded,
        title: 'Listening Practice',
        subtitle: '15 guided audio drills with Play, Pause & Replay controls',
        badge: '${store.completedListeningCount}/15',
        color: AppColors.sky,
        onTap: () => _open(const ListeningPracticeScreen()),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _searchCtrl,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: 'Filter daily-use speaking phrases...',
          prefixIcon: Icon(Icons.search_rounded),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        'Daily-Use Speaking Phrases (${matchingPhrases.length})',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 10),
      ...matchingPhrases.map((item) {
        final fg = isDark
            ? Color.lerp(item.accentColor, Colors.white, 0.35)!
            : item.accentColor;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              onTap: () => _open(const DailySentencesScreen()),
              title: Text(
                item.sentence,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 14.5,
                    ),
              ),
              subtitle: Text(
                '${item.pronunciationGuide}\n${item.meaning}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              isThreeLine: true,
              trailing: IconButton.filledTonal(
                tooltip: 'Listen',
                onPressed: () => SpeechService.speak(item.sentence, rate: 0.85),
                style: IconButton.styleFrom(
                  backgroundColor:
                      item.accentColor.withValues(alpha: isDark ? 0.25 : 0.12),
                  foregroundColor: fg,
                ),
                icon: const Icon(Icons.volume_up_rounded, size: 19),
              ),
            ),
          ),
        );
      }),
    ];
  }

  // ── 4. PRONUNCIATION (AND ALL GUIDES) ─────────────────────────────────────
  List<Widget> _buildPronunciationSection(
    BuildContext context,
    SpeakoraStore store,
    ColorScheme colors,
    bool isDark,
  ) {
    final results = _filteredGuides(store);
    final hasFilters = _selectedCategory != null ||
        _selectedLevel != null ||
        _savedOnly ||
        _searchCtrl.text.trim().isNotEmpty;

    return <Widget>[
      if (_selectedPillar == ResourcePillar.pronunciation) ...[
        _SectionHeaderBar(
          pillar: ResourcePillar.pronunciation,
          subtitle: 'Master English sounds, A–Z audio & commonly mispronounced words.',
        ),
        const SizedBox(height: 12),
        _ResourceLinkTile(
          icon: Icons.record_voice_over_rounded,
          title: 'Pronunciation Guide (Tricky Words)',
          subtitle: '20 commonly mispronounced words with mistakes to avoid & audio',
          badge: '${store.learnedPronunciationCount}/20',
          color: AppColors.coral,
          onTap: () => _open(const PronunciationWordsScreen()),
        ),
        const SizedBox(height: 10),
        _ResourceLinkTile(
          icon: Icons.sort_by_alpha_rounded,
          title: 'English Alphabet Audio (A–Z)',
          subtitle: 'All 26 letters with IPA, examples & speaker buttons',
          badge: '${store.learnedLettersCount}/26',
          color: AppColors.teal,
          onTap: () => _open(const AlphabetScreen()),
        ),
        const SizedBox(height: 10),
        _ResourceLinkTile(
          icon: Icons.quiz_rounded,
          title: 'Pronunciation MCQ Quiz',
          subtitle: 'Test silent letters, stress & tricky sounds',
          badge: '8 Qs',
          color: AppColors.indigo,
          onTap: () =>
              _open(const McqQuizScreen(initialTopic: McqTopic.pronunciation)),
        ),
        const SizedBox(height: 18),
      ],

      // Search box
      TextField(
        controller: _searchCtrl,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Search pronunciation guides, IPA, or sounds...',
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

      // Sound sub-category chips
      SizedBox(
        height: 40,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: const Text('All Sounds'),
                selected: _selectedCategory == null,
                onSelected: (_) => setState(() => _selectedCategory = null),
                showCheckmark: false,
              ),
            ),
            ...ResourceCategory.values.map((category) {
              final selected = _selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  avatar: Icon(
                    category.icon,
                    size: 15,
                    color: selected ? Colors.white : category.accentColor,
                  ),
                  label: Text(category.shortLabel),
                  selected: selected,
                  onSelected: (_) => setState(
                    () => _selectedCategory = selected ? null : category,
                  ),
                  showCheckmark: false,
                ),
              );
            }),
          ],
        ),
      ),
      const SizedBox(height: 10),

      // Level, Saved & Sort controls
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            FilterChip(
              avatar: Icon(
                _savedOnly
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                size: 15,
                color: _savedOnly ? Colors.white : colors.secondary,
              ),
              label: const Text('Saved'),
              selected: _savedOnly,
              onSelected: (value) => setState(() => _savedOnly = value),
              showCheckmark: false,
            ),
            const SizedBox(width: 8),
            ...DifficultyLevel.values.map((level) {
              final selected = _selectedLevel == level;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(level.label),
                  selected: selected,
                  onSelected: (_) =>
                      setState(() => _selectedLevel = selected ? null : level),
                  showCheckmark: false,
                ),
              );
            }),
            PopupMenuButton<_SortOption>(
              initialValue: _sort,
              tooltip: 'Sort resources',
              onSelected: (value) => setState(() => _sort = value),
              itemBuilder: (context) => _SortOption.values
                  .map(
                    (opt) => PopupMenuItem<_SortOption>(
                      value: opt,
                      child: Row(
                        children: [
                          if (opt == _sort)
                            Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: colors.primary,
                            )
                          else
                            const SizedBox(width: 18),
                          const SizedBox(width: 8),
                          Text(opt.label),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sort_rounded,
                      size: 16,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _sort.label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.onSurface,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),

      Row(
        children: [
          Text(
            _selectedCategory == null
                ? 'Pronunciation Guides'
                : _selectedCategory!.label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${results.length}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
            ),
          ),
          const Spacer(),
          if (hasFilters)
            TextButton(
              onPressed: _clearFilters,
              child: const Text('Clear'),
            ),
        ],
      ),
      const SizedBox(height: 10),

      if (results.isEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
            child: Column(
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 40,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: 10),
                Text(
                  'No matching guides',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _clearFilters,
                  child: const Text('Reset Filters'),
                ),
              ],
            ),
          ),
        )
      else
        ...results.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ResourceCard(
              resource: item,
              onTap: () => widget.onOpenResource(item),
            ),
          ),
        ),
    ];
  }
}

class _PillarCard extends StatelessWidget {
  const _PillarCard({
    required this.pillar,
    required this.countText,
    required this.progress,
    required this.onTap,
  });

  final ResourcePillar pillar;
  final String countText;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = pillar.accentColor;
    final fg = isDark ? Color.lerp(accent, Colors.white, 0.36)! : accent;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: accent.withValues(alpha: isDark ? 0.38 : 0.2)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.25 : 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(pillar.icon, size: 20, color: fg),
                  ),
                  const Spacer(),
                  Icon(Icons.arrow_forward_rounded, size: 17, color: fg),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pillar.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    countText,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor: accent.withValues(alpha: 0.14),
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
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

class _SectionHeaderBar extends StatelessWidget {
  const _SectionHeaderBar({
    required this.pillar,
    required this.subtitle,
  });

  final ResourcePillar pillar;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = pillar.accentColor;
    final deep = Color.lerp(accent, const Color(0xFF171625), 0.35)!;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [deep, accent],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: isDark ? 0.16 : 0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(pillar.icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pillar.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xECFFFFFF),
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResourceLinkTile extends StatelessWidget {
  const _ResourceLinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Color.lerp(color, Colors.white, 0.36)! : color;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: fg, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
