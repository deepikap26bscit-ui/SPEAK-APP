abstract final class AppConstants {
  static const String appName = 'SPEAKORA';
  static const String tagline =
      'Learn pronounciation with organized practice resources.';
  static const String storageKey = 'speakora_state_v1';
  static const int xpPerWord = 10;
  static const int xpPerSession = 35;
  static const int xpPerQuizCorrect = 15;
  static const int xpPerLevel = 200;

  static const List<String> levelTitles = <String>[
    'Sound Explorer',
    'Rhythm Builder',
    'Clear Speaker',
    'Accent Crafter',
    'Voice Stylist',
    'Speech Mentor',
  ];

  static String levelTitleFor(int level) {
    final index = (level - 1).clamp(0, levelTitles.length - 1);
    return levelTitles[index];
  }
}
