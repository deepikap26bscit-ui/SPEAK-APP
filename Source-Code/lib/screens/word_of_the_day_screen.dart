import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/word_of_the_day_data.dart';
import '../providers/speakora_store.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/waveform_painter.dart';

class WordOfTheDayScreen extends StatefulWidget {
  const WordOfTheDayScreen({super.key});

  @override
  State<WordOfTheDayScreen> createState() => _WordOfTheDayScreenState();
}

class _WordOfTheDayScreenState extends State<WordOfTheDayScreen> {
  final _searchCtrl = TextEditingController();
  String? _speakingId;
  String? _speakingLabel;
  Timer? _pulseTimer;

  @override
  void dispose() {
    _pulseTimer?.cancel();
    _searchCtrl.dispose();
    SpeechService.stop();
    super.dispose();
  }

  Future<void> _speak(
    DailyWordEntry entry, {
    required String spokenText,
    required String label,
    double rate = 0.85,
  }) async {
    _pulseTimer?.cancel();
    setState(() {
      _speakingId = entry.id;
      _speakingLabel = label;
    });
    SpeakoraScope.of(context).markDailyWordLearned(entry.id);
    await SpeechService.speak(spokenText, rate: rate);
    _pulseTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      if (_speakingId == entry.id) {
        setState(() {
          _speakingId = null;
          _speakingLabel = null;
        });
      }
    });
  }

  List<({DateTime date, DailyWordEntry entry})> _scheduleItems() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final query = _searchCtrl.text.trim().toLowerCase();

    return List<({DateTime date, DailyWordEntry entry})>.generate(
      dailyWordEntries.length,
      (daysAgo) {
        final date = today.subtract(Duration(days: daysAgo));
        return (date: date, entry: wordOfTheDayFor(date));
      },
    ).where((item) {
      if (query.isEmpty) return true;
      final hay =
          '${item.entry.word} ${item.entry.meaning} ${item.entry.phoneticGuide} ${item.entry.example}'
              .toLowerCase();
      return hay.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final today = todayWordOfTheDay();
    final todayDate = formatShortDate(DateTime.now());
    final items = _scheduleItems();
    final learnedCount = store.learnedDailyWordCount;
    final total = dailyWordEntries.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word of the Day'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
              children: [
                // Today's Spotlight Hero
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color.lerp(
                          today.accentColor,
                          const Color(0xFF171625),
                          0.36,
                        )!,
                        today.accentColor,
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                              'TODAY · $todayDate',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton.filledTonal(
                            tooltip: store.isDailyWordBookmarked(today.id)
                                ? 'Remove favourite'
                                : 'Save to favourites',
                            onPressed: () =>
                                store.toggleDailyWordBookmark(today.id),
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.18),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(34, 34),
                              padding: EdgeInsets.zero,
                            ),
                            icon: Icon(
                              store.isDailyWordBookmarked(today.id)
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$learnedCount/$total learned',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        today.word,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${today.partOfSpeech}  ·  ${today.phoneticGuide}  ·  ${today.ipa}',
                        style: const TextStyle(
                          color: Color(0xF0FFFFFF),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        today.meaning,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15.5,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '"${today.example}"',
                          style: const TextStyle(
                            color: Color(0xF0FFFFFF),
                            fontSize: 13.5,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Memory tip: ${today.memoryTip}',
                        style: const TextStyle(
                          color: Color(0xE0FFFFFF),
                          fontSize: 12.5,
                        ),
                      ),
                      if (_speakingId == today.id &&
                          _speakingLabel != null) ...[
                        const SizedBox(height: 12),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AnimatedWaveform(
                              active: true,
                              barCount: 6,
                              height: 16,
                              barWidth: 2.5,
                              spacing: 2,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Speaking: $_speakingLabel',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _speak(
                              today,
                              spokenText: today.spokenWord,
                              label: today.word,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: today.accentColor,
                            ),
                            icon: const Icon(Icons.volume_up_rounded, size: 19),
                            label: const Text('Listen'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _speak(
                              today,
                              spokenText: today.spokenWord,
                              label: 'Slow: ${today.word}',
                              rate: 0.58,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.55),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(
                              Icons.slow_motion_video_rounded,
                              size: 18,
                            ),
                            label: const Text('Slow'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _speak(
                              today,
                              spokenText: today.spokenExample,
                              label: 'Example',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(
                              Icons.record_voice_over_rounded,
                              size: 18,
                            ),
                            label: const Text('Example'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Search bar
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search all 31 daily words...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  '31-Day Calendar',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'One fresh English word appears every day — replay any word anytime.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),

                ...items.map((item) {
                  final entry = item.entry;
                  final dateLabel = formatShortDate(item.date);
                  final isToday = item.entry.id == today.id &&
                      item.date.day == DateTime.now().day &&
                      item.date.month == DateTime.now().month;
                  final learned = store.isDailyWordLearned(entry.id);
                  final speaking = _speakingId == entry.id;
                  final accent = entry.accentColor;
                  final fg = isDark
                      ? Color.lerp(accent, Colors.white, 0.36)!
                      : accent;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: speaking || isToday
                              ? accent
                              : colors.outlineVariant,
                          width: speaking || isToday ? 1.6 : 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(
                                      alpha: isDark ? 0.24 : 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    isToday ? 'TODAY · $dateLabel' : dateLabel,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: fg,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  tooltip: store.isDailyWordBookmarked(entry.id)
                                      ? 'Remove favourite'
                                      : 'Save to favourites',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () =>
                                      store.toggleDailyWordBookmark(entry.id),
                                  icon: Icon(
                                    store.isDailyWordBookmarked(entry.id)
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 19,
                                    color: store.isDailyWordBookmarked(entry.id)
                                        ? AppColors.rose
                                        : colors.onSurfaceVariant,
                                  ),
                                ),
                                IconButton(
                                  tooltip: learned
                                      ? 'Mark unlearned'
                                      : 'Mark learned',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () =>
                                      store.toggleDailyWordLearned(entry.id),
                                  icon: Icon(
                                    learned
                                        ? Icons.check_circle_rounded
                                        : Icons.check_circle_outline_rounded,
                                    size: 20,
                                    color: learned
                                        ? (isDark
                                            ? const Color(0xFF3CCAB6)
                                            : AppColors.teal)
                                        : colors.onSurfaceVariant,
                                  ),
                                ),
                                IconButton.filledTonal(
                                  tooltip: 'Listen to ${entry.word}',
                                  onPressed: () => _speak(
                                    entry,
                                    spokenText: entry.spokenWord,
                                    label: entry.word,
                                  ),
                                  style: IconButton.styleFrom(
                                    backgroundColor: speaking
                                        ? accent
                                        : accent.withValues(
                                            alpha: isDark ? 0.26 : 0.12,
                                          ),
                                    foregroundColor:
                                        speaking ? Colors.white : fg,
                                    minimumSize: const Size(34, 34),
                                    padding: EdgeInsets.zero,
                                  ),
                                  icon: Icon(
                                    speaking
                                        ? Icons.graphic_eq_rounded
                                        : Icons.volume_up_rounded,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              entry.word,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${entry.partOfSpeech}  ·  ${entry.phoneticGuide}  ·  ${entry.ipa}',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: fg,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              entry.meaning,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: colors.onSurface),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '"${entry.example}"',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontStyle: FontStyle.italic),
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
