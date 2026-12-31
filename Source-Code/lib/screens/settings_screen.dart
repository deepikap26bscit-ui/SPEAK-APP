import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../data/word_of_the_day_data.dart';
import '../providers/speakora_store.dart';
import '../services/notification_service.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import 'notifications_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.onLogout,
    this.onOpenNotifications,
  });

  final VoidCallback? onLogout;
  final VoidCallback? onOpenNotifications;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const List<({String code, String label, String badge})> _accents =
      <({String code, String label, String badge})>[
    (code: 'en-US', label: 'US English', badge: 'US'),
    (code: 'en-GB', label: 'UK English', badge: 'UK'),
    (code: 'en-IN', label: 'Indian', badge: 'IN'),
    (code: 'en-AU', label: 'Australian', badge: 'AU'),
  ];

  bool _isTestingVoice = false;

  void _tapFeedback(SpeakoraStore store) {
    if (store.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  String _pitchLabel(double pitch) {
    if (pitch < 0.9) return 'Lower';
    if (pitch > 1.12) return 'Higher';
    return 'Natural';
  }

  String _accentLabel(String code) {
    for (final item in _accents) {
      if (item.code == code) return item.label;
    }
    return 'US English';
  }

  String _themeModeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
      ThemeMode.system => 'System',
    };
  }

  Future<void> _testVoice(SpeakoraStore store) async {
    _tapFeedback(store);
    if (!store.soundEnabled) {
      _showSnack('Sound is muted. Turn on Pronunciation Audio to test voice.');
      return;
    }
    setState(() => _isTestingVoice = true);
    final started = await SpeechService.speak(
      'Welcome to ${AppConstants.appName}. ${AppConstants.tagline}',
    );
    if (!mounted) return;
    _showSnack(
      started
          ? 'Playing sample (${_accentLabel(store.voiceAccent)}, ${store.speechSpeed.toStringAsFixed(2)}×).'
          : 'Audio preview triggered (device speech unavailable here).',
    );
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() => _isTestingVoice = false);
      }
    });
  }

  Future<void> _stopVoice(SpeakoraStore store) async {
    _tapFeedback(store);
    await SpeechService.stop();
    if (!mounted) return;
    setState(() => _isTestingVoice = false);
    _showSnack('Audio stopped.');
  }

  Future<void> _sendTestNotification(SpeakoraStore store) async {
    _tapFeedback(store);
    final word = todayWordOfTheDay();
    final title = 'Word of the Day: ${word.word}';
    final body = '${word.phoneticGuide} — ${word.meaning}';
    store.recordNotificationLog(title: title, body: body);
    final shown = await NotificationService.showTest(
      id: NotificationService.vocabReminderId,
      title: title,
      body: body,
    );
    if (!mounted) return;
    _showSnack(
      shown
          ? 'Test notification sent to your device.'
          : 'Test alert logged in Notifications & Reminders.',
    );
  }

  void _openNotificationsManager() {
    if (widget.onOpenNotifications != null) {
      widget.onOpenNotifications!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  Future<void> _confirmResetPreferences(SpeakoraStore store) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings to Default?'),
        content: const Text(
          'This restores sound, notification, and theme options to their defaults. Your lessons, bookmarks, and quiz scores remain safe.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset Settings'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await store.resetPreferences();
      _showSnack('Settings restored to defaults.');
    }
  }

  Future<void> _confirmResetProgress(SpeakoraStore store) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Practice Progress?'),
        content: const Text(
          'This clears all completed lessons, quiz scores, session history, bookmarks, practiced words, and notes. Your account and custom lessons remain saved.',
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
            child: const Text('Reset Data'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await store.resetProgress();
      _showSnack('Practice progress reset.');
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout of SPEAKORA?'),
        content: const Text(
          'You will be redirected to the login page. Your progress and settings remain saved on this device.',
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
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      widget.onLogout?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeReminders = store.activeRemindersCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          IconButton(
            tooltip: 'Reset settings to default',
            onPressed: () => _confirmResetPreferences(store),
            icon: const Icon(Icons.restore_rounded),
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
                // ── Status Summary Banner ──
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              colors.primaryContainer,
                              colors.surfaceContainerHighest,
                            ]
                          : [
                              colors.primary,
                              Color.lerp(colors.primary, AppColors.violet, 0.45)!,
                            ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Personalize ${AppConstants.appName}',
                        style: TextStyle(
                          color: isDark ? colors.onPrimaryContainer : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Adjust sound playback, daily reminders, and visual theme.',
                        style: TextStyle(
                          color: isDark
                              ? colors.onPrimaryContainer.withValues(alpha: 0.8)
                              : Colors.white.withValues(alpha: 0.86),
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _SummaryPill(
                            icon: store.soundEnabled
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            label: store.soundEnabled
                                ? 'Sound On · ${store.speechSpeed.toStringAsFixed(2)}×'
                                : 'Sound Muted',
                            isDark: isDark,
                          ),
                          _SummaryPill(
                            icon: activeReminders > 0
                                ? Icons.notifications_active_rounded
                                : Icons.notifications_off_outlined,
                            label: '$activeReminders/3 Reminders',
                            isDark: isDark,
                          ),
                          _SummaryPill(
                            icon: Icons.palette_rounded,
                            label:
                                '${_themeModeLabel(store.themeMode)} · ${store.accentColor.label}',
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── 1. Sound & Audio ──
                _SectionHeader(
                  icon: Icons.volume_up_rounded,
                  title: 'Sound & Audio',
                  accent: AppColors.teal,
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          key: const ValueKey('switch_sound_enabled'),
                          contentPadding: EdgeInsets.zero,
                          secondary: _IconBox(
                            icon: store.soundEnabled
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            color: store.soundEnabled
                                ? AppColors.teal
                                : colors.onSurfaceVariant,
                            isDark: isDark,
                          ),
                          title: Text(
                            'Pronunciation Audio',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          subtitle: Text(
                            store.soundEnabled
                                ? 'Plays spoken words, alphabet & sentences'
                                : 'Muted across all lessons and quizzes',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          value: store.soundEnabled,
                          onChanged: (value) {
                            _tapFeedback(store);
                            store.setSoundEnabled(value);
                            _showSnack(
                              value
                                  ? 'Pronunciation audio enabled.'
                                  : 'Pronunciation audio muted.',
                            );
                          },
                        ),
                        const Divider(height: 22),

                        Text(
                          'Voice Accent',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _accents.map((accent) {
                            final selected = store.voiceAccent == accent.code;
                            return ChoiceChip(
                              key: ValueKey('accent_voice_${accent.code}'),
                              label: Text('${accent.badge} · ${accent.label}'),
                              selected: selected,
                              onSelected: (_) {
                                _tapFeedback(store);
                                store.setVoiceAccent(accent.code);
                                _showSnack('Voice accent set to ${accent.label}.');
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Text(
                              'Speech Speed',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const Spacer(),
                            Text(
                              '${store.speechSpeed.toStringAsFixed(2)}×',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          key: const ValueKey('slider_speech_speed'),
                          value: store.speechSpeed,
                          min: 0.6,
                          max: 1.4,
                          divisions: 8,
                          label: '${store.speechSpeed.toStringAsFixed(2)}×',
                          onChanged: (value) => store.setSpeechSpeed(value),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _SpeedPresetChip(
                              key: const ValueKey('speed_slow'),
                              label: 'Slow 0.75×',
                              selected: (store.speechSpeed - 0.75).abs() < 0.05,
                              onTap: () {
                                _tapFeedback(store);
                                store.setSpeechSpeed(0.75);
                              },
                            ),
                            _SpeedPresetChip(
                              key: const ValueKey('speed_normal'),
                              label: 'Normal 1.00×',
                              selected: (store.speechSpeed - 1.0).abs() < 0.05,
                              onTap: () {
                                _tapFeedback(store);
                                store.setSpeechSpeed(1.0);
                              },
                            ),
                            _SpeedPresetChip(
                              key: const ValueKey('speed_fast'),
                              label: 'Fast 1.25×',
                              selected: (store.speechSpeed - 1.25).abs() < 0.05,
                              onTap: () {
                                _tapFeedback(store);
                                store.setSpeechSpeed(1.25);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Text(
                              'Voice Pitch',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const Spacer(),
                            Text(
                              '${_pitchLabel(store.voicePitch)} (${store.voicePitch.toStringAsFixed(2)})',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          key: const ValueKey('slider_voice_pitch'),
                          value: store.voicePitch,
                          min: 0.75,
                          max: 1.35,
                          divisions: 6,
                          label: store.voicePitch.toStringAsFixed(2),
                          onChanged: (value) => store.setVoicePitch(value),
                        ),
                        const Divider(height: 18),

                        SwitchListTile(
                          key: const ValueKey('switch_autoplay_audio'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Auto-Play Examples',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          subtitle: Text(
                            'Automatically speak new words when opening lessons',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          value: store.autoPlayAudio,
                          onChanged: (value) {
                            _tapFeedback(store);
                            store.setAutoPlayAudio(value);
                          },
                        ),
                        SwitchListTile(
                          key: const ValueKey('switch_haptics_enabled'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Touch Feedback',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          subtitle: Text(
                            'Subtle tap vibration on audio and quiz buttons',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          value: store.hapticsEnabled,
                          onChanged: (value) {
                            store.setHapticsEnabled(value);
                            if (value) HapticFeedback.selectionClick();
                          },
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              key: const ValueKey('btn_test_voice'),
                              onPressed: () => _testVoice(store),
                              icon: Icon(
                                _isTestingVoice
                                    ? Icons.graphic_eq_rounded
                                    : Icons.play_arrow_rounded,
                                size: 18,
                              ),
                              label: Text(
                                _isTestingVoice ? 'Playing...' : 'Test Voice',
                              ),
                            ),
                            OutlinedButton.icon(
                              key: const ValueKey('btn_stop_voice'),
                              onPressed: () => _stopVoice(store),
                              icon: const Icon(Icons.stop_rounded, size: 18),
                              label: const Text('Stop Audio'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // ── 2. Notifications & Reminders ──
                _SectionHeader(
                  icon: Icons.notifications_active_rounded,
                  title: 'Notifications & Reminders',
                  accent: AppColors.indigo,
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          key: const ValueKey('switch_settings_vocab'),
                          contentPadding: EdgeInsets.zero,
                          secondary: _IconBox(
                            icon: Icons.auto_awesome_rounded,
                            color: AppColors.indigo,
                            isDark: isDark,
                          ),
                          title: Text(
                            'Daily Vocabulary Alert',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          subtitle: Text(
                            'Daily word & pronunciation at ${TimeOfDay(hour: store.dailyVocabHour, minute: store.dailyVocabMinute).format(context)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          value: store.dailyVocabEnabled,
                          onChanged: (value) async {
                            _tapFeedback(store);
                            await store.setDailyVocabReminder(enabled: value);
                            _showSnack(
                              value
                                  ? 'Daily Vocabulary alert enabled.'
                                  : 'Daily Vocabulary alert turned off.',
                            );
                          },
                        ),
                        const Divider(height: 16),
                        SwitchListTile(
                          key: const ValueKey('switch_settings_learning'),
                          contentPadding: EdgeInsets.zero,
                          secondary: _IconBox(
                            icon: Icons.schedule_rounded,
                            color: AppColors.teal,
                            isDark: isDark,
                          ),
                          title: Text(
                            'Learning Reminder',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          subtitle: Text(
                            'Study nudge at ${TimeOfDay(hour: store.learningReminderHour, minute: store.learningReminderMinute).format(context)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          value: store.learningReminderEnabled,
                          onChanged: (value) async {
                            _tapFeedback(store);
                            await store.setLearningReminder(enabled: value);
                            _showSnack(
                              value
                                  ? 'Learning reminder enabled.'
                                  : 'Learning reminder turned off.',
                            );
                          },
                        ),
                        const Divider(height: 16),
                        SwitchListTile(
                          key: const ValueKey('switch_settings_streak'),
                          contentPadding: EdgeInsets.zero,
                          secondary: _IconBox(
                            icon: Icons.local_fire_department_rounded,
                            color: AppColors.coral,
                            isDark: isDark,
                          ),
                          title: Text(
                            'Evening Streak Saver',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          subtitle: Text(
                            'Streak alert at ${TimeOfDay(hour: store.streakAlertHour, minute: store.streakAlertMinute).format(context)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          value: store.streakAlertEnabled,
                          onChanged: (value) async {
                            _tapFeedback(store);
                            await store.setStreakAlert(enabled: value);
                            _showSnack(
                              value
                                  ? 'Streak Saver enabled.'
                                  : 'Streak Saver turned off.',
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            FilledButton.tonalIcon(
                              key: const ValueKey('btn_send_test_notif'),
                              onPressed: () => _sendTestNotification(store),
                              icon: const Icon(Icons.send_rounded, size: 17),
                              label: const Text('Send Test Alert'),
                            ),
                            OutlinedButton.icon(
                              key: const ValueKey('btn_manage_reminders'),
                              onPressed: _openNotificationsManager,
                              icon: const Icon(Icons.tune_rounded, size: 17),
                              label: const Text('Schedule & History'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // ── 3. Theme & Appearance ──
                _SectionHeader(
                  icon: Icons.palette_rounded,
                  title: 'Theme & Appearance',
                  accent: AppColors.violet,
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Display Mode',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            key: const ValueKey('segmented_theme_mode'),
                            segments: const [
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.system,
                                icon: Icon(
                                  Icons.brightness_auto_rounded,
                                  size: 17,
                                ),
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
                              _tapFeedback(store);
                              final mode = selection.first;
                              store.setThemeMode(mode);
                              _showSnack(
                                'Theme switched to ${_themeModeLabel(mode)}.',
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Accent Color',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          children: AppAccent.values.map((accent) {
                            final selected = store.accentColor == accent;
                            final swatchColor = isDark
                                ? accent.darkPrimary
                                : accent.lightPrimary;
                            return InkWell(
                              key: ValueKey('theme_accent_${accent.name}'),
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                _tapFeedback(store);
                                store.setAccentColor(accent);
                                _showSnack(
                                  'Accent color changed to ${accent.label}.',
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? swatchColor.withValues(
                                          alpha: isDark ? 0.22 : 0.12,
                                        )
                                      : colors.surfaceContainerHighest
                                          .withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected
                                        ? swatchColor
                                        : colors.outlineVariant,
                                    width: selected ? 1.8 : 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: swatchColor,
                                        shape: BoxShape.circle,
                                      ),
                                      child: selected
                                          ? Icon(
                                              Icons.check_rounded,
                                              size: 14,
                                              color: isDark
                                                  ? accent.darkOnPrimary
                                                  : Colors.white,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      accent.label,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: selected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: colors.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const Divider(height: 24),
                        SwitchListTile(
                          key: const ValueKey('switch_large_text'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Larger Reading Text',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          subtitle: Text(
                            'Slightly enlarges words, meanings & IPA symbols',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          value: store.largeText,
                          onChanged: (value) {
                            _tapFeedback(store);
                            store.setLargeText(value);
                            _showSnack(
                              value
                                  ? 'Larger reading text turned on.'
                                  : 'Standard text size restored.',
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // ── 4. Learning & Account ──
                _SectionHeader(
                  icon: Icons.tune_rounded,
                  title: 'Learning & Account',
                  accent: AppColors.coral,
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Daily Session Goal',
                                    style:
                                        Theme.of(context).textTheme.labelLarge,
                                  ),
                                  Text(
                                    '${store.dailyGoal} sessions per day',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton.outlined(
                              key: const ValueKey('goal_dec'),
                              onPressed: store.dailyGoal > 1
                                  ? () {
                                      _tapFeedback(store);
                                      store.setDailyGoal(store.dailyGoal - 1);
                                    }
                                  : null,
                              icon: const Icon(Icons.remove_rounded, size: 18),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                '${store.dailyGoal}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            IconButton.outlined(
                              key: const ValueKey('goal_inc'),
                              onPressed: store.dailyGoal < 10
                                  ? () {
                                      _tapFeedback(store);
                                      store.setDailyGoal(store.dailyGoal + 1);
                                    }
                                  : null,
                              icon: const Icon(Icons.add_rounded, size: 18),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: _IconBox(
                            icon: Icons.restore_rounded,
                            color: AppColors.amber,
                            isDark: isDark,
                          ),
                          title: Text(
                            'Reset Settings to Default',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          subtitle: Text(
                            'Restores sound, reminders & theme preferences',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _confirmResetPreferences(store),
                        ),
                        const Divider(height: 16),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: _IconBox(
                            icon: Icons.delete_outline_rounded,
                            color: colors.error,
                            isDark: isDark,
                          ),
                          title: Text(
                            'Reset Practice Data',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(color: colors.error),
                          ),
                          subtitle: Text(
                            'Clears completed sessions, notes & quiz history',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: colors.error,
                          ),
                          onTap: () => _confirmResetProgress(store),
                        ),
                        if (widget.onLogout != null) ...[
                          const Divider(height: 16),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: _IconBox(
                              icon: Icons.logout_rounded,
                              color: colors.error,
                              isDark: isDark,
                            ),
                            title: Text(
                              'Logout Account',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(color: colors.error),
                            ),
                            subtitle: Text(
                              'Return to the login page on this device',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: colors.error,
                            ),
                            onTap: _confirmLogout,
                          ),
                        ],
                      ],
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: isDark ? Color.lerp(accent, Colors.white, 0.35) : accent,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({
    required this.icon,
    required this.color,
    required this.isDark,
  });

  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.24 : 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        size: 19,
        color: isDark ? Color.lerp(color, Colors.white, 0.35) : color,
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.icon,
    required this.label,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fg = isDark ? colors.onPrimaryContainer : Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (isDark ? colors.surface : Colors.white)
            .withValues(alpha: isDark ? 0.45 : 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedPresetChip extends StatelessWidget {
  const _SpeedPresetChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? colors.primaryContainer
              : colors.surfaceContainerHighest.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? colors.onPrimaryContainer : colors.onSurface,
          ),
        ),
      ),
    );
  }
}
