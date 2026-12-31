import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/practice_resource.dart';
import '../providers/speakora_store.dart';
import '../theme/app_theme.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/waveform_painter.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.onOpenResource,
    this.onLogout,
    this.onOpenFavourites,
    this.onOpenNotifications,
    this.onOpenSettings,
  });

  final ValueChanged<PracticeResource> onOpenResource;
  final VoidCallback? onLogout;
  final VoidCallback? onOpenFavourites;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenSettings;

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
          'This clears all completed lessons, quiz scores, session history, bookmarks, practiced words, and personal notes. Your account and custom resources remain safely saved.',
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
        title: const Text('Logout of SPEAKORA?'),
        content: const Text(
          'You will be redirected to the login page. Your progress, bookmarks, and notes stay safely saved on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            icon: const Icon(Icons.logout_rounded, size: 17),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      if (onLogout != null) {
        onLogout!();
      } else {
        Navigator.of(context).popUntil((route) => route.isFirst);
        SpeakoraScope.of(context).signOut();
      }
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
            'Profile & Settings',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 2),
          Text(
            'Manage your account, progress, and study preferences.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),

          if (store.currentUser != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: colors.primaryContainer,
                          foregroundColor: colors.onPrimaryContainer,
                          child: Text(
                            store.currentUser!.initials,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                store.currentUser!.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                store.currentUser!.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 7),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.indigo.withValues(
                                        alpha: isDark ? 0.28 : 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      store.currentUser!.focusArea,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? const Color(0xFFB5B7FF)
                                            : AppColors.indigo,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.teal.withValues(
                                        alpha: isDark ? 0.24 : 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'Lvl $level · ${AppConstants.levelTitleFor(level)}',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? const Color(0xFF3CCAB6)
                                            : AppColors.teal,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(
                          alpha: isDark ? 0.5 : 0.7,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Learning Goal',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            store.currentUser!.learningGoal,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: colors.onSurface,
                                  fontSize: 13.5,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Compact Learning Information Grid
                    Row(
                      children: [
                        Expanded(
                          child: _ProfileInfoPill(
                            label: 'Completed',
                            value:
                                '${store.completedLearningUnits}/${SpeakoraStore.totalLearningUnits}',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ProfileInfoPill(
                            label: 'XP',
                            value: '${store.totalXp}',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ProfileInfoPill(
                            label: 'Daily Goal',
                            value: '${store.dailyGoal}/day',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _ProfileInfoPill(
                            label: 'Streak',
                            value: '${store.streakDays}d',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ProfileInfoPill(
                            label: 'Best Quiz',
                            value: '${store.mcqBestPercent}%',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ProfileInfoPill(
                            label: 'Saved',
                            value: '${store.totalFavouritesCount}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => showEditProfileSheet(context),
                            icon: const Icon(Icons.edit_rounded, size: 17),
                            label: const Text('Edit Profile'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _confirmSignOut(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.error,
                              side: BorderSide(
                                color: colors.error.withValues(alpha: 0.45),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.logout_rounded, size: 17),
                            label: const Text(
                              'Logout',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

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
                            icon: Icons.check_circle_rounded,
                            label:
                                '${store.completedLearningUnits}/${SpeakoraStore.totalLearningUnits} done',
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

          // Completed Lessons Breakdown (auto-updates after every activity!)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Completed Lessons',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              'Updates automatically after every activity',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${(store.overallCompletionProgress * 100).round()}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: store.overallCompletionProgress,
                      minHeight: 8,
                      backgroundColor: colors.surfaceContainerHighest,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(AppColors.teal),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionProgressRow(
                    icon: Icons.sort_by_alpha_rounded,
                    label: 'A–Z Alphabet',
                    done: store.learnedLettersCount,
                    total: 26,
                    color: AppColors.teal,
                    isDark: isDark,
                  ),
                  _SectionProgressRow(
                    icon: Icons.menu_book_rounded,
                    label: 'Vocabulary Builder',
                    done: store.learnedVocabCount,
                    total: 20,
                    color: AppColors.violet,
                    isDark: isDark,
                  ),
                  _SectionProgressRow(
                    icon: Icons.record_voice_over_rounded,
                    label: 'Pronunciation Guide',
                    done: store.learnedPronunciationCount,
                    total: 20,
                    color: AppColors.coral,
                    isDark: isDark,
                  ),
                  _SectionProgressRow(
                    icon: Icons.auto_awesome_rounded,
                    label: 'Word of the Day',
                    done: store.learnedDailyWordCount,
                    total: 31,
                    color: AppColors.amber,
                    isDark: isDark,
                  ),
                  _SectionProgressRow(
                    icon: Icons.headphones_rounded,
                    label: 'Listening Practice',
                    done: store.completedListeningCount,
                    total: 15,
                    color: AppColors.sky,
                    isDark: isDark,
                  ),
                  _SectionProgressRow(
                    icon: Icons.mic_rounded,
                    label: 'Speaking Practice',
                    done: store.practicedSpeakingCount,
                    total: 15,
                    color: AppColors.rose,
                    isDark: isDark,
                  ),
                  _SectionProgressRow(
                    icon: Icons.rule_rounded,
                    label: 'Basic English Grammar',
                    done: store.completedGrammarCount,
                    total: 12,
                    color: AppColors.indigo,
                    isDark: isDark,
                  ),
                  _SectionProgressRow(
                    icon: Icons.chat_bubble_rounded,
                    label: 'Daily-Use Sentences',
                    done: store.learnedDailySentenceCount,
                    total: 20,
                    color: AppColors.teal,
                    isDark: isDark,
                  ),
                  _SectionProgressRow(
                    icon: Icons.extension_rounded,
                    label: 'Beginner Activities',
                    done: store.completedActivityCount,
                    total: 4,
                    color: AppColors.coral,
                    isDark: isDark,
                    last: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Quiz Scores & History Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quiz Scores',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Live scoreboard across quizzes and speaking checks.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _QuizStatBox(
                          label: 'MCQ Best',
                          value: '${store.mcqBestPercent}%',
                          sub: '${store.mcqAttempts} attempts',
                          color: AppColors.indigo,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _QuizStatBox(
                          label: 'Stress Best',
                          value: '${store.quizBestScore}/6',
                          sub: '${store.quizAttempts} attempts',
                          color: AppColors.amber,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _QuizStatBox(
                          label: 'Speaking',
                          value: '${store.speakingMasteredCount}/15',
                          sub: '80%+ mastery',
                          color: AppColors.teal,
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  if (store.recentQuizScores.isNotEmpty) ...[
                    const Divider(height: 24),
                    Text(
                      'Recent Quiz Results',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    ...store.recentQuizScores.take(5).map((q) {
                      final color = q.percent >= 70
                          ? AppColors.teal
                          : (q.percent >= 50
                              ? AppColors.amber
                              : AppColors.coral);
                      final fg = isDark
                          ? Color.lerp(color, Colors.white, 0.36)!
                          : color;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    q.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(fontSize: 13),
                                  ),
                                  Text(
                                    _formatDate(q.completedAt),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: color.withValues(
                                  alpha: isDark ? 0.24 : 0.12,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${q.correct}/${q.total} · ${q.percent}%',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: fg,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ] else ...[
                    const SizedBox(height: 12),
                    Text(
                      'No quiz attempts yet — complete the Stress Quiz or Vocabulary & Pronunciation MCQ Quiz to log your first score.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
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
            'Settings',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (onOpenSettings != null) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.teal.withValues(
                            alpha: isDark ? 0.25 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.settings_rounded,
                          size: 19,
                          color: isDark
                              ? Color.lerp(
                                  AppColors.teal,
                                  Colors.white,
                                  0.35,
                                )
                              : AppColors.teal,
                        ),
                      ),
                      title: Text(
                        'Sound, Alerts & Theme Settings',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      subtitle: Text(
                        '${store.soundEnabled ? 'Sound On' : 'Muted'} · ${store.activeRemindersCount}/3 alerts · ${store.accentColor.label}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onOpenSettings,
                    ),
                    const Divider(height: 24),
                  ],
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
                              'Practice Progress',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            Text(
                              '${store.completedLearningUnits}/${SpeakoraStore.totalLearningUnits} lessons · Stress ${store.quizBestScore}/6 · MCQ ${store.mcqBestPercent}%',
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
                  const Divider(height: 28),
                  if (onOpenNotifications != null) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.indigo.withValues(
                            alpha: isDark ? 0.25 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          store.activeRemindersCount > 0
                              ? Icons.notifications_active_rounded
                              : Icons.notifications_outlined,
                          size: 19,
                          color: isDark
                              ? Color.lerp(
                                  AppColors.indigo,
                                  Colors.white,
                                  0.35,
                                )
                              : AppColors.indigo,
                        ),
                      ),
                      title: Text(
                        'Notifications & Reminders',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      subtitle: Text(
                        '${store.activeRemindersCount} of 3 active · Daily word & study alerts',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onOpenNotifications,
                    ),
                    const Divider(height: 24),
                  ],
                  if (onOpenFavourites != null) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.rose.withValues(
                            alpha: isDark ? 0.25 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 19,
                          color: AppColors.rose,
                        ),
                      ),
                      title: Text(
                        'Saved Favourites',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      subtitle: Text(
                        '${store.totalFavouritesCount} saved words, sentences & guides',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onOpenFavourites,
                    ),
                    const Divider(height: 24),
                  ],
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: colors.errorContainer.withValues(
                          alpha: isDark ? 0.5 : 0.75,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.logout_rounded,
                        size: 19,
                        color: colors.onErrorContainer,
                      ),
                    ),
                    title: Text(
                      'Logout Account',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: colors.error,
                          ),
                    ),
                    subtitle: Text(
                      'Return to the login page on this device',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: colors.error,
                    ),
                    onTap: () => _confirmSignOut(context),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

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

class _SectionProgressRow extends StatelessWidget {
  const _SectionProgressRow({
    required this.icon,
    required this.label,
    required this.done,
    required this.total,
    required this.color,
    required this.isDark,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final int done;
  final int total;
  final Color color;
  final bool isDark;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final ratio = total <= 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    final fg = isDark ? Color.lerp(color, Colors.white, 0.36)! : color;

    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: fg),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: 13.5,
                      ),
                ),
              ),
              Text(
                '$done / $total',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: done > 0 ? fg : null,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: color.withValues(alpha: 0.14),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizStatBox extends StatelessWidget {
  const _QuizStatBox({
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
    required this.isDark,
  });

  final String label;
  final String value;
  final String sub;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final fg = isDark ? Color.lerp(color, Colors.white, 0.36)! : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: fg,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 11.5,
                ),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10,
                ),
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoPill extends StatelessWidget {
  const _ProfileInfoPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10.5,
                ),
          ),
        ],
      ),
    );
  }
}
