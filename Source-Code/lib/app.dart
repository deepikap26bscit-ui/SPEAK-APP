import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'models/practice_resource.dart';
import 'providers/speakora_store.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/practice_hub_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/progress_screen.dart';
import 'theme/app_theme.dart';

class SpeakoraApp extends StatefulWidget {
  const SpeakoraApp({super.key, this.store});

  final SpeakoraStore? store;

  @override
  State<SpeakoraApp> createState() => _SpeakoraAppState();
}

class _SpeakoraAppState extends State<SpeakoraApp> {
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
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _store.themeMode,
            home: const _SpeakoraShell(),
          );
        },
      ),
    );
  }
}

class _SpeakoraShell extends StatefulWidget {
  const _SpeakoraShell();

  @override
  State<_SpeakoraShell> createState() => _SpeakoraShellState();
}

class _SpeakoraShellState extends State<_SpeakoraShell> {
  int _selectedIndex = 0;
  ResourceCategory? _libraryCategory;
  int _libraryCategoryRevision = 0;
  int _practiceSubTab = 0;
  int _practiceSubTabRevision = 0;

  void _openResource(PracticeResource resource) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PracticeScreen(resource: resource),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeScreen(
        onOpenResource: _openResource,
        onSelectCategory: _goToLibraryCategory,
        onGoToPracticeTab: _goToPracticeTab,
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
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: destinations,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories_rounded),
              label: 'Library',
            ),
            NavigationDestination(
              icon: Icon(Icons.graphic_eq_outlined),
              selectedIcon: Icon(Icons.graphic_eq_rounded),
              label: 'Practice',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights_rounded),
              label: 'Progress',
            ),
          ],
        ),
      ),
    );
  }
}
