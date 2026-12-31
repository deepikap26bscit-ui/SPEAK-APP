import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../data/practice_resources.dart';
import '../data/word_of_the_day_data.dart';
import '../models/practice_resource.dart';
import '../providers/speakora_store.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/resource_card.dart';
import '../widgets/speakora_logo.dart';
import '../widgets/waveform_painter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenResource,
    required this.onOpenAlphabet,
    required this.onOpenVocabulary,
    required this.onOpenPronunciation,
    required this.onOpenWordOfTheDay,
    required this.onOpenListening,
    required this.onOpenSpeaking,
    required this.onOpenGrammar,
    required this.onOpenDailySentences,
    required this.onOpenMcqQuiz,
    required this.onOpenBeginnerActivities,
    required this.onOpenFavourites,
    this.onOpenNotifications,
    this.onOpenSettings,
    required this.onSelectCategory,
    required this.onGoToPracticeTab,
    required this.onNavigateTab,
    required this.onSearchLibrary,
    this.onOpenMenu,
    this.isActive = true,
  });

  final ValueChanged<PracticeResource> onOpenResource;
  final VoidCallback onOpenAlphabet;
  final VoidCallback onOpenVocabulary;
  final VoidCallback onOpenPronunciation;
  final VoidCallback onOpenWordOfTheDay;
  final VoidCallback onOpenListening;
  final VoidCallback onOpenSpeaking;
  final VoidCallback onOpenGrammar;
  final VoidCallback onOpenDailySentences;
  final VoidCallback onOpenMcqQuiz;
  final VoidCallback onOpenBeginnerActivities;
  final VoidCallback onOpenFavourites;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenSettings;
  final ValueChanged<ResourceCategory?> onSelectCategory;
  final ValueChanged<int> onGoToPracticeTab;
  final ValueChanged<int> onNavigateTab;
  final ValueChanged<String> onSearchLibrary;
  final VoidCallback? onOpenMenu;
  final bool isActive;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();
  bool _wotdSpeaking = false;
  Timer? _wotdTimer;

  @override
  void dispose() {
    _wotdTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _speakDailyWord(
    DailyWordEntry entry, {
    required String spokenText,
    double rate = 0.85,
  }) async {
    _wotdTimer?.cancel();
    setState(() => _wotdSpeaking = true);
    SpeakoraScope.of(context).markDailyWordLearned(entry.id);
    await SpeechService.speak(spokenText, rate: rate);
    _wotdTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) {
        setState(() => _wotdSpeaking = false);
      }
    });
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  IconData _themeIcon(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => Icons.light_mode_rounded,
      ThemeMode.dark => Icons.dark_mode_rounded,
      ThemeMode.system => Icons.brightness_auto_rounded,
    };
  }

  String _themeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'Light theme',
      ThemeMode.dark => 'Dark theme',
      ThemeMode.system => 'System theme',
    };
  }

  void _submitSearch([String? value]) {
    final query = (value ?? _searchCtrl.text).trim();
    widget.onSearchLibrary(query);
  }

  void _showBrandSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SpeakoraLogo(size: 46),
              const SizedBox(height: 16),
              Text(
                AppConstants.tagline,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Structured offline practice covering vowels, consonants, word stress, intonation, minimal pairs, and paced tongue twisters — complete with mouth placement guides, personal notes, and progress tracking.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Start Practicing'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final daily = dailyFocusResource();
    final wordOfDay = todayWordOfTheDay();
    final resume = store.continueResource;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isWide = width >= 860;
          final isCompact = width < 520;
          final horizontalPad = width >= 600 ? 28.0 : 18.0;
          final categoryColumns = width >= 540 ? 3 : 2;
          final categorySpacing = 12.0;
          final contentWidth =
              width.clamp(0.0, 1120.0) - (horizontalPad * 2);
          final categoryAspectRatio = _categoryCardAspectRatio(
            contentWidth,
            categoryColumns,
            categorySpacing,
          );

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  14,
                  horizontalPad,
                  32,
                ),
                children: [
                  // ── Header with Navigation Menu Button ──
                  Row(
                    children: [
                      if (widget.onOpenMenu != null) ...[
                        Tooltip(
                          message: 'Open navigation menu',
                          child: IconButton.filledTonal(
                            onPressed: widget.onOpenMenu,
                            style: IconButton.styleFrom(
                              backgroundColor: colors.surface,
                              foregroundColor: colors.onSurface,
                              side: BorderSide(color: colors.outlineVariant),
                            ),
                            icon: const Icon(Icons.menu_rounded, size: 22),
                          ),
                        ),
                        SizedBox(width: isCompact ? 8 : 10),
                      ],
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => _showBrandSheet(context),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: SpeakoraLogo(
                                size: isCompact ? 32 : 38,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (widget.onOpenNotifications != null) ...[
                        Tooltip(
                          message: store.activeRemindersCount > 0
                              ? 'Reminders (${store.activeRemindersCount} active)'
                              : 'Notifications & Reminders',
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              IconButton.filledTonal(
                                onPressed: widget.onOpenNotifications,
                                style: IconButton.styleFrom(
                                  backgroundColor: colors.surface,
                                  foregroundColor:
                                      store.activeRemindersCount > 0
                                          ? colors.primary
                                          : colors.onSurface,
                                  side: BorderSide(
                                    color: colors.outlineVariant,
                                  ),
                                ),
                                icon: Icon(
                                  store.activeRemindersCount > 0
                                      ? Icons.notifications_active_rounded
                                      : Icons.notifications_outlined,
                                  size: 20,
                                ),
                              ),
                              if (store.activeRemindersCount > 0)
                                Positioned(
                                  right: 4,
                                  top: 4,
                                  child: Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: AppColors.coral,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: colors.surface,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (width >= 480) ...[
                        Tooltip(
                          message: _themeLabel(store.themeMode),
                          child: IconButton.filledTonal(
                            onPressed: store.cycleThemeMode,
                            style: IconButton.styleFrom(
                              backgroundColor: colors.surface,
                              foregroundColor: colors.onSurface,
                              side: BorderSide(color: colors.outlineVariant),
                            ),
                            icon: Icon(_themeIcon(store.themeMode), size: 20),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (widget.onOpenSettings != null) ...[
                        Tooltip(
                          message: 'Settings (Sound, Alerts & Theme)',
                          child: IconButton.filledTonal(
                            onPressed: widget.onOpenSettings,
                            style: IconButton.styleFrom(
                              backgroundColor: colors.surface,
                              foregroundColor: colors.onSurface,
                              side: BorderSide(color: colors.outlineVariant),
                            ),
                            icon: const Icon(Icons.settings_outlined, size: 20),
                          ),
                        ),
                        if (width >= 480) const SizedBox(width: 6),
                      ],
                      if (width >= 480)
                        Tooltip(
                          message: 'About SPEAKORA',
                          child: IconButton.filledTonal(
                            onPressed: () => _showBrandSheet(context),
                            style: IconButton.styleFrom(
                              backgroundColor: colors.surface,
                              foregroundColor: colors.primary,
                              side: BorderSide(color: colors.outlineVariant),
                            ),
                            icon: const Icon(Icons.info_outline_rounded, size: 20),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // ── Welcome Hero Banner ──
                  _WelcomeHeroCard(
                    greeting: _greeting(),
                    welcomeTitle: store.currentUser == null
                        ? 'Welcome to ${AppConstants.appName}!'
                        : 'Welcome back, ${store.currentUser!.firstName}!',
                    isWide: width >= 620,
                    isActive: widget.isActive,
                    isDark: isDark,
                    hasSessions: store.recentSessions.isNotEmpty,
                    todayCount: store.todaySessionCount,
                    dailyGoal: store.dailyGoal,
                    dailyProgress: store.dailyGoalProgress,
                    onStart: () => widget.onOpenResource(resume),
                    onBrowseLibrary: () => widget.onSelectCategory(null),
                  ),
                  const SizedBox(height: 16),

                  // ── Quick Search Bar (searches all words, letters & guides) ──
                  TextField(
                    controller: _searchCtrl,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _submitSearch,
                    decoration: InputDecoration(
                      hintText: 'Search English words, IPA, or pronunciation...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: IconButton.filledTonal(
                          tooltip: 'Search words & pronunciation',
                          onPressed: _submitSearch,
                          style: IconButton.styleFrom(
                            backgroundColor: colors.primaryContainer,
                            foregroundColor: colors.onPrimaryContainer,
                          ),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Daily Word of the Day Card (1 new word every day!) ──
                  _WordOfTheDayCard(
                    entry: wordOfDay,
                    dateLabel: formatShortDate(DateTime.now()),
                    isSpeaking: _wotdSpeaking,
                    isLearned: store.isDailyWordLearned(wordOfDay.id),
                    isSaved: store.isDailyWordBookmarked(wordOfDay.id),
                    learnedTotal: store.learnedDailyWordCount,
                    onToggleSaved: () =>
                        store.toggleDailyWordBookmark(wordOfDay.id),
                    onListen: () => _speakDailyWord(
                      wordOfDay,
                      spokenText: wordOfDay.spokenWord,
                    ),
                    onListenSlow: () => _speakDailyWord(
                      wordOfDay,
                      spokenText: wordOfDay.spokenWord,
                      rate: 0.58,
                    ),
                    onListenExample: () => _speakDailyWord(
                      wordOfDay,
                      spokenText: wordOfDay.spokenExample,
                    ),
                    onToggleLearned: () =>
                        store.toggleDailyWordLearned(wordOfDay.id),
                    onOpenHistory: widget.onOpenWordOfTheDay,
                  ),
                  const SizedBox(height: 16),

                  // ── Quick Navigation Menu Strip ──
                  _QuickNavMenu(
                    onOpenAlphabet: widget.onOpenAlphabet,
                    onOpenVocabulary: widget.onOpenVocabulary,
                    onOpenPronunciation: widget.onOpenPronunciation,
                    onOpenListening: widget.onOpenListening,
                    onOpenSpeaking: widget.onOpenSpeaking,
                    onOpenGrammar: widget.onOpenGrammar,
                    onOpenDailySentences: widget.onOpenDailySentences,
                    onOpenMcqQuiz: widget.onOpenMcqQuiz,
                    onOpenBeginnerActivities: widget.onOpenBeginnerActivities,
                    onOpenFavourites: widget.onOpenFavourites,
                    onOpenLibrary: () => widget.onSelectCategory(null),
                    onOpenPairs: () => widget.onGoToPracticeTab(0),
                    onOpenQuiz: () => widget.onGoToPracticeTab(1),
                    onOpenTwisters: () => widget.onGoToPracticeTab(2),
                    onOpenSaved: () => widget.onGoToPracticeTab(3),
                    onOpenProgress: () => widget.onNavigateTab(3),
                  ),
                  const SizedBox(height: 18),

                  // ── Featured A-Z Alphabet, Vocabulary & Pronunciation Cards ──
                  if (width >= 960)
                    Row(
                      children: [
                        Expanded(
                          child: _AlphabetFeatureCard(
                            learnedCount: store.learnedLettersCount,
                            onTap: widget.onOpenAlphabet,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _VocabularyFeatureCard(
                            learnedCount: store.learnedVocabCount,
                            onTap: widget.onOpenVocabulary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PronunciationFeatureCard(
                            learnedCount: store.learnedPronunciationCount,
                            onTap: widget.onOpenPronunciation,
                          ),
                        ),
                      ],
                    )
                  else if (width >= 760) ...[
                    Row(
                      children: [
                        Expanded(
                          child: _AlphabetFeatureCard(
                            learnedCount: store.learnedLettersCount,
                            onTap: widget.onOpenAlphabet,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _VocabularyFeatureCard(
                            learnedCount: store.learnedVocabCount,
                            onTap: widget.onOpenVocabulary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _PronunciationFeatureCard(
                      learnedCount: store.learnedPronunciationCount,
                      onTap: widget.onOpenPronunciation,
                    ),
                  ] else ...[
                    _AlphabetFeatureCard(
                      learnedCount: store.learnedLettersCount,
                      onTap: widget.onOpenAlphabet,
                    ),
                    const SizedBox(height: 12),
                    _VocabularyFeatureCard(
                      learnedCount: store.learnedVocabCount,
                      onTap: widget.onOpenVocabulary,
                    ),
                    const SizedBox(height: 12),
                    _PronunciationFeatureCard(
                      learnedCount: store.learnedPronunciationCount,
                      onTap: widget.onOpenPronunciation,
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (width >= 760)
                    Row(
                      children: [
                        Expanded(
                          child: _ListeningFeatureCard(
                            completedCount: store.completedListeningCount,
                            onTap: widget.onOpenListening,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SpeakingFeatureCard(
                            practicedCount: store.practicedSpeakingCount,
                            onTap: widget.onOpenSpeaking,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _ListeningFeatureCard(
                      completedCount: store.completedListeningCount,
                      onTap: widget.onOpenListening,
                    ),
                    const SizedBox(height: 12),
                    _SpeakingFeatureCard(
                      practicedCount: store.practicedSpeakingCount,
                      onTap: widget.onOpenSpeaking,
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (width >= 760)
                    Row(
                      children: [
                        Expanded(
                          child: _GrammarFeatureCard(
                            completedCount: store.completedGrammarCount,
                            onTap: widget.onOpenGrammar,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DailySentencesFeatureCard(
                            learnedCount: store.learnedDailySentenceCount,
                            onTap: widget.onOpenDailySentences,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _GrammarFeatureCard(
                      completedCount: store.completedGrammarCount,
                      onTap: widget.onOpenGrammar,
                    ),
                    const SizedBox(height: 12),
                    _DailySentencesFeatureCard(
                      learnedCount: store.learnedDailySentenceCount,
                      onTap: widget.onOpenDailySentences,
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (width >= 760)
                    Row(
                      children: [
                        Expanded(
                          child: _McqQuizFeatureCard(
                            bestPercent: store.mcqBestPercent,
                            attempts: store.mcqAttempts,
                            onTap: widget.onOpenMcqQuiz,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _BeginnerActivitiesFeatureCard(
                            completedCount: store.completedActivityCount,
                            onTap: widget.onOpenBeginnerActivities,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _McqQuizFeatureCard(
                      bestPercent: store.mcqBestPercent,
                      attempts: store.mcqAttempts,
                      onTap: widget.onOpenMcqQuiz,
                    ),
                    const SizedBox(height: 12),
                    _BeginnerActivitiesFeatureCard(
                      completedCount: store.completedActivityCount,
                      onTap: widget.onOpenBeginnerActivities,
                    ),
                  ],
                  const SizedBox(height: 20),

                  // ── Momentum Stats (2x2 on narrow phones, 4-across on wide) ──
                  _ResponsiveStatsRow(
                    compact: isCompact,
                    streakDays: store.streakDays,
                    masteredCount: store.masteredCount,
                    bookmarkCount: store.totalFavouritesCount,
                    todayCount: store.todaySessionCount,
                    dailyGoal: store.dailyGoal,
                  ),
                  const SizedBox(height: 26),

                  // ── Learning Categories Grid ──
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Learning Categories',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Explore ${store.allResources.length} organized pronunciation guides by skill.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => widget.onSelectCategory(null),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                        label: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: categoryColumns,
                      crossAxisSpacing: categorySpacing,
                      mainAxisSpacing: categorySpacing,
                      childAspectRatio: categoryAspectRatio,
                    ),
                    itemCount: ResourceCategory.values.length,
                    itemBuilder: (context, index) {
                      final category = ResourceCategory.values[index];
                      final done = store.completedCountInCategory(category);
                      final total = store.totalCountInCategory(category);
                      return _CategoryGridCard(
                        category: category,
                        completed: done,
                        total: total,
                        onTap: () => widget.onSelectCategory(category),
                      );
                    },
                  ),
                  const SizedBox(height: 26),

                  // ── Daily Focus + Practice Modes (side-by-side on wide screens) ──
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: _DailyFocusSection(
                            daily: daily,
                            onOpenResource: widget.onOpenResource,
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          flex: 5,
                          child: _QuickModesSection(
                            onGoToPracticeTab: widget.onGoToPracticeTab,
                            onSelectLibrary: () =>
                                widget.onSelectCategory(null),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _DailyFocusSection(
                      daily: daily,
                      onOpenResource: widget.onOpenResource,
                    ),
                    const SizedBox(height: 24),
                    _QuickModesSection(
                      onGoToPracticeTab: widget.onGoToPracticeTab,
                      onSelectLibrary: () => widget.onSelectCategory(null),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  double _categoryCardAspectRatio(
    double availableWidth,
    int columns,
    double spacing,
  ) {
    final cardWidth = (availableWidth - spacing * (columns - 1)) / columns;
    // Keep card height consistent (~142px) across viewports to prevent clipping.
    final ratio = cardWidth / 146.0;
    return ratio.clamp(1.02, 1.95);
  }
}

class _WelcomeHeroCard extends StatelessWidget {
  const _WelcomeHeroCard({
    required this.greeting,
    required this.welcomeTitle,
    required this.isWide,
    required this.isActive,
    required this.isDark,
    required this.hasSessions,
    required this.todayCount,
    required this.dailyGoal,
    required this.dailyProgress,
    required this.onStart,
    required this.onBrowseLibrary,
  });

  final String greeting;
  final String welcomeTitle;
  final bool isWide;
  final bool isActive;
  final bool isDark;
  final bool hasSessions;
  final int todayCount;
  final int dailyGoal;
  final double dailyProgress;
  final VoidCallback onStart;
  final VoidCallback onBrowseLibrary;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF312E81),
            AppColors.indigo,
            Color(0xFF7C3AED),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.indigo.withValues(alpha: isDark ? 0.24 : 0.26),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -40,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            left: -32,
            bottom: -48,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.coral.withValues(alpha: 0.22),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isWide ? 28 : 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.waving_hand_rounded,
                            color: Color(0xFFFFD3C4),
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            greeting.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    ProgressRing(
                      progress: dailyProgress,
                      size: 54,
                      strokeWidth: 4.5,
                      color: const Color(0xFFFFB4A1),
                      trackColor: Colors.white.withValues(alpha: 0.2),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$todayCount/$dailyGoal',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                            ),
                          ),
                          const Text(
                            'TODAY',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 7,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            welcomeTitle,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isWide ? 31 : 25,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.4,
                              height: 1.12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            AppConstants.tagline,
                            style: TextStyle(
                              color: Color(0xFFF0EEFF),
                              fontSize: 15,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Pick a category below or jump right into a guided speaking drill.',
                            style: TextStyle(
                              color: Color(0xFFD5D2FF),
                              fontSize: 13.5,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isWide) ...[
                      const SizedBox(width: 24),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: AnimatedWaveform(
                          active: isActive,
                          barCount: 12,
                          height: 44,
                          barWidth: 4,
                          spacing: 3.5,
                          color: const Color(0xFFFFCFC2),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: onStart,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.indigo,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: Text(
                        hasSessions ? 'Continue Practice' : 'Start Learning',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: onBrowseLibrary,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.auto_stories_rounded, size: 18),
                      label: const Text(
                        'Explore Library',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (!isWide)
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: AnimatedWaveform(
                          active: isActive,
                          barCount: 7,
                          height: 24,
                          barWidth: 3,
                          spacing: 2.5,
                          color: const Color(0xFFFFCFC2),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WordOfTheDayCard extends StatelessWidget {
  const _WordOfTheDayCard({
    required this.entry,
    required this.dateLabel,
    required this.isSpeaking,
    required this.isLearned,
    required this.isSaved,
    required this.learnedTotal,
    required this.onToggleSaved,
    required this.onListen,
    required this.onListenSlow,
    required this.onListenExample,
    required this.onToggleLearned,
    required this.onOpenHistory,
  });

  final DailyWordEntry entry;
  final String dateLabel;
  final bool isSpeaking;
  final bool isLearned;
  final bool isSaved;
  final int learnedTotal;
  final VoidCallback onToggleSaved;
  final VoidCallback onListen;
  final VoidCallback onListenSlow;
  final VoidCallback onListenExample;
  final VoidCallback onToggleLearned;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = entry.accentColor;
    final fg = isDark ? Color.lerp(accent, Colors.white, 0.36)! : accent;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: accent.withValues(alpha: isDark ? 0.45 : 0.25),
          width: isSpeaking ? 1.8 : 1.1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome_rounded, size: 13, color: fg),
                      const SizedBox(width: 5),
                      Text(
                        'WORD OF THE DAY · $dateLabel',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: fg,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onOpenHistory,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'All 31 ($learnedTotal)',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              entry.partOfSpeech,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${entry.phoneticGuide}  ·  ${entry.ipa}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: fg,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: isSaved ? 'Remove favourite' : 'Save to favourites',
                  visualDensity: VisualDensity.compact,
                  onPressed: onToggleSaved,
                  icon: Icon(
                    isSaved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isSaved ? AppColors.rose : colors.onSurfaceVariant,
                  ),
                ),
                IconButton(
                  tooltip: isLearned ? 'Learned' : 'Mark learned',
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
            const SizedBox(height: 8),
            Text(
              entry.meaning,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                    fontSize: 14.5,
                  ),
            ),
            const SizedBox(height: 8),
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
            if (isSpeaking) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedWaveform(
                    active: true,
                    barCount: 6,
                    height: 16,
                    barWidth: 2.5,
                    spacing: 2,
                    color: accent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Playing audio...',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: onListen,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 9,
                    ),
                  ),
                  icon: const Icon(Icons.volume_up_rounded, size: 18),
                  label: const Text('Listen'),
                ),
                OutlinedButton.icon(
                  onPressed: onListenSlow,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.slow_motion_video_rounded, size: 17),
                  label: const Text('Slow'),
                ),
                OutlinedButton.icon(
                  onPressed: onListenExample,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.record_voice_over_rounded, size: 17),
                  label: const Text('Example'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AlphabetFeatureCard extends StatelessWidget {
  const _AlphabetFeatureCard({
    required this.learnedCount,
    required this.onTap,
  });

  final int learnedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: AppColors.teal.withValues(alpha: isDark ? 0.45 : 0.28),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? <Color>[
                      const Color(0xFF0E3A36),
                      const Color(0xFF1A2247),
                    ]
                  : <Color>[
                      const Color(0xFFE6FAF6),
                      const Color(0xFFEEEDFF),
                    ],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.teal, AppColors.indigo],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Center(
                  child: Text(
                    'A–Z',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'English Alphabet Audio',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.teal.withValues(
                              alpha: isDark ? 0.35 : 0.16,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$learnedCount/26',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF66E2D0)
                                  : AppColors.teal,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Learn A to Z with phonetic pronunciation, examples & speaker buttons.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                child: const Icon(Icons.volume_up_rounded, size: 19),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VocabularyFeatureCard extends StatelessWidget {
  const _VocabularyFeatureCard({
    required this.learnedCount,
    required this.onTap,
  });

  final int learnedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: AppColors.indigo.withValues(alpha: isDark ? 0.45 : 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? <Color>[
                      const Color(0xFF231F54),
                      const Color(0xFF3A1F47),
                    ]
                  : <Color>[
                      const Color(0xFFEEEBFF),
                      const Color(0xFFFDEEE9),
                    ],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.indigo, AppColors.coral],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Vocabulary Builder',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.indigo.withValues(
                              alpha: isDark ? 0.35 : 0.14,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$learnedCount/20',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFFB5B7FF)
                                  : AppColors.indigo,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'English words with meanings, IPA, examples & audio.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.indigo,
                foregroundColor: Colors.white,
                child: Icon(Icons.volume_up_rounded, size: 19),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PronunciationFeatureCard extends StatelessWidget {
  const _PronunciationFeatureCard({
    required this.learnedCount,
    required this.onTap,
  });

  final int learnedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: AppColors.coral.withValues(alpha: isDark ? 0.45 : 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? <Color>[
                      const Color(0xFF47201B),
                      const Color(0xFF3E2B12),
                    ]
                  : <Color>[
                      const Color(0xFFFFEFEA),
                      const Color(0xFFFFF6E5),
                    ],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.coral, AppColors.amber],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.record_voice_over_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Pronunciation Guide',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.coral.withValues(
                              alpha: isDark ? 0.35 : 0.14,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$learnedCount/20',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFFFFB4A1)
                                  : AppColors.coral,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Common tricky words, mistakes to avoid, slow audio & examples.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.coral,
                foregroundColor: Colors.white,
                child: Icon(Icons.volume_up_rounded, size: 19),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListeningFeatureCard extends StatelessWidget {
  const _ListeningFeatureCard({
    required this.completedCount,
    required this.onTap,
  });

  final int completedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: AppColors.sky.withValues(alpha: isDark ? 0.45 : 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? <Color>[
                      const Color(0xFF132D46),
                      const Color(0xFF1F214A),
                    ]
                  : <Color>[
                      const Color(0xFFE7F4FD),
                      const Color(0xFFEEEDFF),
                    ],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.sky, AppColors.indigo],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.headphones_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Listening Practice',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sky.withValues(
                              alpha: isDark ? 0.35 : 0.14,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$completedCount/15',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF81D4FA)
                                  : AppColors.sky,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Guided English audio drills with Play, Pause, Replay & Ear-Training.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.sky,
                foregroundColor: Colors.white,
                child: Icon(Icons.play_arrow_rounded, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpeakingFeatureCard extends StatelessWidget {
  const _SpeakingFeatureCard({
    required this.practicedCount,
    required this.onTap,
  });

  final int practicedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: AppColors.violet.withValues(alpha: isDark ? 0.45 : 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? <Color>[
                      const Color(0xFF2E1A4A),
                      const Color(0xFF471F3A),
                    ]
                  : <Color>[
                      const Color(0xFFF3ECFF),
                      const Color(0xFFFDECF4),
                    ],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.violet, AppColors.rose],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.mic_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Speaking Practice',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.violet.withValues(
                              alpha: isDark ? 0.35 : 0.14,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$practicedCount/15',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFFD6B4FF)
                                  : AppColors.violet,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Speak simple English sentences using your device microphone.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.violet,
                foregroundColor: Colors.white,
                child: Icon(Icons.mic_rounded, size: 19),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrammarFeatureCard extends StatelessWidget {
  const _GrammarFeatureCard({
    required this.completedCount,
    required this.onTap,
  });

  final int completedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: AppColors.amber.withValues(alpha: isDark ? 0.45 : 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? <Color>[
                      const Color(0xFF3E2D12),
                      const Color(0xFF1F2B44),
                    ]
                  : <Color>[
                      const Color(0xFFFFF8E8),
                      const Color(0xFFEDF2FF),
                    ],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.amber, AppColors.indigo],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.rule_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Basic English Grammar',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.amber.withValues(
                              alpha: isDark ? 0.35 : 0.14,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$completedCount/12',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFFFFD180)
                                  : const Color(0xFF9A6008),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Simple explanations, rules, audio examples & quick checks.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.amber,
                foregroundColor: Colors.white,
                child: Icon(Icons.arrow_forward_rounded, size: 19),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailySentencesFeatureCard extends StatelessWidget {
  const _DailySentencesFeatureCard({
    required this.learnedCount,
    required this.onTap,
  });

  final int learnedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: AppColors.teal.withValues(alpha: isDark ? 0.45 : 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? <Color>[
                      const Color(0xFF0E3A36),
                      const Color(0xFF1A2B4C),
                    ]
                  : <Color>[
                      const Color(0xFFE7FAF7),
                      const Color(0xFFEDF4FF),
                    ],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.teal, AppColors.sky],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.chat_bubble_rounded,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Daily-Use Sentences',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.teal.withValues(
                              alpha: isDark ? 0.35 : 0.14,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$learnedCount/20',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF66E2D0)
                                  : AppColors.teal,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Everyday phrases with meanings, pronunciation & reply audio.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                child: Icon(Icons.volume_up_rounded, size: 19),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _McqQuizFeatureCard extends StatelessWidget {
  const _McqQuizFeatureCard({
    required this.bestPercent,
    required this.attempts,
    required this.onTap,
  });

  final int bestPercent;
  final int attempts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: AppColors.indigo.withValues(alpha: isDark ? 0.45 : 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? <Color>[
                      const Color(0xFF1E2250),
                      const Color(0xFF421E34),
                    ]
                  : <Color>[
                      const Color(0xFFEEEDFF),
                      const Color(0xFFFFEDF2),
                    ],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.indigo, AppColors.rose],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.quiz_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Vocabulary & Pronunciation Quiz',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.indigo.withValues(
                              alpha: isDark ? 0.35 : 0.14,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            attempts == 0 ? '16 Qs' : 'Best $bestPercent%',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFFB5B7FF)
                                  : AppColors.indigo,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Multiple-choice questions with instant answers, audio & final score.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.rose,
                foregroundColor: Colors.white,
                child: Icon(Icons.play_arrow_rounded, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BeginnerActivitiesFeatureCard extends StatelessWidget {
  const _BeginnerActivitiesFeatureCard({
    required this.completedCount,
    required this.onTap,
  });

  final int completedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: AppColors.teal.withValues(alpha: isDark ? 0.45 : 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? <Color>[
                      const Color(0xFF133A36),
                      const Color(0xFF2B2D52),
                    ]
                  : <Color>[
                      const Color(0xFFE6FAF5),
                      const Color(0xFFF3F0FF),
                    ],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.teal, AppColors.amber],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.extension_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Beginner Activities',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.teal.withValues(
                              alpha: isDark ? 0.35 : 0.14,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$completedCount/4',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF66E2D0)
                                  : AppColors.teal,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Guided sentence builder, vowel sorter, word match & starter routine.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                child: Icon(Icons.arrow_forward_rounded, size: 19),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickNavMenu extends StatelessWidget {
  const _QuickNavMenu({
    required this.onOpenAlphabet,
    required this.onOpenVocabulary,
    required this.onOpenPronunciation,
    required this.onOpenListening,
    required this.onOpenSpeaking,
    required this.onOpenGrammar,
    required this.onOpenDailySentences,
    required this.onOpenMcqQuiz,
    required this.onOpenBeginnerActivities,
    required this.onOpenFavourites,
    required this.onOpenLibrary,
    required this.onOpenPairs,
    required this.onOpenQuiz,
    required this.onOpenTwisters,
    required this.onOpenSaved,
    required this.onOpenProgress,
  });

  final VoidCallback onOpenAlphabet;
  final VoidCallback onOpenVocabulary;
  final VoidCallback onOpenPronunciation;
  final VoidCallback onOpenListening;
  final VoidCallback onOpenSpeaking;
  final VoidCallback onOpenGrammar;
  final VoidCallback onOpenDailySentences;
  final VoidCallback onOpenMcqQuiz;
  final VoidCallback onOpenBeginnerActivities;
  final VoidCallback onOpenFavourites;
  final VoidCallback onOpenLibrary;
  final VoidCallback onOpenPairs;
  final VoidCallback onOpenQuiz;
  final VoidCallback onOpenTwisters;
  final VoidCallback onOpenSaved;
  final VoidCallback onOpenProgress;

  @override
  Widget build(BuildContext context) {
    final items = <({
      IconData icon,
      String label,
      Color color,
      VoidCallback onTap,
    })>[
      (
        icon: Icons.favorite_rounded,
        label: 'Favourites',
        color: AppColors.rose,
        onTap: onOpenFavourites,
      ),
      (
        icon: Icons.extension_rounded,
        label: 'Activities',
        color: AppColors.teal,
        onTap: onOpenBeginnerActivities,
      ),
      (
        icon: Icons.quiz_rounded,
        label: 'MCQ Quiz',
        color: AppColors.rose,
        onTap: onOpenMcqQuiz,
      ),
      (
        icon: Icons.sort_by_alpha_rounded,
        label: 'A–Z Audio',
        color: AppColors.teal,
        onTap: onOpenAlphabet,
      ),
      (
        icon: Icons.menu_book_rounded,
        label: 'Vocabulary',
        color: AppColors.violet,
        onTap: onOpenVocabulary,
      ),
      (
        icon: Icons.record_voice_over_rounded,
        label: 'Pronunciation',
        color: AppColors.coral,
        onTap: onOpenPronunciation,
      ),
      (
        icon: Icons.headphones_rounded,
        label: 'Listening',
        color: AppColors.sky,
        onTap: onOpenListening,
      ),
      (
        icon: Icons.mic_rounded,
        label: 'Speaking',
        color: AppColors.rose,
        onTap: onOpenSpeaking,
      ),
      (
        icon: Icons.rule_rounded,
        label: 'Grammar',
        color: AppColors.amber,
        onTap: onOpenGrammar,
      ),
      (
        icon: Icons.chat_bubble_rounded,
        label: 'Daily Phrases',
        color: AppColors.teal,
        onTap: onOpenDailySentences,
      ),
      (
        icon: Icons.auto_stories_rounded,
        label: 'Library',
        color: AppColors.indigo,
        onTap: onOpenLibrary,
      ),
      (
        icon: Icons.compare_arrows_rounded,
        label: 'Minimal Pairs',
        color: AppColors.teal,
        onTap: onOpenPairs,
      ),
      (
        icon: Icons.quiz_rounded,
        label: 'Stress Quiz',
        color: AppColors.amber,
        onTap: onOpenQuiz,
      ),
      (
        icon: Icons.speed_rounded,
        label: 'Twisters',
        color: AppColors.rose,
        onTap: onOpenTwisters,
      ),
      (
        icon: Icons.bookmark_rounded,
        label: 'Saved',
        color: AppColors.coral,
        onTap: onOpenSaved,
      ),
      (
        icon: Icons.person_rounded,
        label: 'Profile',
        color: AppColors.sky,
        onTap: onOpenProgress,
      ),
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final iconColor = isDark
              ? Color.lerp(item.color, Colors.white, 0.32)!
              : item.color;
          return Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: item.onTap,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.icon, size: 17, color: iconColor),
                    const SizedBox(width: 7),
                    Text(
                      item.label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: 13,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ResponsiveStatsRow extends StatelessWidget {
  const _ResponsiveStatsRow({
    required this.compact,
    required this.streakDays,
    required this.masteredCount,
    required this.bookmarkCount,
    required this.todayCount,
    required this.dailyGoal,
  });

  final bool compact;
  final int streakDays;
  final int masteredCount;
  final int bookmarkCount;
  final int todayCount;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      _StatTile(
        icon: Icons.local_fire_department_rounded,
        color: AppColors.coral,
        value: '${streakDays}d',
        label: 'Streak',
      ),
      _StatTile(
        icon: Icons.verified_rounded,
        color: AppColors.teal,
        value: '$masteredCount',
        label: 'Mastered',
      ),
      _StatTile(
        icon: Icons.bookmark_rounded,
        color: AppColors.amber,
        value: '$bookmarkCount',
        label: 'Saved',
      ),
      _StatTile(
        icon: Icons.flag_rounded,
        color: AppColors.indigo,
        value: '$todayCount/$dailyGoal',
        label: 'Daily Goal',
      ),
    ];

    if (compact) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: tiles[0]),
              const SizedBox(width: 10),
              Expanded(child: tiles[1]),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: tiles[2]),
              const SizedBox(width: 10),
              Expanded(child: tiles[3]),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: tiles[0]),
        const SizedBox(width: 10),
        Expanded(child: tiles[1]),
        const SizedBox(width: 10),
        Expanded(child: tiles[2]),
        const SizedBox(width: 10),
        Expanded(child: tiles[3]),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 19,
                color: isDark ? Color.lerp(color, Colors.white, 0.34) : color,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryGridCard extends StatelessWidget {
  const _CategoryGridCard({
    required this.category,
    required this.completed,
    required this.total,
    required this.onTap,
  });

  final ResourceCategory category;
  final int completed;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = category.accentColor;
    final fg = isDark ? Color.lerp(accent, Colors.white, 0.35)! : accent;
    final ratio = total == 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(category.icon, size: 20, color: fg),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.2 : 0.09),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$total ${total == 1 ? 'guide' : 'guides'}',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 15,
                    ),
              ),
              const SizedBox(height: 2),
              Expanded(
                child: Text(
                  category.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        height: 1.25,
                      ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 5,
                        backgroundColor: accent.withValues(alpha: 0.14),
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$completed/$total',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: fg,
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

class _DailyFocusSection extends StatelessWidget {
  const _DailyFocusSection({
    required this.daily,
    required this.onOpenResource,
  });

  final PracticeResource daily;
  final ValueChanged<PracticeResource> onOpenResource;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Daily Focus',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'TODAY',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: colors.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ResourceCard(
          resource: daily,
          onTap: () => onOpenResource(daily),
        ),
        const SizedBox(height: 12),
        Card(
          color: colors.surfaceContainerHighest.withValues(
            alpha: isDark ? 0.55 : 0.72,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_rounded,
                  color: AppColors.amber,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Coaching Tip',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        daily.mouthGuide.proTip,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 13.5,
                            ),
                      ),
                    ],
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

class _QuickModesSection extends StatelessWidget {
  const _QuickModesSection({
    required this.onGoToPracticeTab,
    required this.onSelectLibrary,
  });

  final ValueChanged<int> onGoToPracticeTab;
  final VoidCallback onSelectLibrary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Practice Modes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Spacer(),
            TextButton(
              onPressed: onSelectLibrary,
              child: const Text('All'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _QuickModeRow(
          icon: Icons.compare_arrows_rounded,
          title: 'Minimal Pairs',
          subtitle: 'Contrast easily confused sounds side-by-side',
          color: AppColors.teal,
          onTap: () => onGoToPracticeTab(0),
        ),
        const SizedBox(height: 10),
        _QuickModeRow(
          icon: Icons.quiz_rounded,
          title: 'Stress Quiz',
          subtitle: 'Tap the stressed syllable and track your best score',
          color: AppColors.amber,
          onTap: () => onGoToPracticeTab(1),
        ),
        const SizedBox(height: 10),
        _QuickModeRow(
          icon: Icons.speed_rounded,
          title: 'Tongue Twisters',
          subtitle: 'Guided visual pacer from Slow 0.7× to Brisk 1.3×',
          color: AppColors.rose,
          onTap: () => onGoToPracticeTab(2),
        ),
      ],
    );
  }
}

class _QuickModeRow extends StatelessWidget {
  const _QuickModeRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Color.lerp(color, Colors.white, 0.34)! : color;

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
                child: Icon(icon, size: 22, color: fg),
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
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
