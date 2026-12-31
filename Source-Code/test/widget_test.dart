import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speakora/app.dart';
import 'package:speakora/core/app_constants.dart';
import 'package:speakora/providers/speakora_store.dart';

void main() {
  testWidgets(
      'SPEAKORA homepage renders welcome message, tagline, categories, and menu',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    expect(find.text('Welcome to ${AppConstants.appName}!'), findsOneWidget);
    expect(find.text(AppConstants.tagline), findsOneWidget);
    expect(find.text('Learning Categories'), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Library'), findsWidgets);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Progress'), findsWidgets);
  });

  testWidgets('Wide tablet viewport switches to NavigationRail cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Welcome to ${AppConstants.appName}!'), findsOneWidget);
    expect(find.text('Learning Categories'), findsOneWidget);
  });

  testWidgets('Navigation menu drawer opens and lists learning categories',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('LEARNING CATEGORIES'), findsOneWidget);
    expect(find.text('Vowels'), findsWidgets);
    expect(find.text('Tongue Twisters'), findsWidgets);
  });

  testWidgets('Library tab displays organized pronunciation categories',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    await tester.tap(find.byType(NavigationDestination).at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Resource Library'), findsOneWidget);
    expect(find.text('Browse by Category'), findsOneWidget);
    expect(find.text('18 organized pronunciation guides'), findsOneWidget);
  });

  testWidgets('Practice Studio opens Stress Quiz sub-tab', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    await tester.tap(find.byType(NavigationDestination).at(2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Practice Studio'), findsOneWidget);
    await tester.tap(find.text('Quiz'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Tap the primary stressed syllable'), findsOneWidget);
  });
}
