import 'package:material_ui/material_ui.dart';

import '../models/practice_resource.dart';
import '../providers/speakora_store.dart';

Future<void> showAddResourceSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => const _AddResourceSheet(),
  );
}

class _AddResourceSheet extends StatefulWidget {
  const _AddResourceSheet();

  @override
  State<_AddResourceSheet> createState() => _AddResourceSheetState();
}

class _AddResourceSheetState extends State<_AddResourceSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _ipaCtrl = TextEditingController();
  final _wordsCtrl = TextEditingController();
  final _tipCtrl = TextEditingController();
  final _sentenceCtrl = TextEditingController();

  ResourceCategory _category = ResourceCategory.vowels;
  DifficultyLevel _level = DifficultyLevel.beginner;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _ipaCtrl.dispose();
    _wordsCtrl.dispose();
    _tipCtrl.dispose();
    _sentenceCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final rawWords = _wordsCtrl.text
        .split(',')
        .map((w) => w.trim())
        .where((w) => w.isNotEmpty)
        .toList();

    final drills = rawWords.map((word) {
      return WordDrill(
        word: word,
        ipa: _ipaCtrl.text.trim().isEmpty ? '/·/' : _ipaCtrl.text.trim(),
        syllables: <String>[word],
        stressedIndex: 0,
        cue: 'Say slowly twice, focusing on clarity and even breath.',
      );
    }).toList();

    final resource = PracticeResource(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      subtitle: 'Custom ${_category.shortLabel.toLowerCase()} practice card',
      ipaSymbol: _ipaCtrl.text.trim().isEmpty ? '/·/' : _ipaCtrl.text.trim(),
      category: _category,
      level: _level,
      durationMinutes: drills.length <= 3 ? 3 : 5,
      summary: _tipCtrl.text.trim().isEmpty
          ? 'Personal pronunciation card added to your organized Speakora library.'
          : _tipCtrl.text.trim(),
      tags: <String>['custom', _category.name, _level.name],
      mouthGuide: MouthGuide(
        lips: 'Keep lips relaxed and shape the target sound deliberately.',
        tongue: 'Notice exact tongue contact before releasing the vowel.',
        airflow: 'Use calm, supported breath for consistent clarity.',
        commonMistake: 'Rushing through unfamiliar syllables.',
        proTip: _tipCtrl.text.trim().isEmpty
            ? 'Repeat slowly three times with a brief pause after each word.'
            : _tipCtrl.text.trim(),
      ),
      words: drills.isEmpty
          ? <WordDrill>[
              WordDrill(
                word: _titleCtrl.text.trim(),
                ipa: _ipaCtrl.text.trim().isEmpty ? '/·/' : _ipaCtrl.text.trim(),
                syllables: <String>[_titleCtrl.text.trim()],
                stressedIndex: 0,
                cue: 'Practice calmly aloud.',
              ),
            ]
          : drills,
      sentences: _sentenceCtrl.text.trim().isEmpty
          ? <String>['Practice "${_titleCtrl.text.trim()}" slowly in a natural sentence.']
          : <String>[_sentenceCtrl.text.trim()],
      isCustom: true,
    );

    SpeakoraScope.of(context).addCustomResource(resource);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added "${resource.title}" to your library'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Add Practice Resource',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 22,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Organize tricky words, phrases, or personal speaking notes.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _titleCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Resource Title *',
                  hintText: 'e.g., Interview Vocabulary',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<ResourceCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: ResourceCategory.values
                          .map(
                            (cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(cat.shortLabel),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _category = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<DifficultyLevel>(
                      initialValue: _level,
                      decoration: const InputDecoration(labelText: 'Level'),
                      items: DifficultyLevel.values
                          .map(
                            (lvl) => DropdownMenuItem(
                              value: lvl,
                              child: Text(lvl.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _level = value);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ipaCtrl,
                decoration: const InputDecoration(
                  labelText: 'IPA Symbol (optional)',
                  hintText: 'e.g., /θ/ or /ˈkɒn.træst/',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _wordsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Practice Words (comma-separated)',
                  hintText: 'e.g., schedule, genuine, articulate',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tipCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Mouth or Stress Tip (optional)',
                  hintText: 'Reminder for tongue placement or stressed beat',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sentenceCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Example Sentence (optional)',
                  hintText: 'A short line to practice aloud',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Save to Library'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
