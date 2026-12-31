import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/practice_resource.dart';
import '../providers/speakora_store.dart';
import '../theme/app_theme.dart';
import '../widgets/waveform_painter.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.resource});

  final PracticeResource resource;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late final TextEditingController _noteCtrl;
  ConfidenceLevel _confidence = ConfidenceLevel.gettingThere;
  bool _initialized = false;

  // Guided cadence pacer state
  bool _pacing = false;
  int _activeWordIndex = -1;
  int _activeSentence = 0;
  int _speedIndex = 1; // 0 = Slow, 1 = Natural, 2 = Brisk
  Timer? _timer;

  static const _paceSpeeds = <({String label, int ms})>[
    (label: 'Slow', ms: 1600),
    (label: 'Natural', ms: 1100),
    (label: 'Brisk', ms: 750),
  ];

  @override
  void initState() {
    super.initState();
    _noteCtrl = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final store = SpeakoraScope.of(context);
      _noteCtrl.text = store.noteFor(widget.resource.id);
      final savedConf = store.confidenceFor(widget.resource.id);
      if (savedConf != null) {
        _confidence = savedConf;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          store.markLastOpened(widget.resource.id);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _togglePacer() {
    if (_pacing) {
      _timer?.cancel();
      setState(() => _pacing = false);
      return;
    }
    final total = widget.resource.words.length;
    if (total == 0) return;

    setState(() {
      _pacing = true;
      _activeWordIndex = (_activeWordIndex < 0 || _activeWordIndex >= total)
          ? 0
          : _activeWordIndex;
    });
    _timer?.cancel();
    _timer = Timer.periodic(
      Duration(milliseconds: _paceSpeeds[_speedIndex].ms),
      (_) {
        if (!mounted) return;
        setState(() {
          _activeWordIndex = (_activeWordIndex + 1) % total;
        });
      },
    );
  }

  void _setSpeed(int idx) {
    final wasRunning = _pacing;
    _timer?.cancel();
    setState(() => _speedIndex = idx);
    if (wasRunning) {
      _pacing = false;
      _togglePacer();
    }
  }

  void _completeSession() {
    final store = SpeakoraScope.of(context);
    store.saveNote(widget.resource.id, _noteCtrl.text);
    store.logSession(
      resource: widget.resource,
      confidence: _confidence,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Session saved for "${widget.resource.title}" · +35 XP',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Custom Resource?'),
        content: Text(
          'Remove "${widget.resource.title}" from your personal library?',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      SpeakoraScope.of(context).deleteCustomResource(widget.resource.id);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final resource = widget.resource;
    final colors = Theme.of(context).colorScheme;
    final accent = resource.category.accentColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bookmarked = store.isBookmarked(resource.id);
    final practicedCount = store.practicedWordCount(resource.id);
    final progress = store.resourceProgress(resource);

    return Scaffold(
      appBar: AppBar(
        title: Text(resource.category.label),
        actions: [
          IconButton(
            tooltip: bookmarked ? 'Remove bookmark' : 'Save resource',
            onPressed: () => store.toggleBookmark(resource.id),
            icon: Icon(
              bookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: bookmarked ? colors.secondary : null,
            ),
          ),
          if (resource.isCustom)
            IconButton(
              tooltip: 'Delete custom resource',
              onPressed: _confirmDelete,
              icon: Icon(Icons.delete_outline_rounded, color: colors.error),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
        children: [
          // Gradient Sound Hero Card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(accent, const Color(0xFF171625), 0.32)!,
                  accent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: isDark ? 0.22 : 0.28),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        resource.ipaSymbol,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${resource.level.label} · ${resource.durationMinutes} min',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  resource.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  resource.subtitle,
                  style: const TextStyle(
                    color: Color(0xF0FFFFFF),
                    fontSize: 14.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                // Guided cadence player strip
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      IconButton.filled(
                        onPressed: _togglePacer,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: accent,
                        ),
                        icon: Icon(
                          _pacing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _pacing && _activeWordIndex >= 0
                                  ? 'Speak: ${resource.words[_activeWordIndex].word}'
                                  : 'Guided Visual Pacer',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            AnimatedWaveform(
                              active: _pacing,
                              barCount: 14,
                              height: 20,
                              barWidth: 3,
                              spacing: 2.5,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text(
                      'Pace:',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ...List<Widget>.generate(_paceSpeeds.length, (idx) {
                      final selected = _speedIndex == idx;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: GestureDetector(
                          onTap: () => _setSpeed(idx),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _paceSpeeds[idx].label,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: selected ? accent : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Summary & Progress note
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Why this matters',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    resource.summary,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSurface,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Mouth & Tongue Positioning Guide
          Text(
            'Articulation Guide',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _GuideRow(
                    icon: Icons.sentiment_satisfied_alt_rounded,
                    color: AppColors.coral,
                    title: 'Lips & Jaw',
                    detail: resource.mouthGuide.lips,
                  ),
                  const Divider(height: 22),
                  _GuideRow(
                    icon: Icons.record_voice_over_rounded,
                    color: AppColors.indigo,
                    title: 'Tongue Placement',
                    detail: resource.mouthGuide.tongue,
                  ),
                  const Divider(height: 22),
                  _GuideRow(
                    icon: Icons.air_rounded,
                    color: AppColors.sky,
                    title: 'Airflow & Voice',
                    detail: resource.mouthGuide.airflow,
                  ),
                  const Divider(height: 22),
                  _GuideRow(
                    icon: Icons.warning_amber_rounded,
                    color: AppColors.amber,
                    title: 'Watch Out For',
                    detail: resource.mouthGuide.commonMistake,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.teal.withValues(alpha: isDark ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 18,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            resource.mouthGuide.proTip,
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurface,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Interactive Word Drills
          Row(
            children: [
              Text(
                'Word Drills',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              Text(
                '$practicedCount / ${resource.words.length} practiced',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: accent.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 12),
          ...List<Widget>.generate(resource.words.length, (idx) {
            final item = resource.words[idx];
            final practiced = store.isWordPracticed(resource.id, item.word);
            final highlighted = _pacing && idx == _activeWordIndex;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: highlighted
                        ? accent
                        : (practiced
                            ? AppColors.teal.withValues(alpha: 0.55)
                            : colors.outlineVariant),
                    width: highlighted ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  onTap: () => store.toggleWordPracticed(resource.id, item.word),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            practiced
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: practiced
                                ? AppColors.teal
                                : colors.onSurfaceVariant,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.word,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontSize: 16.5),
                                    ),
                                  ),
                                  Text(
                                    item.ipa,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? Color.lerp(
                                              accent,
                                              Colors.white,
                                              0.35,
                                            )
                                          : accent,
                                    ),
                                  ),
                                ],
                              ),
                              if (item.syllables.length > 1) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: List<Widget>.generate(
                                    item.syllables.length,
                                    (sIdx) {
                                      final stressed =
                                          sIdx == item.stressedIndex;
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: stressed
                                              ? accent.withValues(
                                                  alpha: isDark ? 0.30 : 0.14,
                                                )
                                              : colors.surfaceContainerHighest,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          item.syllables[sIdx],
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: stressed
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            color: stressed
                                                ? (isDark
                                                    ? Colors.white
                                                    : accent)
                                                : colors.onSurfaceVariant,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                              if (item.cue.isNotEmpty) ...[
                                const SizedBox(height: 7),
                                Text(
                                  item.cue,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontSize: 13),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 16),

          // Practice Sentences
          Text(
            'Sentences to Read Aloud',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Tap a line to spotlight it as you practice.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          ...List<Widget>.generate(resource.sentences.length, (idx) {
            final active = _activeSentence == idx;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => setState(() => _activeSentence = idx),
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: active
                        ? accent.withValues(alpha: isDark ? 0.22 : 0.09)
                        : colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: active ? accent : colors.outlineVariant,
                      width: active ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: active
                              ? accent
                              : colors.surfaceContainerHighest,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${idx + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: active
                                  ? Colors.white
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          resource.sentences[idx],
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight: active
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 18),

          // Self-Check & Personal Note
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Self-Check Confidence',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ConfidenceLevel.values.map((level) {
                      final selected = _confidence == level;
                      return ChoiceChip(
                        avatar: Icon(
                          level.icon,
                          size: 16,
                          color: selected ? Colors.white : level.color,
                        ),
                        label: Text(level.label),
                        selected: selected,
                        selectedColor: level.color,
                        onSelected: (_) => setState(() => _confidence = level),
                        showCheckmark: false,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Personal Practice Note',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 3,
                    onChanged: (value) => store.saveNote(resource.id, value),
                    decoration: const InputDecoration(
                      hintText:
                          'Jot down words to revisit, lip reminders, or speed goals...',
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _completeSession,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Complete Session (+35 XP)'),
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

class _GuideRow extends StatelessWidget {
  const _GuideRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.22 : 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 19,
            color: isDark ? Color.lerp(color, Colors.white, 0.34) : color,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 3),
              Text(
                detail,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 13.5,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
