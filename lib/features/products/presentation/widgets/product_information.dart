import 'package:flutter/material.dart';
import 'package:product_explorer/core/constants/app_colors.dart';
import 'package:product_explorer/core/widgets/information_card.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';

class ProductInformation extends StatelessWidget {
  final ProductModel product;

  const ProductInformation({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stockColor = product.stock <= 0
        ? theme.colorScheme.error
        : product.stock <= 10
        ? AppColors.lowStock
        : AppColors.success;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            product.category.replaceAll('-', ' ').toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          product.title,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontSize: 34,
            height: 1.15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 18,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: AppColors.rating,
                  size: 21,
                ),
                const SizedBox(width: 5),
                Text(
                  product.rating.toStringAsFixed(1),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '  Customer rating',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 9, color: stockColor),
                const SizedBox(width: 7),
                Text(
                  product.stockStatus,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: stockColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '\$${product.discountedPrice.toStringAsFixed(2)}',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: AppColors.price,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (product.discountPercentage > 0) ...[
              Text(
                '\$${product.price.toStringAsFixed(2)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.outline,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.discountBackground,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  'SAVE ${product.discountPercentage.toStringAsFixed(0)}%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 24),
        Divider(color: theme.colorScheme.outlineVariant),
        const SizedBox(height: 20),
        Text(
          'About this product',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          product.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 28),
        InformationCard(
          title: 'Product information',
          rows: [
            ('Brand', product.brand ?? 'Not specified'),
            ('Category', product.category.replaceAll('-', ' ')),
            ('Stock', '${product.stock} units'),
            ('SKU', product.sku ?? 'Not available'),
            if (product.weight != null) ('Weight', '${product.weight}'),
            if (product.availabilityStatus != null)
              ('Availability', product.availabilityStatus!),
            if (product.dimensions != null)
              ...product.dimensions!.entries.map(
                (entry) => (entry.key, '${entry.value}'),
              ),
          ],
        ),
        const SizedBox(height: 14),
        InformationCard(
          title: 'Delivery & returns',
          rows: [
            ('Shipping', product.shippingInformation ?? 'Not available'),
            ('Warranty', product.warrantyInformation ?? 'Not available'),
            ('Returns', product.returnPolicy ?? 'Not available'),
          ],
        ),
      ],
    );
  }
}
