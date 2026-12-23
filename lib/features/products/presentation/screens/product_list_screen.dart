import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:product_explorer/core/widgets/app_loader.dart';
import 'package:product_explorer/core/widgets/empty_view.dart';
import 'package:product_explorer/core/widgets/error_view.dart';
import 'package:product_explorer/features/products/presentation/providers/product_provider.dart';
import 'package:product_explorer/features/products/presentation/widgets/filter_widgets.dart';
import 'package:product_explorer/features/products/presentation/widgets/product_card.dart';

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      ref.read(productListProvider.notifier).loadMore();
    }
  }

  void _applyFilters() {
    ref
        .read(productListProvider.notifier)
        .applyFilters(
          search: _searchController.text.trim(),
          category: _selectedCategory,
        );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productListProvider);
    final categoriesState = ref.watch(categoriesProvider);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 600 ? 18.0 : 32.0;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(productListProvider.notifier).refreshProducts(),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: const SizedBox(height: 30)),
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: FiltersWidget(
                        searchController: _searchController,
                        selectedCategory: _selectedCategory,
                        categoriesState: categoriesState,
                        onSearchChanged: () => setState(() {}),
                        onSearchSubmitted: () {
                          setState(() => _selectedCategory = null);
                          _applyFilters();
                        },
                        onClearSearch: () {
                          _searchController.clear();
                          setState(() {});
                          _applyFilters();
                        },
                        onCategorySelected: (category) {
                          _searchController.clear();
                          setState(() => _selectedCategory = category);
                          _applyFilters();
                        },
                      ),
                    ),
                  ),
                ),
              ),
              productsState.when(
                loading: () => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppLoader(),
                ),
                error: (error, stackTrace) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorView(
                    message: 'Unable to load products. Please try again.',
                    onRetry: () {
                      ref.read(productListProvider.notifier).refreshProducts();
                    },
                  ),
                ),
                data: (response) {
                  if (response.products.isEmpty) {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyView(),
                    );
                  }

                  return SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final viewportWidth = constraints.crossAxisExtent;
                      final contentWidth = math.min(viewportWidth, 1320.0);
                      final columns = contentWidth < 520
                          ? 2
                          : contentWidth < 760
                          ? 3
                          : contentWidth < 1020
                          ? 4
                          : 5;
                      final tileWidth =
                          (contentWidth - 36 - (columns - 1) * 18) / columns;
                      final ratio = tileWidth < 180
                          ? 0.58
                          : tileWidth < 235
                          ? 0.68
                          : 0.78;
                      final sidePadding =
                          (viewportWidth - contentWidth) / 2 + 18;
                      final hasMore = response.products.length < response.total;

                      return SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          sidePadding,
                          22,
                          sidePadding,
                          36,
                        ),
                        sliver: SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: 18,
                                mainAxisSpacing: 18,
                                childAspectRatio: ratio,
                              ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index >= response.products.length) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }

                              final product = response.products[index];
                              return ProductCard(
                                product: product,
                                onTap: () {
                                  context.push('/product/${product.id}');
                                },
                              );
                            },
                            childCount:
                                response.products.length + (hasMore ? 1 : 0),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
