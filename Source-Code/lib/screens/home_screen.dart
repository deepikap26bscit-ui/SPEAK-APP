import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../data/practice_resources.dart';
import '../models/practice_resource.dart';
import '../providers/speakora_store.dart';
import '../theme/app_theme.dart';
import '../widgets/resource_card.dart';
import '../widgets/speakora_logo.dart';
import '../widgets/waveform_painter.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenResource,
    required this.onSelectCategory,
    required this.onGoToPracticeTab,
    this.isActive = true,
  });

  final ValueChanged<PracticeResource> onOpenResource;
  final ValueChanged<ResourceCategory?> onSelectCategory;
  final ValueChanged<int> onGoToPracticeTab;
  final bool isActive;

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
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Start Practicing'),
                    ),
                  ),
                ],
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
    final resume = store.continueResource;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          // Brand header
          Row(
            children: [
              GestureDetector(
                onTap: () => _showBrandSheet(context),
                child: const SpeakoraLogo(size: 38),
              ),
              const Spacer(),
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
              const SizedBox(width: 8),
              Tooltip(
                message: 'About SPEAKORA',
                child: IconButton.filledTonal(
                  onPressed: () => _showBrandSheet(context),
                  style: IconButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor: colors.primary,
                    side: BorderSide(color: colors.outlineVariant),
                  ),
                  icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Hero Card
          Container(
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
                  color: AppColors.indigo.withValues(alpha: isDark ? 0.25 : 0.28),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -36,
                  top: -36,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                Positioned(
                  left: -28,
                  bottom: -44,
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.coral.withValues(alpha: 0.22),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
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
                                  Icons.graphic_eq_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  _greeting().toUpperCase(),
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
                            progress: store.dailyGoalProgress,
                            size: 50,
                            strokeWidth: 4.5,
                            color: const Color(0xFFFFB4A1),
                            trackColor: Colors.white.withValues(alpha: 0.18),
                            child: Text(
                              '${store.todaySessionCount}/${store.dailyGoal}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        AppConstants.appName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        AppConstants.tagline,
                        style: TextStyle(
                          color: Color(0xFFECEBFF),
                          fontSize: 15,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          FilledButton.icon(
                            onPressed: () => onOpenResource(resume),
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
                              store.recentSessions.isEmpty
                                  ? 'Start Practicing'
                                  : 'Continue Practice',
                            ),
                          ),
                          const Spacer(),
                          AnimatedWaveform(
                            active: isActive,
                            barCount: 9,
                            height: 30,
                            barWidth: 3.5,
                            spacing: 3,
                            color: const Color(0xFFFFCFC2),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Momentum strip
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.local_fire_department_rounded,
                  color: AppColors.coral,
                  value: '${store.streakDays}d',
                  label: 'Streak',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.verified_rounded,
                  color: AppColors.teal,
                  value: '${store.masteredCount}',
                  label: 'Mastered',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.bookmark_rounded,
                  color: AppColors.amber,
                  value: '${store.bookmarkCount}',
                  label: 'Saved',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Quick Studio Modes
          Row(
            children: [
              Text(
                'Practice Modes',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              TextButton(
                onPressed: () => onSelectCategory(null),
                child: const Text('All Resources'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _QuickModeCard(
                  icon: Icons.compare_arrows_rounded,
                  title: 'Minimal Pairs',
                  subtitle: 'Contrast sounds',
                  color: AppColors.teal,
                  onTap: () => onGoToPracticeTab(0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickModeCard(
                  icon: Icons.quiz_rounded,
                  title: 'Stress Quiz',
                  subtitle: 'Beat accuracy',
                  color: AppColors.amber,
                  onTap: () => onGoToPracticeTab(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickModeCard(
                  icon: Icons.speed_rounded,
                  title: 'Twisters',
                  subtitle: 'Tempo pacer',
                  color: AppColors.rose,
                  onTap: () => onGoToPracticeTab(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Organized Tracks
          Text(
            'Organized Tracks',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Curated pathways grouped by sound skill.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ResourceCategory.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final category = ResourceCategory.values[index];
                final done = store.completedCountInCategory(category);
                final total = store.totalCountInCategory(category);
                final accent = category.accentColor;

                return SizedBox(
                  width: 162,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onSelectCategory(category),
                      borderRadius: BorderRadius.circular(22),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(
                                      alpha: isDark ? 0.24 : 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    category.icon,
                                    size: 19,
                                    color: isDark
                                        ? Color.lerp(accent, Colors.white, 0.35)
                                        : accent,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '$done/$total',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? Color.lerp(accent, Colors.white, 0.35)
                                        : accent,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              category.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontSize: 15,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: total == 0 ? 0 : done / total,
                                minHeight: 5,
                                backgroundColor: accent.withValues(alpha: 0.15),
                                valueColor: AlwaysStoppedAnimation<Color>(accent),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Sound of the day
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
                  Icon(Icons.lightbulb_rounded, color: AppColors.amber, size: 22),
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
      ),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: isDark ? Color.lerp(color, Colors.white, 0.32) : color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickModeCard extends StatelessWidget {
  const _QuickModeCard({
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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isDark ? Color.lerp(color, Colors.white, 0.32) : color,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 12.5,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
