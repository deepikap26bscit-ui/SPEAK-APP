import 'package:material_ui/material_ui.dart';

import '../data/word_of_the_day_data.dart';
import '../providers/speakora_store.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const List<({int weekday, String short, String full})> _days =
      <({int weekday, String short, String full})>[
    (weekday: 1, short: 'M', full: 'Mon'),
    (weekday: 2, short: 'T', full: 'Tue'),
    (weekday: 3, short: 'W', full: 'Wed'),
    (weekday: 4, short: 'T', full: 'Thu'),
    (weekday: 5, short: 'F', full: 'Fri'),
    (weekday: 6, short: 'S', full: 'Sat'),
    (weekday: 7, short: 'S', full: 'Sun'),
  ];

  String _formatTime(BuildContext context, int hour, int minute) {
    final tod = TimeOfDay(hour: hour, minute: minute);
    return tod.format(context);
  }

  String _formatDaysSummary(Set<int> days) {
    if (days.length == 7) return 'Every day';
    if (days.length == 5 &&
        days.containsAll(const <int>[1, 2, 3, 4, 5])) {
      return 'Weekdays';
    }
    if (days.length == 2 && days.containsAll(const <int>[6, 7])) {
      return 'Weekends';
    }
    final sorted = days.toList()..sort();
    return sorted.map((d) => _days[d - 1].full).join(', ');
  }

  String _formatLogTime(DateTime dt) {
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
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${months[dt.month - 1]} ${dt.day} · $hour:$minute $period';
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _pickTime(
    BuildContext context, {
    required int initialHour,
    required int initialMinute,
    required String label,
    required Future<bool> Function(int hour, int minute) onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initialHour, minute: initialMinute),
      helpText: 'Select time for $label',
    );
    if (picked == null || !context.mounted) return;
    await onPicked(picked.hour, picked.minute);
    if (!context.mounted) return;
    _showSnack(
      context,
      '$label updated to ${picked.format(context)}.',
    );
  }

  Future<void> _sendTest(
    BuildContext context, {
    required int id,
    required String title,
    required String body,
  }) async {
    final store = SpeakoraScope.of(context);
    store.recordNotificationLog(title: title, body: body);
    final shown = await NotificationService.showTest(
      id: id,
      title: title,
      body: body,
    );
    if (!context.mounted) return;
    _showSnack(
      context,
      shown
          ? 'Notification sent to your device.'
          : 'Test alert preview logged below.',
    );
  }

  Future<void> _toggleAll(BuildContext context, bool enable) async {
    final store = SpeakoraScope.of(context);
    await store.setDailyVocabReminder(enabled: enable);
    await store.setLearningReminder(enabled: enable);
    await store.setStreakAlert(enabled: enable);
    if (!context.mounted) return;
    _showSnack(
      context,
      enable
          ? 'All 3 learning reminders turned on.'
          : 'All reminders paused.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeCount = store.activeRemindersCount;
    final word = todayWordOfTheDay();
    final daysSummary = _formatDaysSummary(store.reminderDays);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications & Reminders'),
        actions: [
          if (store.notificationHistory.isNotEmpty)
            TextButton(
              onPressed: () {
                store.clearNotificationHistory();
                _showSnack(context, 'Recent notification log cleared.');
              },
              child: const Text('Clear Log'),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 36),
              children: [
                // ── Summary Banner ──
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: activeCount > 0
                          ? const [
                              Color(0xFF312E81),
                              AppColors.indigo,
                              Color(0xFF7C3AED),
                            ]
                          : isDark
                              ? [
                                  colors.surfaceContainerHigh,
                                  colors.surfaceContainer,
                                ]
                              : const [
                                  Color(0xFF334155),
                                  Color(0xFF475569),
                                ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (activeCount > 0
                                ? AppColors.indigo
                                : Colors.black)
                            .withValues(alpha: isDark ? 0.25 : 0.16),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              activeCount > 0
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_paused_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$activeCount of 3 reminders active',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  activeCount > 0
                                      ? 'Scheduled: $daysSummary'
                                      : 'Turn on reminders to build a daily habit',
                                  style: const TextStyle(
                                    color: Color(0xFFE0E7FF),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () =>
                                _toggleAll(context, activeCount < 3),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.indigo,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                            ),
                            icon: Icon(
                              activeCount < 3
                                  ? Icons.check_circle_rounded
                                  : Icons.pause_circle_rounded,
                              size: 18,
                            ),
                            label: Text(
                              activeCount < 3 ? 'Enable All' : 'Pause All',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Reminder Cards ──
                Text(
                  'Reminder Options',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),

                _ReminderOptionCard(
                  key: const ValueKey('reminder_vocab_card'),
                  icon: Icons.auto_awesome_rounded,
                  accent: AppColors.indigo,
                  title: 'Daily Vocabulary Reminder',
                  subtitle:
                      'Get one new English word with pronunciation every morning.',
                  previewText:
                      'Today: "${word.word}" (${word.phoneticGuide})',
                  enabled: store.dailyVocabEnabled,
                  timeLabel: _formatTime(
                    context,
                    store.dailyVocabHour,
                    store.dailyVocabMinute,
                  ),
                  switchKey: const ValueKey('switch_daily_vocab'),
                  onToggle: (value) async {
                    await store.setDailyVocabReminder(enabled: value);
                    if (!context.mounted) return;
                    _showSnack(
                      context,
                      value
                          ? 'Daily Vocabulary reminder scheduled for ${_formatTime(context, store.dailyVocabHour, store.dailyVocabMinute)}.'
                          : 'Daily Vocabulary reminder turned off.',
                    );
                  },
                  onPickTime: () => _pickTime(
                    context,
                    initialHour: store.dailyVocabHour,
                    initialMinute: store.dailyVocabMinute,
                    label: 'Daily Vocabulary Reminder',
                    onPicked: (h, m) => store.setDailyVocabReminder(
                      enabled: true,
                      hour: h,
                      minute: m,
                    ),
                  ),
                  onSendTest: () => _sendTest(
                    context,
                    id: NotificationService.vocabReminderId,
                    title: 'Word of the Day: ${word.word}',
                    body: '${word.phoneticGuide} — ${word.meaning}',
                  ),
                ),
                const SizedBox(height: 12),

                _ReminderOptionCard(
                  key: const ValueKey('reminder_learning_card'),
                  icon: Icons.schedule_rounded,
                  accent: AppColors.teal,
                  title: 'Daily Learning Reminder',
                  subtitle:
                      'A gentle nudge to hit your daily SPEAKORA practice target.',
                  previewText:
                      'Daily goal: ${store.dailyGoal} sessions per day',
                  enabled: store.learningReminderEnabled,
                  timeLabel: _formatTime(
                    context,
                    store.learningReminderHour,
                    store.learningReminderMinute,
                  ),
                  switchKey: const ValueKey('switch_learning_reminder'),
                  onToggle: (value) async {
                    await store.setLearningReminder(enabled: value);
                    if (!context.mounted) return;
                    _showSnack(
                      context,
                      value
                          ? 'Learning reminder scheduled for ${_formatTime(context, store.learningReminderHour, store.learningReminderMinute)}.'
                          : 'Learning reminder turned off.',
                    );
                  },
                  onPickTime: () => _pickTime(
                    context,
                    initialHour: store.learningReminderHour,
                    initialMinute: store.learningReminderMinute,
                    label: 'Daily Learning Reminder',
                    onPicked: (h, m) => store.setLearningReminder(
                      enabled: true,
                      hour: h,
                      minute: m,
                    ),
                  ),
                  onSendTest: () => _sendTest(
                    context,
                    id: NotificationService.learningReminderId,
                    title: 'Time for SPEAKORA Practice',
                    body:
                        'Complete ${store.dailyGoal} quick pronunciation sessions to build fluency.',
                  ),
                ),
                const SizedBox(height: 12),

                _ReminderOptionCard(
                  key: const ValueKey('reminder_streak_card'),
                  icon: Icons.local_fire_department_rounded,
                  accent: AppColors.coral,
                  title: 'Evening Streak Saver',
                  subtitle:
                      'Reminds you before bedtime so you never lose your learning streak.',
                  previewText:
                      'Current streak: ${store.streakDays} ${store.streakDays == 1 ? 'day' : 'days'}',
                  enabled: store.streakAlertEnabled,
                  timeLabel: _formatTime(
                    context,
                    store.streakAlertHour,
                    store.streakAlertMinute,
                  ),
                  switchKey: const ValueKey('switch_streak_alert'),
                  onToggle: (value) async {
                    await store.setStreakAlert(enabled: value);
                    if (!context.mounted) return;
                    _showSnack(
                      context,
                      value
                          ? 'Streak Saver scheduled for ${_formatTime(context, store.streakAlertHour, store.streakAlertMinute)}.'
                          : 'Streak Saver turned off.',
                    );
                  },
                  onPickTime: () => _pickTime(
                    context,
                    initialHour: store.streakAlertHour,
                    initialMinute: store.streakAlertMinute,
                    label: 'Evening Streak Saver',
                    onPicked: (h, m) => store.setStreakAlert(
                      enabled: true,
                      hour: h,
                      minute: m,
                    ),
                  ),
                  onSendTest: () => _sendTest(
                    context,
                    id: NotificationService.streakReminderId,
                    title: 'Keep Your Learning Streak Alive',
                    body:
                        'Spend 3 minutes reviewing saved words or listening tracks before bedtime.',
                  ),
                ),
                const SizedBox(height: 20),

                // ── Active Days Card ──
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Active Days',
                                style: Theme.of(context).textTheme.titleMedium,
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
                                daysSummary,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Choose which days you want to receive SPEAKORA alerts.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: _days.map((day) {
                            final selected =
                                store.isReminderDayActive(day.weekday);
                            return Semantics(
                              label: day.full,
                              selected: selected,
                              button: true,
                              child: InkWell(
                                key: ValueKey('day_pill_${day.weekday}'),
                                borderRadius: BorderRadius.circular(999),
                                onTap: () {
                                  final changed =
                                      store.toggleReminderDay(day.weekday);
                                  if (!changed) {
                                    _showSnack(
                                      context,
                                      'Keep at least one active day selected.',
                                    );
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? colors.primary
                                        : colors.surfaceContainerHighest,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: selected
                                          ? colors.primary
                                          : colors.outlineVariant,
                                    ),
                                  ),
                                  child: Text(
                                    day.short,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: selected
                                          ? colors.onPrimary
                                          : colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ── Recent Notifications History ──
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent Notifications',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (store.notificationHistory.isNotEmpty)
                      TextButton.icon(
                        onPressed: () {
                          store.clearNotificationHistory();
                          _showSnack(
                            context,
                            'Recent notification log cleared.',
                          );
                        },
                        icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                        label: const Text('Clear'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (store.notificationHistory.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 36,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No notifications sent yet',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap "Send Test" on any reminder card above to preview how your daily alert looks.',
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
                        store.notificationHistory.length,
                        (index) {
                          final item = store.notificationHistory[index];
                          return Column(
                            children: [
                              if (index > 0) const Divider(height: 1),
                              ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: AppColors.indigo.withValues(
                                    alpha: isDark ? 0.25 : 0.12,
                                  ),
                                  foregroundColor: isDark
                                      ? Color.lerp(
                                          AppColors.indigo,
                                          Colors.white,
                                          0.35,
                                        )
                                      : AppColors.indigo,
                                  child: const Icon(
                                    Icons.notifications_active_rounded,
                                    size: 18,
                                  ),
                                ),
                                title: Text(
                                  item.title,
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (item.body.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        item.body,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                    const SizedBox(height: 3),
                                    Text(
                                      _formatLogTime(item.sentAt),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReminderOptionCard extends StatelessWidget {
  const _ReminderOptionCard({
    super.key,
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.previewText,
    required this.enabled,
    required this.timeLabel,
    required this.switchKey,
    required this.onToggle,
    required this.onPickTime,
    required this.onSendTest,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final String previewText;
  final bool enabled;
  final String timeLabel;
  final Key switchKey;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;
  final VoidCallback onSendTest;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentFg =
        isDark ? Color.lerp(accent, Colors.white, 0.35)! : accent;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isDark ? 0.25 : 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: accentFg, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Switch(
                  key: switchKey,
                  value: enabled,
                  onChanged: onToggle,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                previewText,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onPickTime,
                  icon: const Icon(Icons.access_time_rounded, size: 17),
                  label: Text(
                    enabled ? timeLabel : 'Set time ($timeLabel)',
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: onSendTest,
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: const Text('Send Test'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
