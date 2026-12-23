import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_datasource.dart';

Map<String, dynamic> _productJson() => {
  'id': 12,
  'title': 'Desk lamp',
  'description': 'A compact reading lamp.',
  'category': 'home-decoration',
  'price': 80,
  'discountPercentage': 25,
  'rating': 4.5,
  'stock': 12,
  'brand': 'Lumina',
  'thumbnail': 'https://example.test/lamp.png',
  'images': ['https://example.test/lamp.png'],
};

void main() {
  group('ProductRemoteDataSource', () {
    test('requests products with pagination and parses the response', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/products');
        expect(request.url.queryParameters, {'limit': '8', 'skip': '16'});

        return http.Response(
          jsonEncode({
            'products': [_productJson()],
            'total': 24,
            'skip': 16,
            'limit': 8,
          }),
          200,
        );
      });
      addTearDown(client.close);

      final result = await ProductRemoteDataSource(
        client,
      ).getProducts(limit: 8, skip: 16);

      expect(result.products.single.title, 'Desk lamp');
      expect(result.total, 24);
      expect(result.skip, 16);
    });

    test('uses the search endpoint and encodes the search query', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/products/search');
        expect(request.url.queryParameters, {
          'limit': '20',
          'skip': '0',
          'q': 'desk lamp',
        });

        return http.Response(
          jsonEncode({
            'products': [_productJson()],
            'total': 1,
            'skip': 0,
            'limit': 20,
          }),
          200,
        );
      });
      addTearDown(client.close);

      final result = await ProductRemoteDataSource(
        client,
      ).getProducts(search: '  desk lamp  ');

      expect(result.products.single.id, 12);
    });

    test('uses the category endpoint when filtering by category', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/products/category/home-decoration');
        expect(request.url.queryParameters, {'limit': '20', 'skip': '0'});

        return http.Response(
          jsonEncode({
            'products': [_productJson()],
            'total': 1,
            'skip': 0,
            'limit': 20,
          }),
          200,
        );
      });
      addTearDown(client.close);

      final result = await ProductRemoteDataSource(
        client,
      ).getProducts(category: 'home-decoration');

      expect(result.products.single.category, 'home-decoration');
    });

    test(
      'loads product details and categories through the injected client',
      () async {
        final client = MockClient((request) async {
          if (request.url.path == '/products/12') {
            return http.Response(jsonEncode(_productJson()), 200);
          }
          if (request.url.path == '/products/category-list') {
            return http.Response(
              jsonEncode(['beauty', 'home-decoration']),
              200,
            );
          }
          fail('Unexpected request: ${request.url}');
        });
        addTearDown(client.close);
        final dataSource = ProductRemoteDataSource(client);

        final product = await dataSource.getProductById(12);
        final categories = await dataSource.getCategories();

        expect(product.title, 'Desk lamp');
        expect(categories, ['beauty', 'home-decoration']);
      },
    );

    test('surfaces non-success HTTP responses as client exceptions', () async {
      final client = MockClient((_) async => http.Response('Not found', 404));
      addTearDown(client.close);

      await expectLater(
        ProductRemoteDataSource(client).getCategories(),
        throwsA(isA<http.ClientException>()),
      );
    });
  });
}
