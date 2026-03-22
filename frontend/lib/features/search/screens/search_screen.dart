import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../../../core/providers/search_provider.dart';
import '../widgets/search_result_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      ref.read(searchQueryProvider.notifier).state = value.trim();
    });
  }

  void _showYearPicker() {
    final currentYear = DateTime.now().year;
    final years = List.generate(currentYear - 2012, (i) => 2013 + i);
    final currentFilter = ref.read(searchFiltersProvider).graduationYear;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Год выпуска',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: NisColors.textPrimary,
                ),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: years.length,
                itemBuilder: (context, index) {
                  final year = years[index];
                  final isSelected = year == currentFilter;
                  return ListTile(
                    title: Text(
                      '$year',
                      style: TextStyle(
                        color: isSelected
                            ? NisColors.primary
                            : NisColors.textPrimary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check, color: NisColors.primary)
                        : null,
                    onTap: () {
                      ref.read(searchFiltersProvider.notifier).state = ref
                          .read(searchFiltersProvider)
                          .copyWith(graduationYear: year);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTextFilterSheet(String title, String currentValue,
      void Function(String) onApply) {
    final controller = TextEditingController(text: currentValue);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: NisColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: title,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.check, color: NisColors.primary),
                  onPressed: () {
                    onApply(controller.text.trim());
                    Navigator.pop(context);
                  },
                ),
              ),
              onSubmitted: (value) {
                onApply(value.trim());
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _removeFilter(String key) {
    final filters = ref.read(searchFiltersProvider);
    switch (key) {
      case 'year':
        ref.read(searchFiltersProvider.notifier).state =
            filters.copyWith(clearGraduationYear: true);
        break;
      case 'city':
        ref.read(searchFiltersProvider.notifier).state =
            filters.copyWith(clearCity: true);
        break;
      case 'country':
        ref.read(searchFiltersProvider.notifier).state =
            filters.copyWith(clearCountry: true);
        break;
      case 'university':
        ref.read(searchFiltersProvider.notifier).state =
            filters.copyWith(clearUniversity: true);
        break;
      case 'company':
        ref.read(searchFiltersProvider.notifier).state =
            filters.copyWith(clearCompany: true);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(searchFiltersProvider);
    final searchResults = ref.watch(searchResultsProvider);
    final query = ref.watch(searchQueryProvider);
    final hasInput = query.isNotEmpty || filters.hasAny;

    return Scaffold(
      backgroundColor: NisColors.surface,
      appBar: AppBar(title: const Text('Поиск')),
      body: Column(
        children: [
          // Search bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: NisColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: const InputDecoration(
                  hintText: 'Поиск выпускников...',
                  prefixIcon:
                      Icon(Icons.search, color: NisColors.textSecondary),
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),

          // Filter chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildFilterChip(
                    label: filters.graduationYear != null
                        ? '${filters.graduationYear}'
                        : 'Год выпуска',
                    isActive: filters.graduationYear != null,
                    onTap: _showYearPicker,
                    onDelete: filters.graduationYear != null
                        ? () => _removeFilter('year')
                        : null,
                  ),
                  const SizedBox(width: 8),
                  _buildTextFilterChip(
                    label: 'Город',
                    value: filters.currentCity,
                    filterKey: 'city',
                    onApply: (v) => ref
                        .read(searchFiltersProvider.notifier)
                        .state = filters.copyWith(currentCity: v),
                  ),
                  const SizedBox(width: 8),
                  _buildTextFilterChip(
                    label: 'Страна',
                    value: filters.currentCountry,
                    filterKey: 'country',
                    onApply: (v) => ref
                        .read(searchFiltersProvider.notifier)
                        .state = filters.copyWith(currentCountry: v),
                  ),
                  const SizedBox(width: 8),
                  _buildTextFilterChip(
                    label: 'Университет',
                    value: filters.university,
                    filterKey: 'university',
                    onApply: (v) => ref
                        .read(searchFiltersProvider.notifier)
                        .state = filters.copyWith(university: v),
                  ),
                  const SizedBox(width: 8),
                  _buildTextFilterChip(
                    label: 'Компания',
                    value: filters.company,
                    filterKey: 'company',
                    onApply: (v) => ref
                        .read(searchFiltersProvider.notifier)
                        .state = filters.copyWith(company: v),
                  ),
                ],
              ),
            ),
          ),

          // Results
          Expanded(
            child: !hasInput
                ? _buildEmptyState()
                : searchResults.when(
                    loading: () => const Center(
                      child:
                          CircularProgressIndicator(color: NisColors.primary),
                    ),
                    error: (error, _) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline,
                                size: 48, color: NisColors.error),
                            const SizedBox(height: 12),
                            Text(
                              'Ошибка загрузки',
                              style: TextStyle(
                                fontSize: 16,
                                color: NisColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    data: (users) {
                      if (users.isEmpty) {
                        return _buildNoResults();
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 100),
                        itemCount: users.length,
                        itemBuilder: (context, index) =>
                            SearchResultCard(user: users[index]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    VoidCallback? onDelete,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Chip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isActive ? Colors.white : NisColors.textPrimary,
          ),
        ),
        backgroundColor: isActive ? NisColors.primary : Colors.white,
        side: BorderSide(
          color: isActive ? NisColors.primary : NisColors.textSecondary.withValues(alpha: 0.3),
        ),
        deleteIcon: onDelete != null
            ? Icon(Icons.close,
                size: 16, color: isActive ? Colors.white : NisColors.textSecondary)
            : null,
        onDeleted: onDelete,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  Widget _buildTextFilterChip({
    required String label,
    required String? value,
    required String filterKey,
    required void Function(String) onApply,
  }) {
    final isActive = value != null && value.isNotEmpty;
    return _buildFilterChip(
      label: isActive ? value : label,
      isActive: isActive,
      onTap: () => _showTextFilterSheet(label, value ?? '', onApply),
      onDelete: isActive ? () => _removeFilter(filterKey) : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_outline,
                size: 64, color: NisColors.textSecondary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            const Text(
              'Введите запрос для поиска выпускников',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: NisColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off,
                size: 64, color: NisColors.textSecondary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            const Text(
              'Ничего не найдено',
              style: TextStyle(
                fontSize: 16,
                color: NisColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
