import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:product_explorer/features/products/data/datasources/product_local_datasource.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_datasource.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository_impl.dart';

ProductModel _product({
  int id = 12,
  String title = 'Desk lamp',
  String category = 'home-decoration',
}) {
  return ProductModel(
    id: id,
    title: title,
    description: 'A compact reading lamp.',
    category: category,
    price: 80,
    discountPercentage: 25,
    rating: 4.5,
    stock: 12,
    brand: 'Lumina',
    thumbnail: 'https://example.test/lamp.png',
    images: const ['https://example.test/lamp.png'],
    sku: 'LAMP-$id',
  );
}

void main() {
  late Directory cacheDirectory;
  late File cacheFile;

  setUp(() async {
    cacheDirectory = await Directory.systemTemp.createTemp('product-cache-');
    cacheFile = File(
      '${cacheDirectory.path}${Platform.pathSeparator}cache.json',
    );
  });

  tearDown(() async {
    await cacheDirectory.delete(recursive: true);
  });

  test(
    'persists products and categories across data source instances',
    () async {
      final firstCache = ProductLocalDataSource(cacheFile: cacheFile);
      await firstCache.saveProducts([_product()]);
      await firstCache.saveCategories(['home-decoration']);

      final reopenedCache = ProductLocalDataSource(cacheFile: cacheFile);

      expect((await reopenedCache.getProducts()).single.title, 'Desk lamp');
      expect(await reopenedCache.getCategories(), ['home-decoration']);
    },
  );

  test(
    'makes data fetched online available to a later offline session',
    () async {
      final onlineClient = MockClient((request) async {
        if (request.url.path == '/products') {
          return http.Response(
            jsonEncode({
              'products': [_product().toJson()],
              'total': 1,
              'skip': 0,
              'limit': 20,
            }),
            200,
          );
        }
        if (request.url.path == '/products/12') {
          return http.Response(jsonEncode(_product().toJson()), 200);
        }
        if (request.url.path == '/products/category-list') {
          return http.Response(jsonEncode(['home-decoration']), 200);
        }
        fail('Unexpected request: ${request.url}');
      });
      addTearDown(onlineClient.close);
      final onlineRepository = ProductRepositoryImpl(
        remoteDataSource: ProductRemoteDataSource(onlineClient),
        localDataSource: ProductLocalDataSource(cacheFile: cacheFile),
      );

      await onlineRepository.getProducts();
      await onlineRepository.getProductById(12);
      await onlineRepository.getCategories();

      final offlineClient = MockClient((_) async {
        throw http.ClientException('No internet connection');
      });
      addTearDown(offlineClient.close);
      final offlineRepository = ProductRepositoryImpl(
        remoteDataSource: ProductRemoteDataSource(offlineClient),
        localDataSource: ProductLocalDataSource(cacheFile: cacheFile),
      );

      expect(
        (await offlineRepository.getProducts()).products.single.title,
        'Desk lamp',
      );
      expect((await offlineRepository.getProductById(12)).title, 'Desk lamp');
      expect(await offlineRepository.getCategories(), ['home-decoration']);
    },
  );

  test(
    'serves cached product data and detail when the network is unavailable',
    () async {
      final localDataSource = ProductLocalDataSource(cacheFile: cacheFile);
      await localDataSource.saveProducts([
        _product(),
        _product(id: 13, title: 'Garden chair', category: 'furniture'),
      ]);
      await localDataSource.saveCategories(['home-decoration', 'furniture']);

      final offlineClient = MockClient((_) async {
        throw http.ClientException('No internet connection');
      });
      addTearDown(offlineClient.close);
      final repository = ProductRepositoryImpl(
        remoteDataSource: ProductRemoteDataSource(offlineClient),
        localDataSource: localDataSource,
      );

      final page = await repository.getProducts(
        search: 'lamp',
        category: 'home-decoration',
      );
      final detail = await repository.getProductById(13);

      expect(page.products.map((product) => product.id), [12]);
      expect(page.total, 1);
      expect(detail.title, 'Garden chair');
      expect(await repository.getCategories(), [
        'home-decoration',
        'furniture',
      ]);
    },
  );
}
