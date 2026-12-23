import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:product_explorer/core/widgets/app_loader.dart';
import 'package:product_explorer/core/widgets/error_view.dart';
import 'package:product_explorer/features/products/presentation/providers/product_provider.dart';
import 'package:product_explorer/features/products/presentation/widgets/gallery_widget.dart';
import 'package:product_explorer/features/products/presentation/widgets/product_information.dart';

class ProductDetailsScreen extends ConsumerWidget {
  final int productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productState = ref.watch(productDetailsProvider(productId));

    return Scaffold(
      appBar: AppBar(title: const Text('Product details')),
      body: productState.when(
        loading: () => const AppLoader(),
        error: (error, stackTrace) => ErrorView(
          message: 'Unable to load product details.',
          onRetry: () => ref.invalidate(productDetailsProvider(productId)),
        ),
        data: (product) {
          final images = product.images.isNotEmpty
              ? product.images
              : [product.thumbnail];

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;
              final horizontalPadding = constraints.maxWidth < 600
                  ? 18.0
                  : 32.0;
              final galleryHeight = constraints.maxWidth < 600 ? 330.0 : 460.0;
              final details = ProductInformation(product: product);
              final gallery = GalleryWidget(
                images: images,
                height: galleryHeight,
              );

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1280),
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 11, child: gallery),
                              const SizedBox(width: 48),
                              Expanded(flex: 10, child: details),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              gallery,
                              const SizedBox(height: 32),
                              details,
                            ],
                          ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
