import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:product_explorer/core/constants/app_colors.dart';

class FiltersWidget extends StatelessWidget {
  final TextEditingController searchController;
  final String? selectedCategory;
  final AsyncValue<List<String>> categoriesState;
  final VoidCallback onSearchChanged;
  final VoidCallback onSearchSubmitted;
  final VoidCallback onClearSearch;
  final ValueChanged<String?> onCategorySelected;

  const FiltersWidget({
    super.key,
    required this.searchController,
    required this.selectedCategory,
    required this.categoriesState,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.onClearSearch,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: searchController,
          textInputAction: TextInputAction.search,
          onChanged: (_) => onSearchChanged(),
          onSubmitted: (_) => onSearchSubmitted(),
          decoration: InputDecoration(
            hintText: 'Search products, brands, categories...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: onClearSearch,
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Text(
              'Browse categories',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.tune_rounded,
              size: 17,
              color: theme.colorScheme.primary,
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 42,
          child: categoriesState.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, stackTrace) => Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Categories are temporarily unavailable',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
            data: (categories) => ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _categoryChip('All products', null),
                ...categories.map(
                  (category) =>
                      _categoryChip(_formatCategory(category), category),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _categoryChip(String label, String? category) {
    final selected = selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        labelStyle: TextStyle(
          color: selected ? AppColors.surface : AppColors.categoryLabel,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) => onCategorySelected(category),
      ),
    );
  }

  String _formatCategory(String category) {
    return category
        .split(RegExp(r'[-_]'))
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}
