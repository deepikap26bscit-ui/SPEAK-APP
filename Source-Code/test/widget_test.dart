import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speakora/app.dart';
import 'package:speakora/core/app_constants.dart';
import 'package:speakora/providers/speakora_store.dart';

SpeakoraStore _signedInStore() {
  final store = SpeakoraStore();
  store.signIn(
    email: SpeakoraStore.demoEmail,
    password: SpeakoraStore.demoPassword,
    rememberMe: true,
  );
  return store;
}

void main() {
  testWidgets('Login screen renders email, password, login button, and register link',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });

  testWidgets('Register screen validates name, email, password, and confirm password',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    await tester.tap(find.text('Register').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);

    await tester.ensureVisible(find.text('Register').last);
    await tester.tap(find.text('Register').last);
    await tester.pump();

    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please create a password.'), findsOneWidget);
    expect(find.text('Please confirm your password.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Deepika');
    await tester.enterText(find.byType(TextFormField).at(1), 'bad-email');
    await tester.enterText(find.byType(TextFormField).at(2), 'abcdefg');
    await tester.enterText(find.byType(TextFormField).at(3), 'different1');
    await tester.tap(find.text('Register').last);
    await tester.pump();

    expect(
      find.text('Enter a valid email address (e.g., name@example.com).'),
      findsOneWidget,
    );
    expect(
      find.text('Password must be at least 8 characters.'),
      findsOneWidget,
    );
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('Valid registration creates account and opens personalized home',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    await tester.tap(find.text('Register').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextFormField).at(0), 'Deepika Priya');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'deepika@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'Speakora123');
    await tester.enterText(find.byType(TextFormField).at(3), 'Speakora123');

    await tester.ensureVisible(find.text('Register').last);
    await tester.tap(find.text('Register').last);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));

    expect(store.isSignedIn, isTrue);
    expect(store.currentUser?.email, 'deepika@example.com');
    expect(find.text('Welcome back, Deepika!'), findsOneWidget);
    expect(find.text(AppConstants.tagline), findsOneWidget);
  });

  testWidgets('Signed-in homepage renders categories and mobile drawer menu',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(SpeakoraApp(store: _signedInStore()));
    await tester.pump();

    expect(find.text('Learning Categories'), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('LEARNING CATEGORIES'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
  });

  testWidgets('Wide tablet viewport uses split Login and NavigationRail home',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = SpeakoraStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text(AppConstants.tagline), findsOneWidget);

    store.signIn(
      email: SpeakoraStore.demoEmail,
      password: SpeakoraStore.demoPassword,
      rememberMe: true,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Welcome back, Alex!'), findsOneWidget);
  });
}
