import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/item_card.dart';
import '../../../../shared/widgets/shimmer_widgets.dart';
import '../../domain/entities/item_entity.dart';
import '../providers/items_provider.dart';

/// Tabbed listing page: Lost / Found / Share with search + category filter.
class ItemsListPage extends ConsumerStatefulWidget {
  const ItemsListPage({super.key, this.initialType = 'lost'});

  final String initialType;

  @override
  ConsumerState<ItemsListPage> createState() => _ItemsListPageState();
}

class _ItemsListPageState extends ConsumerState<ItemsListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _searchCtrl = TextEditingController();
  String _selectedCategory = '';
  DateTime? _selectedDate;
  String _selectedLocation = '';

  // One filter per tab type
  static const _types = ['lost', 'found', 'share'];

  @override
  void initState() {
    super.initState();
    final initialIndex = _types.indexOf(widget.initialType);
    _tabs = TabController(
      length: 3,
      vsync: this,
      initialIndex: initialIndex < 0 ? 0 : initialIndex,
    );
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }



  void _applySearch() {
    // Calling setState() will rebuild the page, causing all _ItemsTabView 
    // widgets to watch their respective providers with the updated filter values.
    // Riverpod's family will automatically handle fetching for the new keys.
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // ─── Search Bar ──────────────────────────────────────────────
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchCtrl,
                  onSubmitted: (_) => _applySearch(),
                  decoration: InputDecoration(
                    hintText: 'Search items…',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              _applySearch();
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                  ),
                ),
              ),

              // ─── Tabs ────────────────────────────────────────────────────
              TabBar(
                controller: _tabs,
                tabs: const [
                  Tab(text: '🔴 Lost'),
                  Tab(text: '🟢 Found'),
                  Tab(text: '🤝 Share'),
                ],
                labelColor: AppColors.accent,
                unselectedLabelColor:
                    isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                indicatorColor: AppColors.accent,
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // ─── Filters Row ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _CategoryChips(
                    selected: _selectedCategory,
                    onChanged: (cat) {
                      setState(() => _selectedCategory = cat);
                      _applySearch();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                _FilterIconButton(
                  icon: Icons.calendar_today_rounded,
                  isActive: _selectedDate != null,
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate ?? DateTime.now(),
                      firstDate: DateTime(2024),
                      lastDate: DateTime.now().add(const Duration(days: 1)),
                    );
                    if (date != null) {
                      setState(() => _selectedDate = date);
                      _applySearch();
                    }
                  },
                  onClear: () {
                    setState(() => _selectedDate = null);
                    _applySearch();
                  },
                ),
                const SizedBox(width: 8),
                _FilterIconButton(
                  icon: Icons.location_on_rounded,
                  isActive: _selectedLocation.isNotEmpty,
                  onTap: () async {
                    final loc = await _showLocationDialog();
                    if (loc != null) {
                      setState(() => _selectedLocation = loc);
                      _applySearch();
                    }
                  },
                  onClear: () {
                    setState(() => _selectedLocation = '');
                    _applySearch();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ─── Tab Views ────────────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: _types
                  .map(
                    (type) => _ItemsTabView(
                      key: ValueKey('tab_$type'),
                      filter: ItemsFilter(
                        type: type,
                        search: _searchCtrl.text.trim(),
                        category: _selectedCategory,
                        date: _selectedDate != null
                            ? DateFormat('yyyy-MM-dd').format(_selectedDate!)
                            : '',
                        location: _selectedLocation,
                      ),
                      onTap: (id, type) =>
                          context.push('${AppRoutes.itemDetail}/$type/$id'),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Future<String?> _showLocationDialog() {
    final ctrl = TextEditingController(text: _selectedLocation);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Location'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'Enter campus area…',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }
}

class _FilterIconButton extends StatelessWidget {
  const _FilterIconButton({
    required this.icon,
    required this.isActive,
    required this.onTap,
    required this.onClear,
  });

  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.accent.withValues(alpha: 0.15)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? AppColors.accent : AppColors.lightBorder,
        ),
      ),
      child: IconButton(
        icon: Icon(icon,
            size: 20, color: isActive ? AppColors.accent : null),
        onPressed: isActive ? onClear : onTap,
        tooltip: isActive ? 'Clear filter' : 'Apply filter',
      ),
    );
  }
}

// ─── Category Filter Chips ─────────────────────────────────────────────────────

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.selected,
    required this.onChanged,
  });

  final String selected;
  final void Function(String) onChanged;

  static const _categories = ['', ...AppConstants.itemCategories];
  static const _labels = [
    'All',
    'Electronics',
    'Personal',
    'Documents',
    'Clothing',
    'Accessories',
    'Books',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (_, i) {
          final isSelected = selected == _categories[i];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              label: Text(_labels[i]),
              onSelected: (_) => onChanged(_categories[i]),
              selectedColor: AppColors.accent.withValues(alpha: 0.2),
              checkmarkColor: AppColors.accent,
              labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isSelected
                        ? AppColors.accent
                        : null,
                  ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Single Tab View ───────────────────────────────────────────────────────────

class _ItemsTabView extends ConsumerWidget {
  const _ItemsTabView({super.key, required this.filter, required this.onTap});

  final ItemsFilter filter;
  final void Function(String id, String type) onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(itemsProvider(filter));

    if (state.isLoading) {
      return const _GridShimmer();
    }

    if (state.error != null && state.items.isEmpty) {
      return _ErrorState(
        message: state.error!,
        onRetry: () =>
            ref.read(itemsProvider(filter).notifier).refresh(),
      );
    }

    if (state.items.isEmpty) {
      return _EmptyState(type: filter.type);
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(itemsProvider(filter).notifier).refresh(),
      color: AppColors.primary,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemCount: state.items.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, i) {
          // Load more trigger
          if (i == state.items.length) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(itemsProvider(filter).notifier).loadMore();
            });
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            );
          }

          final item = state.items[i];
          return _GridItemCard(
            item: item,
            onTap: () => onTap(item.id, item.type),
          );
        },
      ),
    );
  }
}

// ─── Grid Item Card ────────────────────────────────────────────────────────────

class _GridItemCard extends StatelessWidget {
  const _GridItemCard({required this.item, required this.onTap});

  final ItemEntity item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ItemCard(
      item: item,
      onTap: onTap,
      width: double.infinity,
      heroTagPrefix: 'list_',
    );
  }
}

// ─── State widgets ─────────────────────────────────────────────────────────────

class _GridShimmer extends StatelessWidget {
  const _GridShimmer();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(
              width: double.infinity,
              height: 130,
              borderRadius: AppTheme.radiusLg),
          const SizedBox(height: 8),
          const ShimmerBox(width: 120, height: 14),
          const SizedBox(height: 6),
          const ShimmerBox(width: 80, height: 12),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded,
                size: 56, color: AppColors.danger),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (type) {
      'lost' => (Icons.search_off_rounded, 'No lost items found.'),
      'found' => (Icons.check_circle_outline_rounded, 'No found items yet.'),
      _ => (Icons.volunteer_activism_rounded, 'Nothing shared yet.'),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.lightTextHint),
            const SizedBox(height: 16),
            Text(label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.lightTextHint,
                    )),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}
