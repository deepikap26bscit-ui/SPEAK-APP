import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'models/practice_resource.dart';
import 'providers/speakora_store.dart';
import 'screens/alphabet_screen.dart';
import 'screens/beginner_activities_screen.dart';
import 'screens/daily_sentences_screen.dart';
import 'screens/favourites_screen.dart';
import 'screens/grammar_screen.dart';
import 'screens/home_screen.dart';
import 'screens/pronunciation_words_screen.dart';
import 'screens/vocabulary_screen.dart';
import 'screens/library_screen.dart';
import 'screens/listening_practice_screen.dart';
import 'screens/login_screen.dart';
import 'screens/mcq_quiz_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/practice_hub_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/speaking_practice_screen.dart';
import 'screens/word_of_the_day_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/speakora_logo.dart';

class SpeakoraApp extends StatefulWidget {
  const SpeakoraApp({super.key, this.store});

  final SpeakoraStore? store;

  @override
  State<SpeakoraApp> createState() => _SpeakoraAppState();
}

class _SpeakoraAppState extends State<SpeakoraApp> {
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  late final SpeakoraStore _store;
  late final bool _ownsStore;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? SpeakoraStore();
  }

  @override
  void dispose() {
    if (_ownsStore) {
      _store.dispose();
    }
    super.dispose();
  }

  void _handleSignOut() {
    _store.signOut();
    _scaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(
        content: Text('You have been logged out.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SpeakoraScope(
      store: _store,
      child: AnimatedBuilder(
        animation: _store,
        builder: (context, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: _scaffoldMessengerKey,
            theme: AppTheme.lightFor(_store.accentColor),
            darkTheme: AppTheme.darkFor(_store.accentColor),
            themeMode: _store.themeMode,
            builder: (context, child) {
              if (!_store.largeText || child == null) {
                return child ?? const SizedBox.shrink();
              }
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: const TextScaler.linear(1.12),
                ),
                child: child,
              );
            },
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: _store.isSignedIn
                  ? _SpeakoraShell(
                      key: const ValueKey('shell'),
                      onLogout: _handleSignOut,
                    )
                  : const LoginScreen(key: ValueKey('login')),
            ),
          );
        },
      ),
    );
  }
}

class _SpeakoraShell extends StatefulWidget {
  const _SpeakoraShell({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  State<_SpeakoraShell> createState() => _SpeakoraShellState();
}

class _SpeakoraShellState extends State<_SpeakoraShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  int _selectedIndex = 0;
  ResourceCategory? _libraryCategory;
  int _libraryCategoryRevision = 0;
  int _practiceSubTab = 0;
  int _practiceSubTabRevision = 0;

  static const _destinations = <({
    IconData icon,
    IconData selectedIcon,
    String label,
  })>[
    (
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Home',
    ),
    (
      icon: Icons.auto_stories_outlined,
      selectedIcon: Icons.auto_stories_rounded,
      label: 'Library',
    ),
    (
      icon: Icons.graphic_eq_outlined,
      selectedIcon: Icons.graphic_eq_rounded,
      label: 'Practice',
    ),
    (
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  void _openResource(PracticeResource resource) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PracticeScreen(resource: resource),
      ),
    );
  }

  void _openAlphabet() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AlphabetScreen(),
      ),
    );
  }

  void _openVocabulary() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const VocabularyScreen(),
      ),
    );
  }

  void _openPronunciation() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const PronunciationWordsScreen(),
      ),
    );
  }

  void _openWordOfTheDay() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const WordOfTheDayScreen(),
      ),
    );
  }

  void _openListening() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ListeningPracticeScreen(),
      ),
    );
  }

  void _openSpeaking() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SpeakingPracticeScreen(),
      ),
    );
  }

  void _openGrammar() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const GrammarScreen(),
      ),
    );
  }

  void _openDailySentences() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const DailySentencesScreen(),
      ),
    );
  }

  void _openMcqQuiz() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const McqQuizScreen(),
      ),
    );
  }

  void _openBeginnerActivities() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const BeginnerActivitiesScreen(),
      ),
    );
  }

  void _openFavourites() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const FavouritesScreen(),
      ),
    );
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          onLogout: _logoutAndRedirect,
          onOpenNotifications: _openNotifications,
        ),
      ),
    );
  }

  void _openSearch([String initialQuery = '']) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SearchScreen(initialQuery: initialQuery),
      ),
    );
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _goToLibraryCategory(ResourceCategory? category) {
    setState(() {
      _libraryCategory = category;
      _libraryCategoryRevision++;
      _selectedIndex = 1;
    });
  }

  void _goToPracticeTab(int subTab) {
    setState(() {
      _practiceSubTab = subTab;
      _practiceSubTabRevision++;
      _selectedIndex = 2;
    });
  }

  void _logoutAndRedirect() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    widget.onLogout();
  }

  void _openMenuDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final store = SpeakoraScope.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= 720;
        final extendedRail = constraints.maxWidth >= 1040;

        final pages = <Widget>[
          HomeScreen(
            onOpenResource: _openResource,
            onOpenAlphabet: _openAlphabet,
            onOpenVocabulary: _openVocabulary,
            onOpenPronunciation: _openPronunciation,
            onOpenWordOfTheDay: _openWordOfTheDay,
            onOpenListening: _openListening,
            onOpenSpeaking: _openSpeaking,
            onOpenGrammar: _openGrammar,
            onOpenDailySentences: _openDailySentences,
            onOpenMcqQuiz: _openMcqQuiz,
            onOpenBeginnerActivities: _openBeginnerActivities,
            onOpenFavourites: _openFavourites,
            onOpenNotifications: _openNotifications,
            onOpenSettings: _openSettings,
            onSelectCategory: _goToLibraryCategory,
            onGoToPracticeTab: _goToPracticeTab,
            onNavigateTab: _selectTab,
            onSearchLibrary: _openSearch,
            onOpenMenu: useRail ? null : _openMenuDrawer,
            isActive: _selectedIndex == 0,
          ),
          LibraryScreen(
            onOpenResource: _openResource,
            initialCategory: _libraryCategory,
            categoryRevision: _libraryCategoryRevision,
          ),
          PracticeHubScreen(
            onOpenResource: _openResource,
            initialSubTab: _practiceSubTab,
            subTabRevision: _practiceSubTabRevision,
          ),
          ProgressScreen(
            onOpenResource: _openResource,
            onLogout: _logoutAndRedirect,
            onOpenFavourites: _openFavourites,
            onOpenNotifications: _openNotifications,
            onOpenSettings: _openSettings,
          ),
        ];

        final content = IndexedStack(
          index: _selectedIndex,
          children: pages,
        );

        return Scaffold(
          key: _scaffoldKey,
          drawer: useRail
              ? null
              : _SpeakoraDrawer(
                  selectedIndex: _selectedIndex,
                  onSelectTab: (idx) {
                    Navigator.of(context).pop();
                    _selectTab(idx);
                  },
                  onSelectCategory: (cat) {
                    Navigator.of(context).pop();
                    _goToLibraryCategory(cat);
                  },
                  onOpenAlphabet: () {
                    Navigator.of(context).pop();
                    _openAlphabet();
                  },
                  onOpenVocabulary: () {
                    Navigator.of(context).pop();
                    _openVocabulary();
                  },
                  onOpenPronunciation: () {
                    Navigator.of(context).pop();
                    _openPronunciation();
                  },
                  onOpenWordOfTheDay: () {
                    Navigator.of(context).pop();
                    _openWordOfTheDay();
                  },
                  onOpenListening: () {
                    Navigator.of(context).pop();
                    _openListening();
                  },
                  onOpenSpeaking: () {
                    Navigator.of(context).pop();
                    _openSpeaking();
                  },
                  onOpenGrammar: () {
                    Navigator.of(context).pop();
                    _openGrammar();
                  },
                  onOpenDailySentences: () {
                    Navigator.of(context).pop();
                    _openDailySentences();
                  },
                  onOpenMcqQuiz: () {
                    Navigator.of(context).pop();
                    _openMcqQuiz();
                  },
                  onOpenBeginnerActivities: () {
                    Navigator.of(context).pop();
                    _openBeginnerActivities();
                  },
                  onOpenFavourites: () {
                    Navigator.of(context).pop();
                    _openFavourites();
                  },
                  onOpenNotifications: () {
                    Navigator.of(context).pop();
                    _openNotifications();
                  },
                  onOpenSettings: () {
                    Navigator.of(context).pop();
                    _openSettings();
                  },
                  onOpenSearch: () {
                    Navigator.of(context).pop();
                    _openSearch();
                  },
                  onCycleTheme: store.cycleThemeMode,
                  onSignOut: _logoutAndRedirect,
                  themeMode: store.themeMode,
                ),
          body: useRail
              ? Row(
                  children: [
                    SafeArea(
                      right: false,
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border(
                            right: BorderSide(color: colors.outlineVariant),
                          ),
                        ),
                        child: NavigationRail(
                          backgroundColor: colors.surface,
                          extended: extendedRail,
                          selectedIndex: _selectedIndex,
                          onDestinationSelected: _selectTab,
                          leading: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
                            child: SpeakoraLogo(
                              size: 36,
                              showWordmark: extendedRail,
                            ),
                          ),
                          trailing: Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 18),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Tooltip(
                                      message: 'Settings',
                                      child: IconButton(
                                        onPressed: _openSettings,
                                        icon: const Icon(
                                          Icons.settings_outlined,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Tooltip(
                                      message: 'Switch theme',
                                      child: IconButton.filledTonal(
                                        onPressed: store.cycleThemeMode,
                                        icon: Icon(
                                          switch (store.themeMode) {
                                            ThemeMode.light =>
                                              Icons.light_mode_rounded,
                                            ThemeMode.dark =>
                                              Icons.dark_mode_rounded,
                                            ThemeMode.system =>
                                              Icons.brightness_auto_rounded,
                                          },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Tooltip(
                                      message: 'Logout',
                                      child: IconButton(
                                        onPressed: _logoutAndRedirect,
                                        icon: Icon(
                                          Icons.logout_rounded,
                                          color: colors.error,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          destinations: _destinations
                              .map(
                                (d) => NavigationRailDestination(
                                  icon: Icon(d.icon),
                                  selectedIcon: Icon(d.selectedIcon),
                                  label: Text(d.label),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                    Expanded(child: content),
                  ],
                )
              : content,
          bottomNavigationBar: useRail
              ? null
              : Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: colors.outlineVariant),
                    ),
                  ),
                  child: NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _selectTab,
                    destinations: _destinations
                        .map(
                          (d) => NavigationDestination(
                            icon: Icon(d.icon),
                            selectedIcon: Icon(d.selectedIcon),
                            label: d.label,
                          ),
                        )
                        .toList(),
                  ),
                ),
        );
      },
    );
  }
}

class _SpeakoraDrawer extends StatelessWidget {
  const _SpeakoraDrawer({
    required this.selectedIndex,
    required this.onSelectTab,
    required this.onSelectCategory,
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
    required this.onOpenNotifications,
    required this.onOpenSettings,
    required this.onOpenSearch,
    required this.onCycleTheme,
    required this.onSignOut,
    required this.themeMode,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectTab;
  final ValueChanged<ResourceCategory?> onSelectCategory;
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
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenSearch;
  final VoidCallback onCycleTheme;
  final VoidCallback onSignOut;
  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final store = SpeakoraScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final themeLabel = switch (themeMode) {
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
      ThemeMode.system => 'System',
    };
    final user = store.currentUser;

    return Drawer(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF312E81),
                    AppColors.indigo,
                    Color(0xFF7C3AED),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SpeakoraLogo(size: 38, invert: true),
                  const SizedBox(height: 10),
                  const Text(
                    AppConstants.tagline,
                    style: TextStyle(
                      color: Color(0xFFECEBFF),
                      fontSize: 12.5,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (user != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.indigo,
                            child: Text(
                              user.initials,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  user.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Text(
                'NAVIGATION',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
            _DrawerNavTile(
              icon: Icons.home_rounded,
              label: 'Home',
              selected: selectedIndex == 0,
              onTap: () => onSelectTab(0),
            ),
            _DrawerNavTile(
              icon: Icons.search_rounded,
              label: 'Search Words & Sounds',
              selected: false,
              onTap: onOpenSearch,
            ),
            _DrawerNavTile(
              icon: Icons.favorite_rounded,
              label: 'Saved Favourites',
              selected: false,
              trailingText: '${store.totalFavouritesCount}',
              onTap: onOpenFavourites,
            ),
            _DrawerNavTile(
              icon: store.activeRemindersCount > 0
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_outlined,
              label: 'Notifications & Reminders',
              selected: false,
              trailingText: '${store.activeRemindersCount}/3',
              onTap: onOpenNotifications,
            ),
            _DrawerNavTile(
              icon: Icons.settings_rounded,
              label: 'Settings (Sound & Theme)',
              selected: false,
              onTap: onOpenSettings,
            ),
            _DrawerNavTile(
              icon: Icons.auto_awesome_rounded,
              label: 'Word of the Day',
              selected: false,
              trailingText: '31',
              onTap: onOpenWordOfTheDay,
            ),
            _DrawerNavTile(
              icon: Icons.sort_by_alpha_rounded,
              label: 'A–Z Alphabet Audio',
              selected: false,
              trailingText: '26',
              onTap: onOpenAlphabet,
            ),
            _DrawerNavTile(
              icon: Icons.menu_book_rounded,
              label: 'Vocabulary Builder',
              selected: false,
              trailingText: '20',
              onTap: onOpenVocabulary,
            ),
            _DrawerNavTile(
              icon: Icons.record_voice_over_rounded,
              label: 'Pronunciation Guide',
              selected: false,
              trailingText: '20',
              onTap: onOpenPronunciation,
            ),
            _DrawerNavTile(
              icon: Icons.headphones_rounded,
              label: 'Listening Practice',
              selected: false,
              trailingText: '15',
              onTap: onOpenListening,
            ),
            _DrawerNavTile(
              icon: Icons.mic_rounded,
              label: 'Speaking Practice',
              selected: false,
              trailingText: '15',
              onTap: onOpenSpeaking,
            ),
            _DrawerNavTile(
              icon: Icons.rule_rounded,
              label: 'Basic Grammar',
              selected: false,
              trailingText: '12',
              onTap: onOpenGrammar,
            ),
            _DrawerNavTile(
              icon: Icons.chat_bubble_rounded,
              label: 'Daily-Use Sentences',
              selected: false,
              trailingText: '20',
              onTap: onOpenDailySentences,
            ),
            _DrawerNavTile(
              icon: Icons.quiz_rounded,
              label: 'MCQ Quiz (Vocab & Pron.)',
              selected: false,
              trailingText: '16',
              onTap: onOpenMcqQuiz,
            ),
            _DrawerNavTile(
              icon: Icons.extension_rounded,
              label: 'Beginner Activities',
              selected: false,
              trailingText: '4',
              onTap: onOpenBeginnerActivities,
            ),
            _DrawerNavTile(
              icon: Icons.auto_stories_rounded,
              label: 'Resource Library',
              selected: selectedIndex == 1,
              trailingText: '${store.allResources.length}',
              onTap: () => onSelectTab(1),
            ),
            _DrawerNavTile(
              icon: Icons.graphic_eq_rounded,
              label: 'Practice Studio',
              selected: selectedIndex == 2,
              onTap: () => onSelectTab(2),
            ),
            _DrawerNavTile(
              icon: Icons.person_rounded,
              label: 'Profile & Settings',
              selected: selectedIndex == 3,
              onTap: () => onSelectTab(3),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Text(
                'LEARNING CATEGORIES',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
            ...ResourceCategory.values.map((category) {
              final accent = category.accentColor;
              final count = store.totalCountInCategory(category);
              return ListTile(
                dense: true,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    category.icon,
                    size: 16,
                    color: isDark
                        ? Color.lerp(accent, Colors.white, 0.35)
                        : accent,
                  ),
                ),
                title: Text(
                  category.label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: 13.5,
                      ),
                ),
                trailing: Text(
                  '$count',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                onTap: () => onSelectCategory(category),
              );
            }),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: Icon(
                switch (themeMode) {
                  ThemeMode.light => Icons.light_mode_rounded,
                  ThemeMode.dark => Icons.dark_mode_rounded,
                  ThemeMode.system => Icons.brightness_auto_rounded,
                },
                color: colors.primary,
              ),
              title: Text(
                'Theme: $themeLabel',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              trailing: const Icon(Icons.swap_horiz_rounded, size: 18),
              onTap: onCycleTheme,
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: Icon(Icons.logout_rounded, color: colors.error),
              title: Text(
                'Logout',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.error,
                    ),
              ),
              onTap: () {
                Navigator.of(context).pop();
                onSignOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  const _DrawerNavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailingText,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      selected: selected,
      selectedTileColor: colors.primaryContainer.withValues(alpha: 0.65),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Icon(
        icon,
        color: selected ? colors.primary : colors.onSurfaceVariant,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? colors.primary : colors.onSurface,
        ),
      ),
      trailing: trailingText == null
          ? null
          : Text(
              trailingText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
      onTap: onTap,
    );
  }
}
