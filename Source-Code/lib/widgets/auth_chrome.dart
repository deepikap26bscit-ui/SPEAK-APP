import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../theme/app_theme.dart';
import 'speakora_logo.dart';
import 'waveform_painter.dart';

class AuthThemeToggleButton extends StatelessWidget {
  const AuthThemeToggleButton({
    super.key,
    required this.themeMode,
    required this.onPressed,
  });

  final ThemeMode themeMode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Tooltip(
      message: 'Switch theme',
      child: IconButton.filledTonal(
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: colors.surface,
          foregroundColor: colors.onSurface,
          side: BorderSide(color: colors.outlineVariant),
        ),
        icon: Icon(
          switch (themeMode) {
            ThemeMode.light => Icons.light_mode_rounded,
            ThemeMode.dark => Icons.dark_mode_rounded,
            ThemeMode.system => Icons.brightness_auto_rounded,
          },
          size: 20,
        ),
      ),
    );
  }
}

class AuthCompactBanner extends StatelessWidget {
  const AuthCompactBanner({
    super.key,
    required this.isDark,
    this.subtitle = AppConstants.tagline,
  });

  final bool isDark;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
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
            color: AppColors.indigo.withValues(alpha: isDark ? 0.22 : 0.26),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppConstants.appName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFFECEBFF),
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const AnimatedWaveform(
            active: true,
            barCount: 7,
            height: 32,
            barWidth: 3.5,
            spacing: 3,
            color: Color(0xFFFFCFC2),
          ),
        ],
      ),
    );
  }
}

class AuthShowcasePanel extends StatelessWidget {
  const AuthShowcasePanel({
    super.key,
    required this.isDark,
    this.headline = AppConstants.tagline,
    this.description =
        'Practice vowels, consonants, word stress, intonation, minimal pairs, and paced tongue twisters in one calm, organized studio.',
  });

  final bool isDark;
  final String headline;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF28246D),
            AppColors.indigo,
            Color(0xFF7C3AED),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.indigo.withValues(alpha: isDark ? 0.24 : 0.28),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -60,
            top: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            left: -40,
            bottom: -50,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.coral.withValues(alpha: 0.24),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SpeakoraLogo(size: 46, invert: true),
                const Spacer(),
                const AnimatedWaveform(
                  active: true,
                  barCount: 14,
                  height: 52,
                  barWidth: 4.5,
                  spacing: 4,
                  color: Color(0xFFFFCFC2),
                ),
                const SizedBox(height: 26),
                Text(
                  headline,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  description,
                  style: const TextStyle(
                    color: Color(0xFFE0DDFF),
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                const _ShowcaseBullet(
                  icon: Icons.auto_stories_rounded,
                  text: '18 curated guides grouped across 6 learning categories',
                ),
                const SizedBox(height: 12),
                const _ShowcaseBullet(
                  icon: Icons.quiz_rounded,
                  text: 'Interactive syllable stress quiz & minimal pairs board',
                ),
                const SizedBox(height: 12),
                const _ShowcaseBullet(
                  icon: Icons.insights_rounded,
                  text: 'Offline progress tracking, streaks & personal notes',
                ),
                const Spacer(),
                const Text(
                  'Offline-first local authentication · Your progress stays on your device.',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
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

class _ShowcaseBullet extends StatelessWidget {
  const _ShowcaseBullet({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFFF3F1FF),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
