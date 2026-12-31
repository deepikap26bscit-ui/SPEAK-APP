import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speakora/app.dart';
import 'package:speakora/core/app_constants.dart';
import 'package:speakora/data/alphabet_data.dart';
import 'package:speakora/data/beginner_activities_data.dart';
import 'package:speakora/data/daily_sentences_data.dart';
import 'package:speakora/data/grammar_data.dart';
import 'package:speakora/data/listening_data.dart';
import 'package:speakora/data/mcq_quiz_data.dart';
import 'package:speakora/data/pronunciation_words_data.dart';
import 'package:speakora/data/speaking_sentences_data.dart';
import 'package:speakora/data/vocabulary_data.dart';
import 'package:speakora/data/word_of_the_day_data.dart';
import 'package:speakora/models/practice_resource.dart';
import 'package:speakora/providers/speakora_store.dart';
import 'package:speakora/screens/beginner_activities_screen.dart';
import 'package:speakora/screens/daily_sentences_screen.dart';
import 'package:speakora/screens/favourites_screen.dart';
import 'package:speakora/screens/grammar_screen.dart';
import 'package:speakora/screens/library_screen.dart';
import 'package:speakora/screens/listening_practice_screen.dart';
import 'package:speakora/screens/mcq_quiz_screen.dart';
import 'package:speakora/screens/notifications_screen.dart';
import 'package:speakora/screens/progress_screen.dart';
import 'package:speakora/screens/search_screen.dart';
import 'package:speakora/screens/settings_screen.dart';
import 'package:speakora/screens/speaking_practice_screen.dart';
import 'package:speakora/services/speech_service.dart';
import 'package:speakora/services/storage_service.dart';
import 'package:speakora/theme/app_theme.dart';

class _MemoryStorageService extends StorageService {
  Map<String, dynamic>? saved;

  @override
  Future<Map<String, dynamic>?> loadState() async => saved;

  @override
  Future<void> saveState(Map<String, dynamic> state) async {
    saved = Map<String, dynamic>.from(state);
  }

  @override
  Future<void> clearState() async {
    saved = null;
  }
}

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
    expect(find.text('Logout'), findsOneWidget);
  });

  testWidgets('Profile & Settings logout redirects user to Login page',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    await tester.tap(find.byType(NavigationDestination).at(3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Alex Rivera'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);

    await tester.tap(find.text('Logout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Logout of SPEAKORA?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Logout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(store.isSignedIn, isFalse);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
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

  test('Alphabet dataset covers all 26 English letters A through Z', () {
    expect(alphabetEntries.length, 26);
    final letters = alphabetEntries.map((e) => e.letter).join();
    expect(letters, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ');
    for (final entry in alphabetEntries) {
      expect(entry.pronunciationName.isNotEmpty, isTrue);
      expect(entry.ipa.isNotEmpty, isTrue);
      expect(entry.exampleWord.isNotEmpty, isTrue);
      expect(entry.tip.isNotEmpty, isTrue);
    }
    expect(alphabetEntries.where((e) => e.isVowel).length, 5);
  });

  testWidgets('Alphabet screen displays audio buttons and tracks learned letters',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    await tester.tap(find.text('A–Z Audio'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('English Alphabet (A–Z)'), findsOneWidget);
    expect(find.text('Listen "A"'), findsOneWidget);
    expect(find.text('0 of 26 letters practiced'), findsOneWidget);

    await tester.tap(find.text('Listen "A"'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(store.isLetterLearned('A'), isTrue);
    expect(find.text('1 of 26 letters practiced'), findsOneWidget);
  });

  test('Vocabulary dataset provides meanings, IPA, examples, and categories', () {
    expect(vocabularyEntries.length, 20);
    for (final entry in vocabularyEntries) {
      expect(entry.word.isNotEmpty, isTrue);
      expect(entry.ipa.isNotEmpty, isTrue);
      expect(entry.phoneticGuide.isNotEmpty, isTrue);
      expect(entry.meaning.isNotEmpty, isTrue);
      expect(entry.example.isNotEmpty, isTrue);
      expect(entry.synonyms.isNotEmpty, isTrue);
    }
    expect(
      vocabularyEntries.map((e) => e.category).toSet().length,
      VocabCategory.values.length,
    );
  });

  testWidgets('Vocabulary screen plays audio and tracks practiced words',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    await tester.tap(find.text('Vocabulary'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Vocabulary Builder'), findsOneWidget);
    expect(find.text('Grateful'), findsWidgets);
    expect(find.text('Pronounce'), findsOneWidget);
    expect(find.text('0 of 20 words practiced'), findsOneWidget);

    await tester.tap(find.text('Pronounce'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(store.isVocabLearned('vocab_grateful'), isTrue);
    expect(find.text('1 of 20 words practiced'), findsOneWidget);
  });

  test('Pronunciation dataset covers common words, mistakes, IPA, and examples',
      () {
    expect(pronunciationWordEntries.length, 20);
    for (final entry in pronunciationWordEntries) {
      expect(entry.word.isNotEmpty, isTrue);
      expect(entry.ipa.isNotEmpty, isTrue);
      expect(entry.phoneticGuide.isNotEmpty, isTrue);
      expect(entry.commonMistake.isNotEmpty, isTrue);
      expect(entry.meaning.isNotEmpty, isTrue);
      expect(entry.example.isNotEmpty, isTrue);
      expect(entry.tip.isNotEmpty, isTrue);
    }
    expect(
      pronunciationWordEntries.map((e) => e.group).toSet().length,
      PronunciationGroup.values.length,
    );
  });

  testWidgets('Pronunciation Guide plays audio and tracks practiced words',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    await tester.tap(find.text('Pronunciation'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Pronunciation Guide'), findsOneWidget);
    expect(find.text('Wednesday'), findsWidgets);
    expect(find.text('Hear Word'), findsOneWidget);
    expect(find.text('0 of 20 words practiced'), findsOneWidget);

    await tester.tap(find.text('Hear Word'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(store.isPronunciationLearned('pron_wednesday'), isTrue);
    expect(find.text('1 of 20 words practiced'), findsOneWidget);
  });

  test('Word of the Day rotates a unique English word every day', () {
    expect(dailyWordEntries.length, 31);
    final uniqueWords = dailyWordEntries.map((e) => e.word).toSet();
    expect(uniqueWords.length, 31);

    final day1 = wordOfTheDayFor(DateTime(2026, 12, 31));
    final day2 = wordOfTheDayFor(DateTime(2027, 1, 1));
    expect(day1.word, isNot(equals(day2.word)));

    for (final entry in dailyWordEntries) {
      expect(entry.meaning.isNotEmpty, isTrue);
      expect(entry.ipa.isNotEmpty, isTrue);
      expect(entry.phoneticGuide.isNotEmpty, isTrue);
      expect(entry.example.isNotEmpty, isTrue);
      expect(entry.memoryTip.isNotEmpty, isTrue);
    }
  });

  testWidgets('Homepage renders Word of the Day with working Listen button',
      (tester) async {
    tester.view.physicalSize = const Size(412, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final today = todayWordOfTheDay();
    final store = _signedInStore();
    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();

    expect(find.text(today.word), findsOneWidget);
    expect(find.text(today.meaning), findsOneWidget);
    expect(find.text('Listen'), findsOneWidget);

    await tester.tap(find.text('Listen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(store.isDailyWordLearned(today.id), isTrue);
  });

  testWidgets('Search screen returns relevant English word and IPA results',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: const MaterialApp(
          home: SearchScreen(initialQuery: 'Wednesday'),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Search Words & Sounds'), findsOneWidget);
    expect(find.text('Wednesday'), findsWidgets);
    expect(find.textContaining('WENZ-day'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '/θ/');
    await tester.pump();

    expect(find.textContaining('Voiceless & Voiced TH'), findsOneWidget);
  });

  test('Listening dataset covers 15 tracks across all 3 listening groups', () {
    expect(listeningTracks.length, 15);
    expect(
      listeningTracks.map((t) => t.group).toSet().length,
      ListeningGroup.values.length,
    );
    for (final track in listeningTracks) {
      expect(track.word.isNotEmpty, isTrue);
      expect(track.ipa.isNotEmpty, isTrue);
      expect(track.meaning.isNotEmpty, isTrue);
      expect(track.example.isNotEmpty, isTrue);
      expect(track.durationMs, greaterThan(0));
    }
  });

  testWidgets('Listening Practice Play, Pause, and Replay controls work cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: const MaterialApp(home: ListeningPracticeScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Listening Practice'), findsOneWidget);
    expect(find.textContaining('READY'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Replay Audio'), findsOneWidget);

    await tester.tap(find.text('Play'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('PLAYING'), findsOneWidget);
    expect(store.isListeningCompleted('listen_ship_sheep'), isTrue);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.textContaining('PAUSED'), findsOneWidget);

    await tester.tap(find.text('Replay Audio'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.textContaining('PLAYING'), findsOneWidget);
  });

  test('Speaking evaluator scores exact and partial spoken sentences accurately',
      () {
    expect(speakingSentences.length, 15);
    final perfect = evaluateSpokenSentence(
      targetSentence: 'Hello, how are you today?',
      spokenTranscript: 'hello how are you today',
    );
    expect(perfect.accuracyPercent, 100);
    expect(perfect.wordResults.every((w) => w.matched), isTrue);

    final partial = evaluateSpokenSentence(
      targetSentence: 'I practice English every single day.',
      spokenTranscript: 'I practice English day',
    );
    expect(partial.accuracyPercent, 67);
    expect(partial.wordResults.where((w) => !w.matched).length, 2);
  });

  testWidgets('Speaking Practice renders sentence, Listen First, and Mic button',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: const MaterialApp(home: SpeakingPracticeScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Speaking Practice'), findsOneWidget);
    expect(find.text('Hello, how are you today?'), findsWidgets);
    expect(find.text('Listen First'), findsOneWidget);
    expect(find.text('Tap to Speak'), findsOneWidget);
    expect(find.byIcon(Icons.mic_rounded), findsWidgets);
  });

  test('Grammar dataset provides 12 lessons with rules, examples, and checks',
      () {
    expect(grammarLessons.length, 12);
    expect(
      grammarLessons.map((l) => l.category).toSet().length,
      GrammarCategory.values.length,
    );
    for (final lesson in grammarLessons) {
      expect(lesson.explanation.isNotEmpty, isTrue);
      expect(lesson.rules.length, greaterThanOrEqualTo(3));
      expect(lesson.examples.length, greaterThanOrEqualTo(3));
      expect(lesson.quickCheck.options.length, greaterThanOrEqualTo(3));
    }
  });

  testWidgets('Grammar lesson shows explanation, examples, and quick check',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: const MaterialApp(home: GrammarScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Basic English Grammar'), findsOneWidget);
    expect(find.text('Nouns & Pronouns'), findsOneWidget);

    await tester.tap(find.text('Nouns & Pronouns'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Simple Explanation'), findsOneWidget);
    expect(find.text('Easy Rules to Remember'), findsOneWidget);
    expect(find.text('Examples'), findsOneWidget);
    expect(
      find.text('Maya loves English. She practices every morning.'),
      findsOneWidget,
    );
  });

  test('Daily sentences dataset covers 20 phrases with meanings and replies',
      () {
    expect(dailySentenceEntries.length, 20);
    expect(
      dailySentenceEntries.map((e) => e.category).toSet().length,
      DailySentenceCategory.values.length,
    );
    for (final entry in dailySentenceEntries) {
      expect(entry.sentence.isNotEmpty, isTrue);
      expect(entry.meaning.isNotEmpty, isTrue);
      expect(entry.pronunciationGuide.isNotEmpty, isTrue);
      expect(entry.ipa.isNotEmpty, isTrue);
      expect(entry.pronunciationExample.isNotEmpty, isTrue);
      expect(entry.replyExample.isNotEmpty, isTrue);
    }
  });

  testWidgets('Daily Sentences screen plays audio and tracks practiced phrases',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: const MaterialApp(home: DailySentencesScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Daily-Use Sentences'), findsOneWidget);
    expect(find.text('How is your day going?'), findsWidgets);
    expect(find.text('0 of 20 sentences practiced'), findsOneWidget);

    await tester.tap(find.text('Listen').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(store.isDailySentenceLearned('ds_01'), isTrue);
    expect(find.text('1 of 20 sentences practiced'), findsOneWidget);
  });

  test('MCQ quiz dataset covers 8 vocabulary and 8 pronunciation questions',
      () {
    expect(mcqQuestions.length, 16);
    expect(questionsForTopic(McqTopic.vocabulary).length, 8);
    expect(questionsForTopic(McqTopic.pronunciation).length, 8);
    expect(questionsForTopic(McqTopic.all).length, 10);
    for (final q in mcqQuestions) {
      expect(q.options.length, 4);
      expect(q.correctIndex, inInclusiveRange(0, 3));
      expect(q.explanation.isNotEmpty, isTrue);
    }
  });

  testWidgets('MCQ Quiz answer buttons score properly and show Final Score',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: const MaterialApp(
          home: McqQuizScreen(initialTopic: McqTopic.vocabulary),
        ),
      ),
    );
    await tester.pump();

    final questions = questionsForTopic(McqTopic.vocabulary);
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      await tester.ensureVisible(find.text(q.options[q.correctIndex]));
      await tester.tap(find.text(q.options[q.correctIndex]));
      await tester.pump();

      final nextLabel =
          i + 1 >= questions.length ? 'See Final Score' : 'Next Question';
      await tester.ensureVisible(find.text(nextLabel));
      await tester.tap(find.text(nextLabel));
      await tester.pump();
    }

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('8 / 8'), findsOneWidget);
    expect(find.text('Outstanding Score!'), findsOneWidget);
    expect(find.text('Answer Review'), findsOneWidget);
    expect(store.mcqBestPercent, 100);
    expect(store.mcqAttempts, 1);
  });

  test('Beginner activities datasets are complete and well-formed', () {
    expect(sentenceBuildPuzzles.length, 5);
    expect(letterSortRounds.length, 8);
    expect(beginnerWordMatches.length, 5);
    for (final puzzle in sentenceBuildPuzzles) {
      expect(puzzle.shuffledWords.length, puzzle.correctWords.length);
    }
  });

  testWidgets('Beginner Activities buttons work for Build and Vowels tabs',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: const MaterialApp(home: BeginnerActivitiesScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Beginner Activities'), findsOneWidget);
    expect(find.text('Greet someone warmly'), findsOneWidget);

    await tester.tap(find.text('Hello,'));
    await tester.tap(find.text('how'));
    await tester.tap(find.text('are'));
    await tester.tap(find.text('you?'));
    await tester.pump();

    await tester.tap(find.text('Check Answer'));
    await tester.pump();
    expect(find.textContaining('Correct!'), findsOneWidget);

    await tester.tap(find.text('Vowels'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Is "A" a Vowel or a Consonant?'), findsOneWidget);
    await tester.tap(find.text('Vowel'));
    await tester.pump();
    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('Favourites screen displays and removes saved words and sentences',
      (tester) async {
    tester.view.physicalSize = const Size(412, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    store.toggleVocabBookmark('vocab_grateful');
    store.toggleDailySentenceBookmark('ds_01');
    store.toggleDailyWordBookmark('wotd_01');
    expect(store.totalFavouritesCount, 3);

    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: const MaterialApp(home: FavouritesScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Saved Favourites'), findsOneWidget);
    expect(find.text('Grateful'), findsOneWidget);
    expect(find.text('How is your day going?'), findsOneWidget);
    expect(find.text('Luminous'), findsOneWidget);
    expect(find.text('All (3)'), findsOneWidget);

    // Filter to sentences only
    await tester.tap(find.text('Sentences (1)'));
    await tester.pump();
    expect(find.text('How is your day going?'), findsOneWidget);
    expect(find.text('Grateful'), findsNothing);

    // Remove saved sentence
    await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
    await tester.pump();
    expect(store.totalFavouritesCount, 2);
    expect(store.isDailySentenceBookmarked('ds_01'), isFalse);
  });

  testWidgets('Progress page updates automatically after activities and quizzes',
      (tester) async {
    tester.view.physicalSize = const Size(412, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: MaterialApp(
          home: ProgressScreen(onOpenResource: (_) {}),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Completed Lessons'), findsOneWidget);
    expect(find.text('Quiz Scores'), findsOneWidget);
    expect(find.text('0/163 done'), findsOneWidget);
    expect(store.recentQuizScores, isEmpty);

    // Complete several activities & quizzes
    store.markLetterLearned('A');
    store.markVocabLearned('vocab_grateful');
    store.markGrammarCompleted('gram_be_verb');
    store.recordMcqResult(correct: 7, total: 8, label: 'Vocabulary Quiz');
    await tester.pump();

    expect(store.completedLearningUnits, 3);
    expect(find.text('3/163 done'), findsOneWidget);
    expect(find.text('88%'), findsOneWidget);
    expect(find.text('Vocabulary Quiz'), findsOneWidget);
    expect(find.text('7/8 · 88%'), findsOneWidget);
  });

  testWidgets('Library organizes resources into 4 clickable categories',
      (tester) async {
    tester.view.physicalSize = const Size(412, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: MaterialApp(
          home: Scaffold(body: LibraryScreen(onOpenResource: (_) {})),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Vocabulary'), findsWidgets);
    expect(find.text('Pronunciation'), findsWidgets);
    expect(find.text('Grammar'), findsWidgets);
    expect(find.text('Speaking'), findsWidgets);

    await tester.tap(find.text('Vocabulary').first);
    await tester.pump();
    expect(find.text('Vocabulary Builder'), findsOneWidget);
    expect(find.text('Word of the Day'), findsOneWidget);

    await tester.tap(find.text('Grammar').first);
    await tester.pump();
    expect(find.text('Basic English Grammar Hub'), findsOneWidget);
    expect(find.text('All Grammar Lessons (12)'), findsOneWidget);

    await tester.tap(find.text('Speaking').first);
    await tester.pump();
    expect(find.text('Speaking Practice (Microphone)'), findsOneWidget);
    expect(find.text('Daily-Use English Sentences'), findsOneWidget);

    await tester.tap(find.text('Pronunciation').first);
    await tester.pump();
    expect(find.text('Pronunciation Guide (Tricky Words)'), findsOneWidget);
    expect(find.text('English Alphabet Audio (A–Z)'), findsOneWidget);
  });

  testWidgets('Edit Profile updates name, email, goal and preserves login',
      (tester) async {
    tester.view.physicalSize = const Size(412, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: MaterialApp(
          home: ProgressScreen(onOpenResource: (_) {}),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Alex Rivera'), findsOneWidget);
    expect(find.text(SpeakoraStore.demoEmail), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);

    await tester.tap(find.text('Edit Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextFormField).at(0), 'Deepika Nair');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'deepika.nair@example.com',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Speak clearly in college presentations.',
    );

    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Deepika Nair'), findsOneWidget);
    expect(find.text('deepika.nair@example.com'), findsOneWidget);
    expect(find.text('Speak clearly in college presentations.'), findsOneWidget);

    // Ensure logout + login with the updated email still succeeds!
    store.signOut();
    final reLogin = store.signIn(
      email: 'deepika.nair@example.com',
      password: SpeakoraStore.demoPassword,
      rememberMe: true,
    );
    expect(reLogin.success, isTrue);
  });

  testWidgets('Notifications screen toggles reminders, days, and test log',
      (tester) async {
    tester.view.physicalSize = const Size(412, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: const MaterialApp(
          home: NotificationsScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Notifications & Reminders'), findsOneWidget);
    expect(find.text('0 of 3 reminders active'), findsOneWidget);
    expect(find.text('No notifications sent yet'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('switch_daily_vocab')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(store.dailyVocabEnabled, isTrue);
    expect(store.activeRemindersCount, 1);
    expect(find.text('1 of 3 reminders active'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('switch_learning_reminder')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('switch_streak_alert')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(store.activeRemindersCount, 3);
    expect(find.text('3 of 3 reminders active'), findsOneWidget);
    expect(find.text('Pause All'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('day_pill_7')));
    await tester.tap(find.byKey(const ValueKey('day_pill_7')));
    await tester.pump();
    expect(store.isReminderDayActive(7), isFalse);

    await tester.ensureVisible(find.text('Send Test').first);
    await tester.tap(find.text('Send Test').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(store.notificationHistory.length, 1);
    expect(find.text('No notifications sent yet'), findsNothing);

    await tester.ensureVisible(find.text('Clear'));
    await tester.tap(find.text('Clear'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(store.notificationHistory, isEmpty);
    expect(find.text('No notifications sent yet'), findsOneWidget);

    expect(store.toggleReminderDay(1), isTrue);
    for (final day in <int>[2, 3, 4, 5]) {
      expect(store.toggleReminderDay(day), isTrue);
    }
    // Last active day (Saturday, 6) cannot be turned off.
    expect(store.toggleReminderDay(6), isFalse);
    expect(store.reminderDays, equals(<int>{6}));
  });

  testWidgets(
      'Settings screen updates sound, notifications, theme, goal and resets defaults',
      (tester) async {
    tester.view.physicalSize = const Size(412, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    await tester.pumpWidget(
      SpeakoraScope(
        store: store,
        child: const MaterialApp(
          home: SettingsScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Sound & Audio'), findsOneWidget);
    expect(find.text('Notifications & Reminders'), findsOneWidget);
    expect(find.text('Theme & Appearance'), findsOneWidget);

    // Sound controls
    await tester.tap(find.byKey(const ValueKey('accent_voice_en-GB')));
    await tester.pump();
    expect(store.voiceAccent, 'en-GB');
    expect(SpeechService.locale, 'en-GB');

    await tester.tap(find.byKey(const ValueKey('speed_fast')));
    await tester.pump();
    expect(store.speechSpeed, closeTo(1.25, 0.01));
    expect(SpeechService.speedMultiplier, closeTo(1.25, 0.01));

    await tester.tap(find.byKey(const ValueKey('switch_autoplay_audio')));
    await tester.pump();
    expect(store.autoPlayAudio, isFalse);

    await tester.tap(find.byKey(const ValueKey('switch_haptics_enabled')));
    await tester.pump();
    expect(store.hapticsEnabled, isFalse);

    await tester.tap(find.byKey(const ValueKey('switch_sound_enabled')));
    await tester.pump();
    expect(store.soundEnabled, isFalse);
    expect(SpeechService.isEnabled, isFalse);

    // Test Voice & Stop Audio handle muted state cleanly
    await tester.ensureVisible(find.byKey(const ValueKey('btn_test_voice')));
    await tester.tap(find.byKey(const ValueKey('btn_test_voice')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('btn_stop_voice')));
    await tester.pump();

    // Notification switches & test alert
    await tester.ensureVisible(
      find.byKey(const ValueKey('switch_settings_vocab')),
    );
    await tester.tap(find.byKey(const ValueKey('switch_settings_vocab')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('switch_settings_learning')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('switch_settings_streak')));
    await tester.pump();
    expect(store.activeRemindersCount, 3);

    await tester.ensureVisible(
      find.byKey(const ValueKey('btn_send_test_notif')),
    );
    await tester.tap(find.byKey(const ValueKey('btn_send_test_notif')));
    await tester.pump();
    expect(store.notificationHistory.length, 1);

    // Theme controls
    await tester.ensureVisible(find.text('Dark'));
    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(store.themeMode, ThemeMode.dark);

    await tester.ensureVisible(find.byKey(const ValueKey('theme_accent_teal')));
    await tester.tap(find.byKey(const ValueKey('theme_accent_teal')));
    await tester.pump();
    expect(store.accentColor, AppAccent.teal);

    await tester.ensureVisible(find.byKey(const ValueKey('switch_large_text')));
    await tester.tap(find.byKey(const ValueKey('switch_large_text')));
    await tester.pump();
    expect(store.largeText, isTrue);

    // Daily goal
    final initialGoal = store.dailyGoal;
    await tester.ensureVisible(find.byKey(const ValueKey('goal_inc')));
    await tester.tap(find.byKey(const ValueKey('goal_inc')));
    await tester.pump();
    expect(store.dailyGoal, initialGoal + 1);

    await tester.tap(find.byKey(const ValueKey('goal_dec')));
    await tester.pump();
    expect(store.dailyGoal, initialGoal);

    // Reset Settings to Default dialog
    await tester.ensureVisible(find.text('Reset Settings to Default'));
    await tester.tap(find.text('Reset Settings to Default'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Reset Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(store.soundEnabled, isTrue);
    expect(store.voiceAccent, 'en-US');
    expect(store.speechSpeed, closeTo(1.0, 0.01));
    expect(store.autoPlayAudio, isTrue);
    expect(store.hapticsEnabled, isTrue);
    expect(store.themeMode, ThemeMode.system);
    expect(store.accentColor, AppAccent.indigo);
    expect(store.largeText, isFalse);
    expect(store.activeRemindersCount, 0);
  });

  testWidgets('Compact 360px home header, drawer links, and full resetProgress',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = _signedInStore();
    store.toggleLetterLearned('A');
    store.markVocabLearned(vocabularyEntries.first.id);
    store.toggleVocabBookmark(vocabularyEntries.first.id);
    store.markPronunciationLearned(pronunciationWordEntries.first.id);
    store.togglePronunciationBookmark(pronunciationWordEntries.first.id);
    store.markDailyWordLearned(dailyWordEntries.first.id);
    store.toggleDailyWordBookmark(dailyWordEntries.first.id);
    store.markListeningCompleted(listeningTracks.first.id);
    store.recordSpeakingScore(speakingSentences.first.id, 92);
    store.markGrammarCompleted(grammarLessons.first.id);
    store.markDailySentenceLearned(dailySentenceEntries.first.id);
    store.toggleDailySentenceBookmark(dailySentenceEntries.first.id);
    store.markActivityCompleted('act_sentence');
    store.recordMcqResult(correct: 14, total: 16, label: 'Mixed');
    expect(store.completedLearningUnits, greaterThan(0));
    expect(store.totalFavouritesCount, greaterThan(0));
    expect(store.mcqAttempts, 1);

    await tester.pumpWidget(SpeakoraApp(store: store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Drawer opens cleanly and links to Notifications & Settings
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Notifications & Reminders'), findsOneWidget);
    expect(find.text('Settings (Sound & Theme)'), findsOneWidget);

    await tester.tap(find.text('Settings (Sound & Theme)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Sound & Audio'), findsOneWidget);
    expect(find.text('Theme & Appearance'), findsOneWidget);

    // Pop back to Home
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Reset clears ALL progress & favourites while preserving signed-in account
    await store.resetProgress();
    expect(store.isSignedIn, isTrue);
    expect(store.completedLearningUnits, 0);
    expect(store.totalFavouritesCount, 0);
    expect(store.mcqAttempts, 0);
    expect(store.mcqBestPercent, 0);
    expect(store.recentQuizScores, isEmpty);
    expect(store.practicedSpeakingCount, 0);
  });

  test('Full auth, logout, learning progress, audio, and saved-data round-trip',
      () async {
    final memory = _MemoryStorageService();
    final store = SpeakoraStore(storage: memory);

    // Registration + duplicate check
    final reg = store.registerAccount(
      name: 'Priya Menon',
      email: 'priya@speakora.test',
      password: 'Password123',
      rememberMe: true,
    );
    expect(reg.success, isTrue);
    expect(store.isSignedIn, isTrue);
    final dup = store.registerAccount(
      name: 'Priya Two',
      email: 'priya@speakora.test',
      password: 'Password456',
      rememberMe: true,
    );
    expect(dup.success, isFalse);

    // Update profile email + preserve login password salt
    final edit = store.updateProfile(
      name: 'Priya M',
      email: 'priya.new@speakora.test',
      focusArea: 'Academic & Presentations',
      learningGoal: 'Speak smoothly in seminars.',
      dailyGoal: 5,
    );
    expect(edit.success, isTrue);

    // Record learning activity data across all modules + sound/notif/theme
    store.toggleLetterLearned('B');
    store.markVocabLearned(vocabularyEntries.first.id);
    store.toggleVocabBookmark(vocabularyEntries.first.id);
    store.markPronunciationLearned(pronunciationWordEntries.first.id);
    store.togglePronunciationBookmark(pronunciationWordEntries.first.id);
    store.markDailyWordLearned(dailyWordEntries.first.id);
    store.toggleDailyWordBookmark(dailyWordEntries.first.id);
    store.markListeningCompleted(listeningTracks.first.id);
    store.recordSpeakingScore(speakingSentences.first.id, 88);
    store.markGrammarCompleted(grammarLessons.first.id);
    store.markDailySentenceLearned(dailySentenceEntries.first.id);
    store.toggleDailySentenceBookmark(dailySentenceEntries.first.id);
    store.markActivityCompleted('act_sentence');
    store.recordMcqResult(correct: 15, total: 16, label: 'Full Check');
    store.recordQuizResult(5);
    store.saveNote('cons_th_sounds', 'Tip gently between teeth.');
    store.addCustomResource(
      const PracticeResource(
        id: 'custom_test_1',
        title: 'Seminar Intro',
        subtitle: 'Custom drill',
        ipaSymbol: '/ˈsɛmɪnɑːr/',
        category: ResourceCategory.intonation,
        level: DifficultyLevel.beginner,
        durationMinutes: 3,
        summary: 'Practice calm opening cadence.',
        tags: <String>['custom'],
        mouthGuide: MouthGuide(
          tongue: 'Relaxed',
          lips: 'Natural',
          airflow: 'Steady',
          commonMistake: 'Speaking too quickly',
          proTip: 'Pause after greeting.',
        ),
        words: <WordDrill>[],
        sentences: <String>['Good morning everyone.'],
        isCustom: true,
      ),
    );
    store.setSoundEnabled(false);
    store.setSpeechSpeed(0.75);
    store.setVoicePitch(1.15);
    store.setVoiceAccent('en-IN');
    store.setAutoPlayAudio(false);
    store.setHapticsEnabled(false);
    store.setThemeMode(ThemeMode.dark);
    store.setAccentColor(AppAccent.coral);
    store.setLargeText(true);
    await store.setDailyVocabReminder(enabled: true, hour: 7, minute: 45);
    store.recordNotificationLog(title: 'Test Alert', body: 'Saved check');

    // Audio service respects muted state and settings
    expect(await SpeechService.speak('Hello'), isFalse);
    expect(SpeechService.speedMultiplier, closeTo(0.75, 0.01));
    expect(SpeechService.pitch, closeTo(1.15, 0.01));
    expect(SpeechService.locale, 'en-IN');

    // Allow microtask _persist() calls to flush into memory
    await Future<void>.delayed(Duration.zero);

    // Reload into a brand-new store (signed-in rememberMe session)
    final reloaded = SpeakoraStore(storage: memory);
    await reloaded.load();
    expect(reloaded.isSignedIn, isTrue);
    expect(reloaded.currentUser?.name, 'Priya M');
    expect(reloaded.currentUser?.email, 'priya.new@speakora.test');
    expect(reloaded.dailyGoal, 5);
    expect(reloaded.learnedLettersCount, 1);
    expect(reloaded.learnedVocabCount, 1);
    expect(reloaded.learnedPronunciationCount, 1);
    expect(reloaded.learnedDailyWordCount, 1);
    expect(reloaded.completedListeningCount, 1);
    expect(reloaded.speakingBestScore(speakingSentences.first.id), 88);
    expect(reloaded.completedGrammarCount, 1);
    expect(reloaded.learnedDailySentenceCount, 1);
    expect(reloaded.completedActivityCount, 1);
    expect(reloaded.mcqBestPercent, 94);
    expect(reloaded.quizBestScore, 5);
    expect(reloaded.noteFor('cons_th_sounds'), 'Tip gently between teeth.');
    expect(reloaded.soundEnabled, isFalse);
    expect(reloaded.speechSpeed, closeTo(0.75, 0.01));
    expect(reloaded.voicePitch, closeTo(1.15, 0.01));
    expect(reloaded.voiceAccent, 'en-IN');
    expect(reloaded.autoPlayAudio, isFalse);
    expect(reloaded.hapticsEnabled, isFalse);
    expect(reloaded.themeMode, ThemeMode.dark);
    expect(reloaded.accentColor, AppAccent.coral);
    expect(reloaded.largeText, isTrue);
    expect(reloaded.dailyVocabEnabled, isTrue);
    expect(reloaded.dailyVocabHour, 7);
    expect(reloaded.dailyVocabMinute, 45);
    expect(reloaded.notificationHistory.length, 1);

    // Logout persists signed-out state
    reloaded.signOut();
    await Future<void>.delayed(Duration.zero);
    final afterLogout = SpeakoraStore(storage: memory);
    await afterLogout.load();
    expect(afterLogout.isSignedIn, isFalse);

    // Wrong password rejected; updated email + original password succeeds
    expect(
      afterLogout
          .signIn(
            email: 'priya.new@speakora.test',
            password: 'WrongPassword',
            rememberMe: true,
          )
          .success,
      isFalse,
    );
    expect(
      afterLogout
          .signIn(
            email: 'priya.new@speakora.test',
            password: 'Password123',
            rememberMe: false,
          )
          .success,
      isTrue,
    );

    // rememberMe == false requires login on next reload
    await Future<void>.delayed(Duration.zero);
    final afterNoRemember = SpeakoraStore(storage: memory);
    await afterNoRemember.load();
    expect(afterNoRemember.isSignedIn, isFalse);

    // Forgot password reset updates password and allows login
    expect(
      afterNoRemember
          .resetAccountPassword(
            email: 'priya.new@speakora.test',
            newPassword: 'NewPassword789',
          )
          .success,
      isTrue,
    );
    expect(
      afterNoRemember
          .signIn(
            email: 'priya.new@speakora.test',
            password: 'NewPassword789',
            rememberMe: true,
          )
          .success,
      isTrue,
    );
  });
}
