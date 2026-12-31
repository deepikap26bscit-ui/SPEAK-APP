import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/listening_data.dart';
import '../providers/speakora_store.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/waveform_painter.dart';

enum _PlayerStatus {
  ready,
  playing,
  paused,
  completed;

  String get badge => switch (this) {
        _PlayerStatus.ready => 'READY',
        _PlayerStatus.playing => 'PLAYING',
        _PlayerStatus.paused => 'PAUSED',
        _PlayerStatus.completed => 'COMPLETED',
      };
}

class ListeningPracticeScreen extends StatefulWidget {
  const ListeningPracticeScreen({super.key});

  @override
  State<ListeningPracticeScreen> createState() =>
      _ListeningPracticeScreenState();
}

class _ListeningPracticeScreenState extends State<ListeningPracticeScreen> {
  ListeningGroup? _selectedGroup;
  int _currentIndex = 0;
  int _speedIndex = 1; // 0 = Slow, 1 = Normal, 2 = Clear
  bool _autoAdvance = true;
  bool _blindMode = false;
  bool _revealed = true;
  _PlayerStatus _status = _PlayerStatus.ready;
  int _elapsedMs = 0;
  Timer? _tickTimer;

  static const _tickMs = 100;
  static const _speeds = <({String label, double rate})>[
    (label: 'Slow', rate: 0.65),
    (label: 'Normal', rate: 0.85),
    (label: 'Clear', rate: 1.0),
  ];

  @override
  void dispose() {
    _tickTimer?.cancel();
    SpeechService.stop();
    super.dispose();
  }

  double get _currentRate => _speeds[_speedIndex].rate;

  ListeningTrack get _currentTrack => listeningTracks[_currentIndex];

  int get _effectiveDurationMs {
    final effectiveRate =
        (_currentRate * SpeechService.speedMultiplier).clamp(0.4, 1.8);
    return (_currentTrack.durationMs / effectiveRate).round();
  }

  void _showMutedNotice() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Pronunciation audio is muted. Turn on sound in Settings.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  String _formatClock(int ms) {
    final totalSeconds = (ms / 1000).floor().clamp(0, 599);
    final mins = totalSeconds ~/ 60;
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _startTickTimer() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(milliseconds: _tickMs), (_) {
      if (!mounted || _status != _PlayerStatus.playing) return;
      final duration = _effectiveDurationMs;
      final nextElapsed = _elapsedMs + _tickMs;
      if (nextElapsed >= duration) {
        _tickTimer?.cancel();
        SpeakoraScope.of(context).markListeningCompleted(_currentTrack.id);
        if (_autoAdvance && _currentIndex + 1 < listeningTracks.length) {
          _selectAndPlay(_currentIndex + 1);
        } else {
          setState(() {
            _elapsedMs = duration;
            _status = _PlayerStatus.completed;
          });
        }
      } else {
        setState(() => _elapsedMs = nextElapsed);
      }
    });
  }

  Future<void> _play() async {
    if (_status == _PlayerStatus.playing) return;
    if (!SpeechService.isEnabled) {
      _showMutedNotice();
      return;
    }

    if (_status == _PlayerStatus.paused && _elapsedMs < _effectiveDurationMs) {
      setState(() => _status = _PlayerStatus.playing);
      _startTickTimer();
      final resumed = await SpeechService.resume();
      if (!resumed && mounted && _status == _PlayerStatus.playing) {
        // Android TTS lacks mid-utterance resume — re-speak the active cue cleanly.
        await SpeechService.speak(
          _currentTrack.spokenPrompt,
          rate: _currentRate,
        );
      }
      return;
    }

    await _replay();
  }

  Future<void> _pause() async {
    if (_status != _PlayerStatus.playing) return;
    _tickTimer?.cancel();
    setState(() => _status = _PlayerStatus.paused);
    await SpeechService.pause();
  }

  Future<void> _replay() async {
    _tickTimer?.cancel();
    if (!SpeechService.isEnabled) {
      _showMutedNotice();
      return;
    }
    setState(() {
      _elapsedMs = 0;
      _status = _PlayerStatus.playing;
    });
    SpeakoraScope.of(context).markListeningCompleted(_currentTrack.id);
    _startTickTimer();
    await SpeechService.stop();
    await SpeechService.speak(
      _currentTrack.spokenPrompt,
      rate: _currentRate,
    );
  }

  Future<void> _selectAndPlay(int globalIndex) async {
    final safeIdx = globalIndex.clamp(0, listeningTracks.length - 1);
    _tickTimer?.cancel();
    if (!SpeechService.isEnabled) {
      setState(() {
        _currentIndex = safeIdx;
        _elapsedMs = 0;
        _revealed = !_blindMode;
        _status = _PlayerStatus.ready;
      });
      _showMutedNotice();
      return;
    }
    setState(() {
      _currentIndex = safeIdx;
      _elapsedMs = 0;
      _revealed = !_blindMode;
      _status = _PlayerStatus.playing;
    });
    SpeakoraScope.of(context).markListeningCompleted(_currentTrack.id);
    _startTickTimer();
    await SpeechService.stop();
    await SpeechService.speak(
      _currentTrack.spokenPrompt,
      rate: _currentRate,
    );
  }

  void _stepTrack(int delta) {
    final total = listeningTracks.length;
    final next = (_currentIndex + delta + total) % total;
    _selectAndPlay(next);
  }

  List<ListeningTrack> _filteredTracks() {
    if (_selectedGroup == null) return listeningTracks;
    return listeningTracks.where((t) => t.group == _selectedGroup).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final track = _currentTrack;
    final accent = track.accentColor;
    final deep = Color.lerp(accent, const Color(0xFF171625), 0.38)!;
    final duration = _effectiveDurationMs;
    final progress = duration <= 0 ? 0.0 : (_elapsedMs / duration).clamp(0.0, 1.0);
    final visibleTracks = _filteredTracks();
    final completedCount = store.completedListeningCount;
    final showDetails = !_blindMode || _revealed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listening Practice'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1020),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
              children: [
                // Now Playing Audio Player Card
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [deep, accent],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: isDark ? 0.24 : 0.28),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top row badges
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${_status.badge} · ${_currentIndex + 1}/${listeningTracks.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              track.group.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Word / Blind mode reveal panel
                      if (showDetails) ...[
                        Text(
                          track.word,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${track.phoneticGuide}  ·  ${track.ipa}',
                          style: const TextStyle(
                            color: Color(0xF0FFFFFF),
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          track.meaning,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            height: 1.38,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '"${track.example}"',
                                style: const TextStyle(
                                  color: Color(0xF2FFFFFF),
                                  fontSize: 13.5,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Focus: ${track.listeningFocus}',
                                style: const TextStyle(
                                  color: Color(0xD8FFFFFF),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 24,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.hearing_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Ear-Training Mode',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Press Play to listen carefully, then tap Reveal.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton.tonal(
                                onPressed: () => setState(() => _revealed = true),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: accent,
                                ),
                                child: const Text('Reveal Word & Meaning'),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),

                      // Animated Waveform
                      Center(
                        child: AnimatedWaveform(
                          active: _status == _PlayerStatus.playing,
                          barCount: 18,
                          height: 34,
                          barWidth: 3.5,
                          spacing: 3,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Progress bar + elapsed clock
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: Colors.white.withValues(alpha: 0.24),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            _formatClock(_elapsedMs),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _formatClock(duration),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Primary working Play, Pause, Replay + Skip controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton.filledTonal(
                            tooltip: 'Previous word',
                            onPressed: () => _stepTrack(-1),
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.16),
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.skip_previous_rounded),
                          ),
                          const SizedBox(width: 10),
                          FilledButton.icon(
                            onPressed: _status == _PlayerStatus.playing
                                ? null
                                : _play,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: accent,
                              disabledBackgroundColor:
                                  Colors.white.withValues(alpha: 0.35),
                              disabledForegroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                            ),
                            icon: const Icon(Icons.play_arrow_rounded, size: 22),
                            label: const Text('Play'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: _status == _PlayerStatus.playing
                                ? _pause
                                : null,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              disabledForegroundColor: Colors.white38,
                              side: BorderSide(
                                color: _status == _PlayerStatus.playing
                                    ? Colors.white.withValues(alpha: 0.75)
                                    : Colors.white24,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(Icons.pause_rounded, size: 20),
                            label: const Text('Pause'),
                          ),
                          const SizedBox(width: 10),
                          IconButton.filledTonal(
                            tooltip: 'Next word',
                            onPressed: () => _stepTrack(1),
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.16),
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.skip_next_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: TextButton.icon(
                          onPressed: _replay,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.replay_rounded, size: 19),
                          label: const Text(
                            'Replay Audio',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Settings & Progress Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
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
                                    'Listening Progress',
                                    style:
                                        Theme.of(context).textTheme.labelLarge,
                                  ),
                                  Text(
                                    '$completedCount of ${listeningTracks.length} tracks listened',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${((completedCount / listeningTracks.length) * 100).round()}%',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: colors.primary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: (completedCount / listeningTracks.length)
                                .clamp(0.0, 1.0),
                            minHeight: 7,
                            backgroundColor: colors.surfaceContainerHighest,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Speed:',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            ...List<Widget>.generate(_speeds.length, (idx) {
                              return ChoiceChip(
                                label: Text(_speeds[idx].label),
                                selected: _speedIndex == idx,
                                onSelected: (_) =>
                                    setState(() => _speedIndex = idx),
                                showCheckmark: false,
                              );
                            }),
                          ],
                        ),
                        const Divider(height: 22),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            'Auto-advance to next word',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          value: _autoAdvance,
                          onChanged: (v) => setState(() => _autoAdvance = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            'Ear-training blind mode',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          subtitle: Text(
                            'Hide word spelling until you listen and reveal',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          value: _blindMode,
                          onChanged: (v) => setState(() {
                            _blindMode = v;
                            _revealed = !v;
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Group filter chips
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('All (${listeningTracks.length})'),
                          selected: _selectedGroup == null,
                          onSelected: (_) =>
                              setState(() => _selectedGroup = null),
                          showCheckmark: false,
                        ),
                      ),
                      ...ListeningGroup.values.map((group) {
                        final selected = _selectedGroup == group;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            avatar: Icon(
                              group.icon,
                              size: 15,
                              color:
                                  selected ? Colors.white : group.accentColor,
                            ),
                            label: Text(group.label),
                            selected: selected,
                            onSelected: (_) => setState(
                              () => _selectedGroup = selected ? null : group,
                            ),
                            showCheckmark: false,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Playlist tracks
                Text(
                  'Listening Tracks',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                ...visibleTracks.map((item) {
                  final globalIdx =
                      listeningTracks.indexWhere((t) => t.id == item.id);
                  final active = globalIdx == _currentIndex;
                  final playingHere =
                      active && _status == _PlayerStatus.playing;
                  final pausedHere =
                      active && _status == _PlayerStatus.paused;
                  final done = store.isListeningCompleted(item.id);
                  final fg = isDark
                      ? Color.lerp(item.accentColor, Colors.white, 0.36)!
                      : item.accentColor;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: active
                              ? item.accentColor
                              : colors.outlineVariant,
                          width: active ? 1.7 : 1,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        onTap: () {
                          if (playingHere) {
                            _pause();
                          } else if (pausedHere) {
                            _play();
                          } else {
                            _selectAndPlay(globalIdx);
                          }
                        },
                        leading: CircleAvatar(
                          backgroundColor: playingHere
                              ? item.accentColor
                              : item.accentColor
                                  .withValues(alpha: isDark ? 0.24 : 0.12),
                          foregroundColor: playingHere ? Colors.white : fg,
                          child: Icon(
                            playingHere
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                        ),
                        title: Text(
                          item.word,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: active ? fg : null),
                        ),
                        subtitle: Text(
                          '${item.phoneticGuide} · ${item.ipa}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (done)
                              Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: Icon(
                                  Icons.check_circle_rounded,
                                  size: 18,
                                  color: isDark
                                      ? const Color(0xFF3CCAB6)
                                      : AppColors.teal,
                                ),
                              ),
                            IconButton(
                              tooltip: 'Replay ${item.word}',
                              onPressed: () {
                                if (active) {
                                  _replay();
                                } else {
                                  _selectAndPlay(globalIdx);
                                }
                              },
                              icon: const Icon(Icons.replay_rounded, size: 19),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
