import 'package:flutter_test/flutter_test.dart';
import 'package:speakora/app.dart';
import 'package:speakora/core/app_constants.dart';
import 'package:speakora/providers/speakora_store.dart';

void main() {
  testWidgets('SPEAKORA shell renders brand, tagline, and 4 navigation tabs',
      (tester) async {
    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    expect(find.text(AppConstants.appName), findsWidgets);
    expect(find.text(AppConstants.tagline), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
  });

  testWidgets('Library tab displays organized pronunciation categories',
      (tester) async {
    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    await tester.tap(find.text('Library'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Resource Library'), findsOneWidget);
    expect(find.text('Browse by Category'), findsOneWidget);
    expect(find.text('18 organized pronunciation guides'), findsOneWidget);
  });

  testWidgets('Practice Studio opens Stress Quiz sub-tab', (tester) async {
    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    await tester.tap(find.text('Practice'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Practice Studio'), findsOneWidget);
    await tester.tap(find.text('Quiz'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Tap the primary stressed syllable'), findsOneWidget);
  });

  testWidgets('Progress tab renders mastery level and preferences',
      (tester) async {
    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    await tester.tap(find.text('Progress'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Your Progress'), findsOneWidget);
    expect(find.text('Sound Explorer'), findsOneWidget);
    expect(find.text('Last 7 Days'), findsOneWidget);
  });
}
