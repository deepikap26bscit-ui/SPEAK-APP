import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Brand & semantic accents
  static const Color indigo = Color(0xFF4338CA);
  static const Color indigoLight = Color(0xFF6366F1);
  static const Color violet = Color(0xFF7C3AED);
  static const Color coral = Color(0xFFE05D44);
  static const Color teal = Color(0xFF0F8B7D);
  static const Color amber = Color(0xFFD98A1F);
  static const Color rose = Color(0xFFC84B7C);
  static const Color sky = Color(0xFF1F7EB8);

  // Light surfaces
  static const Color lightBackground = Color(0xFFFAF7F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSoft = Color(0xFFF3EEE5);
  static const Color lightBorder = Color(0xFFEAE3D8);
  static const Color lightText = Color(0xFF171625);
  static const Color lightMuted = Color(0xFF5F5C70);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF0F101A);
  static const Color darkSurface = Color(0xFF181A28);
  static const Color darkSurfaceSoft = Color(0xFF212437);
  static const Color darkBorder = Color(0xFF2B2F47);
  static const Color darkText = Color(0xFFF4F3F8);
  static const Color darkMuted = Color(0xFFA7A7BF);
}

enum AppAccent {
  indigo(
    label: 'Indigo',
    lightPrimary: AppColors.indigo,
    lightContainer: Color(0xFFE8E6FF),
    lightOnContainer: Color(0xFF1E1A6B),
    darkPrimary: Color(0xFF9396FA),
    darkOnPrimary: Color(0xFF14124A),
    darkContainer: Color(0xFF2B2D5C),
    darkOnContainer: Color(0xFFE4E3FF),
  ),
  teal(
    label: 'Teal',
    lightPrimary: AppColors.teal,
    lightContainer: Color(0xFFDDF5F1),
    lightOnContainer: Color(0xFF06423B),
    darkPrimary: Color(0xFF3CCAB6),
    darkOnPrimary: Color(0xFF003730),
    darkContainer: Color(0xFF113E39),
    darkOnContainer: Color(0xFFA6F2E6),
  ),
  coral(
    label: 'Coral',
    lightPrimary: AppColors.coral,
    lightContainer: Color(0xFFFDE9E4),
    lightOnContainer: Color(0xFF5D1F12),
    darkPrimary: Color(0xFFF2826A),
    darkOnPrimary: Color(0xFF4B150A),
    darkContainer: Color(0xFF4A2622),
    darkOnContainer: Color(0xFFFFDAD2),
  ),
  violet(
    label: 'Violet',
    lightPrimary: AppColors.violet,
    lightContainer: Color(0xFFEEE8FF),
    lightOnContainer: Color(0xFF32116D),
    darkPrimary: Color(0xFFB794F6),
    darkOnPrimary: Color(0xFF281054),
    darkContainer: Color(0xFF35245B),
    darkOnContainer: Color(0xFFECE3FF),
  );

  const AppAccent({
    required this.label,
    required this.lightPrimary,
    required this.lightContainer,
    required this.lightOnContainer,
    required this.darkPrimary,
    required this.darkOnPrimary,
    required this.darkContainer,
    required this.darkOnContainer,
  });

  final String label;
  final Color lightPrimary;
  final Color lightContainer;
  final Color lightOnContainer;
  final Color darkPrimary;
  final Color darkOnPrimary;
  final Color darkContainer;
  final Color darkOnContainer;

  static AppAccent fromKey(String? key) {
    for (final value in AppAccent.values) {
      if (value.name == key) return value;
    }
    return AppAccent.indigo;
  }
}

abstract final class AppTheme {
  static ThemeData get light => lightFor(AppAccent.indigo);

  static ThemeData get dark => darkFor(AppAccent.indigo);

  static ThemeData lightFor(AppAccent accent) {
    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: accent.lightPrimary,
      onPrimary: Colors.white,
      primaryContainer: accent.lightContainer,
      onPrimaryContainer: accent.lightOnContainer,
      secondary: AppColors.coral,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFFDE9E4),
      onSecondaryContainer: const Color(0xFF5D1F12),
      tertiary: AppColors.teal,
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFDDF5F1),
      onTertiaryContainer: const Color(0xFF06423B),
      error: const Color(0xFFBA1A1A),
      onError: Colors.white,
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF410002),
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightText,
      surfaceContainerHighest: AppColors.lightSurfaceSoft,
      onSurfaceVariant: AppColors.lightMuted,
      outline: const Color(0xFFD4CCC0),
      outlineVariant: AppColors.lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBackground,
        foregroundColor: AppColors.lightText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.lightBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurface,
        hintStyle: const TextStyle(color: AppColors.lightMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: accent.lightPrimary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: accent.lightContainer,
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? accent.lightPrimary : AppColors.lightMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? accent.lightPrimary : AppColors.lightMuted,
            size: 23,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedColor: accent.lightPrimary,
        side: const BorderSide(color: AppColors.lightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.lightText,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      textTheme: _buildTextTheme(AppColors.lightText, AppColors.lightMuted),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData darkFor(AppAccent accent) {
    final scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: accent.darkPrimary,
      onPrimary: accent.darkOnPrimary,
      primaryContainer: accent.darkContainer,
      onPrimaryContainer: accent.darkOnContainer,
      secondary: const Color(0xFFF2826A),
      onSecondary: const Color(0xFF4B150A),
      secondaryContainer: const Color(0xFF4A2622),
      onSecondaryContainer: const Color(0xFFFFDAD2),
      tertiary: const Color(0xFF3CCAB6),
      onTertiary: const Color(0xFF003730),
      tertiaryContainer: const Color(0xFF113E39),
      onTertiaryContainer: const Color(0xFFA6F2E6),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF93000A),
      onErrorContainer: const Color(0xFFFFDAD6),
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkText,
      surfaceContainerHighest: AppColors.darkSurfaceSoft,
      onSurfaceVariant: AppColors.darkMuted,
      outline: const Color(0xFF3A3F5C),
      outlineVariant: AppColors.darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.darkText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        hintStyle: const TextStyle(color: AppColors.darkMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: accent.darkPrimary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: accent.darkContainer,
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? accent.darkPrimary : AppColors.darkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? accent.darkPrimary : AppColors.darkMuted,
            size: 23,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedColor: accent.darkPrimary,
        side: const BorderSide(color: AppColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.darkText,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: accent.darkOnPrimary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      textTheme: _buildTextTheme(AppColors.darkText, AppColors.darkMuted),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      headlineLarge: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        height: 1.15,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontSize: 25,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.2,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: secondary,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: secondary,
      ),
      labelLarge: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        color: primary,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: secondary,
      ),
    );
  }
}
