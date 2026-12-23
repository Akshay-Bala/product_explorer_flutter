import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/presentation/widgets/product_information.dart';

ProductModel _product({required int stock, double discountPercentage = 25}) {
  return ProductModel(
    id: 12,
    title: 'Desk lamp',
    description: 'A compact reading lamp.',
    category: 'home-decoration',
    price: 80,
    discountPercentage: discountPercentage,
    rating: 4.5,
    stock: stock,
    brand: 'Lumina',
    thumbnail: 'https://example.test/lamp.png',
    images: const [],
    sku: 'LAMP-12',
    shippingInformation: 'Ships in 2 days',
    warrantyInformation: '2-year warranty',
    returnPolicy: '30-day returns',
  );
}

void main() {
  testWidgets('shows product details and discounted pricing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProductInformation(product: _product(stock: 12)),
          ),
        ),
      ),
    );

    expect(find.text('Desk lamp'), findsOneWidget);
    expect(find.text('HOME DECORATION'), findsOneWidget);
    expect(find.text('SAVE 25%'), findsOneWidget);
    expect(find.text('\$60.00'), findsOneWidget);
    expect(find.text('In Stock'), findsOneWidget);
    expect(find.text('Product information'), findsOneWidget);
    expect(find.text('Delivery & returns'), findsOneWidget);
  });

  testWidgets('shows low stock and omits the discount when none applies', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProductInformation(
              product: _product(stock: 4, discountPercentage: 0),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Low Stock'), findsOneWidget);
    expect(find.text('SAVE 0%'), findsNothing);
    expect(find.text('\$80.00'), findsOneWidget);
  });
}
