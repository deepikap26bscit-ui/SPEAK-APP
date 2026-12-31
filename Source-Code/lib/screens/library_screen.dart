import 'package:material_ui/material_ui.dart';

import '../models/practice_resource.dart';
import '../providers/speakora_store.dart';
import '../widgets/add_resource_sheet.dart';
import '../widgets/resource_card.dart';

enum _SortOption {
  recommended,
  alphabetical,
  shortest;

  String get label => switch (this) {
        _SortOption.recommended => 'Recommended',
        _SortOption.alphabetical => 'A – Z',
        _SortOption.shortest => 'Shortest first',
      };
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.onOpenResource,
    this.initialCategory,
    this.categoryRevision = 0,
    this.initialSearchQuery = '',
    this.searchRevision = 0,
  });

  final ValueChanged<PracticeResource> onOpenResource;
  final ResourceCategory? initialCategory;
  final int categoryRevision;
  final String initialSearchQuery;
  final int searchRevision;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _searchCtrl = TextEditingController();
  ResourceCategory? _selectedCategory;
  DifficultyLevel? _selectedLevel;
  bool _savedOnly = false;
  _SortOption _sort = _SortOption.recommended;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    if (widget.initialSearchQuery.isNotEmpty) {
      _searchCtrl.text = widget.initialSearchQuery;
    }
  }

  @override
  void didUpdateWidget(covariant LibraryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.categoryRevision != oldWidget.categoryRevision) {
      setState(() {
        _selectedCategory = widget.initialCategory;
        _savedOnly = false;
      });
    }
    if (widget.searchRevision != oldWidget.searchRevision) {
      setState(() {
        _searchCtrl.text = widget.initialSearchQuery;
        _selectedCategory = null;
        _selectedLevel = null;
        _savedOnly = false;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _searchCtrl.clear();
      _selectedCategory = null;
      _selectedLevel = null;
      _savedOnly = false;
      _sort = _SortOption.recommended;
    });
  }

  List<PracticeResource> _filtered(SpeakoraStore store) {
    final query = _searchCtrl.text.trim().toLowerCase();
    final items = store.allResources.where((item) {
      if (_selectedCategory != null && item.category != _selectedCategory) {
        return false;
      }
      if (_selectedLevel != null && item.level != _selectedLevel) {
        return false;
      }
      if (_savedOnly && !store.isBookmarked(item.id)) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack = <String>[
          item.title,
          item.subtitle,
          item.ipaSymbol,
          item.category.label,
          item.level.label,
          ...item.tags,
          ...item.words.map((w) => w.word),
        ].join(' ').toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case _SortOption.alphabetical:
        items.sort((a, b) => a.title.compareTo(b.title));
      case _SortOption.shortest:
        items.sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
      case _SortOption.recommended:
        break;
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final results = _filtered(store);
    final hasFilters = _selectedCategory != null ||
        _selectedLevel != null ||
        _savedOnly ||
        _searchCtrl.text.trim().isNotEmpty;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resource Library',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${store.allResources.length} organized pronunciation guides',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => showAddResourceSheet(context),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Search box
          TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search sounds, IPA, words, or topics...',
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
          const SizedBox(height: 14),

          // Category chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                    showCheckmark: false,
                  ),
                ),
                ...ResourceCategory.values.map((category) {
                  final selected = _selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(
                        category.icon,
                        size: 15,
                        color: selected ? Colors.white : category.accentColor,
                      ),
                      label: Text(category.shortLabel),
                      selected: selected,
                      onSelected: (_) => setState(
                        () => _selectedCategory = selected ? null : category,
                      ),
                      showCheckmark: false,
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Level, Saved & Sort controls
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  avatar: Icon(
                    _savedOnly
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 15,
                    color: _savedOnly ? Colors.white : colors.secondary,
                  ),
                  label: const Text('Saved'),
                  selected: _savedOnly,
                  onSelected: (value) => setState(() => _savedOnly = value),
                  showCheckmark: false,
                ),
                const SizedBox(width: 8),
                ...DifficultyLevel.values.map((level) {
                  final selected = _selectedLevel == level;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(level.label),
                      selected: selected,
                      onSelected: (_) => setState(
                        () => _selectedLevel = selected ? null : level,
                      ),
                      showCheckmark: false,
                    ),
                  );
                }),
                PopupMenuButton<_SortOption>(
                  initialValue: _sort,
                  tooltip: 'Sort resources',
                  onSelected: (value) => setState(() => _sort = value),
                  itemBuilder: (context) => _SortOption.values
                      .map(
                        (opt) => PopupMenuItem<_SortOption>(
                          value: opt,
                          child: Row(
                            children: [
                              if (opt == _sort)
                                Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: colors.primary,
                                )
                              else
                                const SizedBox(width: 18),
                              const SizedBox(width: 8),
                              Text(opt.label),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.sort_rounded,
                          size: 16,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _sort.label,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.onSurface,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Category summary grid when browsing unfiltered
          if (!hasFilters) ...[
            const SizedBox(height: 18),
            Text(
              'Browse by Category',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.75,
              ),
              itemCount: ResourceCategory.values.length,
              itemBuilder: (context, index) {
                final category = ResourceCategory.values[index];
                final total = store.totalCountInCategory(category);
                final done = store.completedCountInCategory(category);
                final accent = category.accentColor;
                final isDark = Theme.of(context).brightness == Brightness.dark;

                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => setState(() => _selectedCategory = category),
                    borderRadius: BorderRadius.circular(22),
                    child: Padding(
                      padding: const EdgeInsets.all(13),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: accent.withValues(
                                    alpha: isDark ? 0.24 : 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  category.icon,
                                  size: 17,
                                  color: isDark
                                      ? Color.lerp(accent, Colors.white, 0.35)
                                      : accent,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '$done/$total',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                category.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(fontSize: 13.5),
                              ),
                              Text(
                                category.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(fontSize: 10.5),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],

          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                _selectedCategory == null
                    ? 'All Practice Guides'
                    : _selectedCategory!.label,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${results.length}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                ),
              ),
              const Spacer(),
              if (hasFilters)
                TextButton(
                  onPressed: _clearFilters,
                  child: const Text('Clear'),
                ),
            ],
          ),
          const SizedBox(height: 10),

          if (results.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 36,
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 42,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No matching resources',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Try clearing a filter or add your own custom pronunciation card.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      children: [
                        OutlinedButton(
                          onPressed: _clearFilters,
                          child: const Text('Reset Filters'),
                        ),
                        FilledButton.icon(
                          onPressed: () => showAddResourceSheet(context),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Add Card'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          else
            ...results.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ResourceCard(
                  resource: item,
                  onTap: () => widget.onOpenResource(item),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
