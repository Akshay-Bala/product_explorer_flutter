import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/product_provider.dart';
import '../widgets/product_grid.dart';

import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';

class ProductListScreen extends ConsumerWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsState = ref.watch(productListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Product Explorer',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: productsState.when(
        loading: () => const AppLoader(),

        error: (error, stackTrace) => ErrorView(
          message: 'Unable to load products. Please try again.',
          onRetry: () {
            ref.invalidate(productListProvider);
          },
        ),

        data: (response) {
          if (response.products.isEmpty) {
            return const EmptyView();
          }

          return RefreshIndicator(
            onRefresh: () async {
              // ignore: unused_result
              await ref.refresh(productListProvider.future);
            },
            child: ProductGrid(
              products: response.products,
              onProductTap: (product) {
                context.push('/product/${product.id}');
              },
            ),
          );
        },
      ),
    );
  }
}
