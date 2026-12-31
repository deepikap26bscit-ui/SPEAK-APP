import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/practice_resource.dart';
import '../providers/speakora_store.dart';
import '../theme/app_theme.dart';
import '../widgets/waveform_painter.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.onOpenResource,
  });

  final ValueChanged<PracticeResource> onOpenResource;

  String _dayLabel(DateTime date) {
    const days = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return days[date.weekday - 1];
  }

  String _formatDate(DateTime date) {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '${months[date.month - 1]} ${date.day} · $hour:$minute $period';
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Practice Progress?'),
        content: const Text(
          'This clears your session history, bookmarks, practiced words, and personal notes. Curated and custom resources remain safely in your library.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await SpeakoraScope.of(context).resetProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Progress reset successfully'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out of SPEAKORA?'),
        content: const Text(
          'Your progress, bookmarks, and notes stay safely saved on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      SpeakoraScope.of(context).signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final level = store.currentLevel;
    final weekly = store.last7DaysCounts;
    final maxCount = weekly.fold<int>(1, math.max);
    final now = DateTime.now();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(
            'Your Progress',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 2),
          Text(
            'Track consistency, mastery, and study settings.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),

          // Mastery Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F766E),
                  AppColors.indigo,
                ],
              ),
            ),
            child: Row(
              children: [
                ProgressRing(
                  progress: store.levelProgress,
                  size: 74,
                  strokeWidth: 7,
                  color: const Color(0xFFFFD3C4),
                  trackColor: Colors.white.withValues(alpha: 0.2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'LVL',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        '$level',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.levelTitleFor(level),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${store.totalXp} XP · ${store.recentSessions.length} sessions logged',
                        style: const TextStyle(
                          color: Color(0xE6FFFFFF),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          _BannerStat(
                            icon: Icons.local_fire_department_rounded,
                            label: '${store.streakDays}d streak',
                          ),
                          _BannerStat(
                            icon: Icons.record_voice_over_rounded,
                            label: '${store.totalWordsPracticed} words',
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

          // 7-Day Activity Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Last 7 Days',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      Text(
                        'Goal: ${store.dailyGoal}/day',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 112,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List<Widget>.generate(7, (idx) {
                        final count = weekly[idx];
                        final day = now.subtract(Duration(days: 6 - idx));
                        final isToday = idx == 6;
                        final heightRatio = count / maxCount;
                        final barHeight = count == 0 ? 8.0 : (14 + 62 * heightRatio);

                        return Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                count == 0 ? '' : '$count',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: isToday ? colors.primary : null,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 280),
                                width: 22,
                                height: barHeight,
                                decoration: BoxDecoration(
                                  color: count == 0
                                      ? colors.surfaceContainerHighest
                                      : (isToday
                                          ? AppColors.coral
                                          : colors.primary),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                _dayLabel(day),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: isToday
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isToday
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Category Mastery Breakdown
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Category Mastery',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  ...ResourceCategory.values.map((category) {
                    final done = store.completedCountInCategory(category);
                    final total = store.totalCountInCategory(category);
                    final ratio = total == 0 ? 0.0 : done / total;
                    final accent = category.accentColor;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                category.icon,
                                size: 17,
                                color: isDark
                                    ? Color.lerp(accent, Colors.white, 0.35)
                                    : accent,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                category.label,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(fontSize: 13.5),
                              ),
                              const Spacer(),
                              Text(
                                '$done / $total',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 6,
                              backgroundColor: accent.withValues(alpha: 0.14),
                              valueColor: AlwaysStoppedAnimation<Color>(accent),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Recent Activity
          Text(
            'Recent Practice Log',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (store.recentSessions.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 36,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No sessions completed yet',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Finish any Practice Studio guide to log your first session and start your streak.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: List<Widget>.generate(
                  math.min(store.recentSessions.length, 6),
                  (index) {
                    final log = store.recentSessions[index];
                    return Column(
                      children: [
                        if (index > 0) const Divider(height: 1),
                        ListTile(
                          onTap: () {
                            final resource = store.resourceById(log.resourceId);
                            if (resource != null) {
                              onOpenResource(resource);
                            }
                          },
                          leading: CircleAvatar(
                            backgroundColor: log.category.accentColor
                                .withValues(alpha: isDark ? 0.25 : 0.14),
                            foregroundColor: isDark
                                ? Color.lerp(
                                    log.category.accentColor,
                                    Colors.white,
                                    0.36,
                                  )
                                : log.category.accentColor,
                            child: Icon(log.category.icon, size: 19),
                          ),
                          title: Text(
                            log.resourceTitle,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          subtitle: Text(
                            '${log.ipaSymbol} · ${_formatDate(log.completedAt)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: log.confidence.color
                                  .withValues(alpha: isDark ? 0.22 : 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              log.confidence.label,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? Color.lerp(
                                        log.confidence.color,
                                        Colors.white,
                                        0.35,
                                      )
                                    : log.confidence.color,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          const SizedBox(height: 22),

          // Settings & Preferences
          Text(
            'Preferences',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded, size: 17),
                          label: Text('System'),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded, size: 17),
                          label: Text('Light'),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded, size: 17),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: <ThemeMode>{store.themeMode},
                      onSelectionChanged: (selection) {
                        store.setThemeMode(selection.first);
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily Session Goal',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            Text(
                              '${store.dailyGoal} sessions per day',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton.outlined(
                        onPressed: store.dailyGoal > 1
                            ? () => store.setDailyGoal(store.dailyGoal - 1)
                            : null,
                        icon: const Icon(Icons.remove_rounded, size: 18),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          '${store.dailyGoal}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton.outlined(
                        onPressed: store.dailyGoal < 10
                            ? () => store.setDailyGoal(store.dailyGoal + 1)
                            : null,
                        icon: const Icon(Icons.add_rounded, size: 18),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Stress Quiz Record',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            Text(
                              'Best ${store.quizBestScore}/6 · ${store.quizAttempts} attempts',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _confirmReset(context),
                        style: TextButton.styleFrom(
                          foregroundColor: colors.error,
                        ),
                        child: const Text('Reset Data'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          if (store.currentUser != null) ...[
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  radius: 22,
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Text(
                    store.currentUser!.initials,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                title: Text(
                  store.currentUser!.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(
                  store.currentUser!.email,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                trailing: OutlinedButton.icon(
                  onPressed: () => _confirmSignOut(context),
                  icon: Icon(
                    Icons.logout_rounded,
                    size: 16,
                    color: colors.error,
                  ),
                  label: Text(
                    'Sign Out',
                    style: TextStyle(color: colors.error),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],

          Center(
            child: Column(
              children: [
                Text(
                  AppConstants.appName,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        letterSpacing: 1.5,
                        color: colors.primary,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppConstants.tagline,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerStat extends StatelessWidget {
  const _BannerStat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFFFFD3C4)),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
