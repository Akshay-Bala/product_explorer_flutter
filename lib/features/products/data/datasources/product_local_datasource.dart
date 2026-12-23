import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response_model.dart';

class ProductLocalDataSource {
  ProductLocalDataSource({File? cacheFile}) : _providedCacheFile = cacheFile;

  final File? _providedCacheFile;
  Future<void> _writeTail = Future<void>.value();

  Future<File> get _cacheFile async {
    if (_providedCacheFile case final file?) return file;

    final directory = await getApplicationSupportDirectory();
    return File(
      '${directory.path}${Platform.pathSeparator}products_cache.json',
    );
  }

  Future<Map<String, dynamic>> _readCache() async {
    final file = await _cacheFile;
    if (!await file.exists()) {
      return {'products': <dynamic>[], 'categories': []};
    }

    return Map<String, dynamic>.from(
      jsonDecode(await file.readAsString()) as Map,
    );
  }

  Future<void> _updateCache(void Function(Map<String, dynamic> cache) update) {
    final result = Completer<void>();
    _writeTail = _writeTail.then((_) async {
      try {
        final cache = await _readCache();
        update(cache);
        final file = await _cacheFile;
        await file.parent.create(recursive: true);
        await file.writeAsString(jsonEncode(cache));
        result.complete();
      } catch (error, stackTrace) {
        result.completeError(error, stackTrace);
      }
    });
    return result.future;
  }

  Future<List<ProductModel>> getProducts() async {
    final cache = await _readCache();
    return (cache['products'] as List<dynamic>? ?? [])
        .map(
          (product) =>
              ProductModel.fromJson(Map<String, dynamic>.from(product as Map)),
        )
        .toList();
  }

  Future<bool> hasProducts() async => (await getProducts()).isNotEmpty;

  Future<ProductResponseModel> getProductPage({
    required int limit,
    required int skip,
    required String search,
    required String? category,
  }) async {
    final normalizedSearch = search.trim().toLowerCase();
    final matches = (await getProducts()).where((product) {
      final matchesCategory =
          category == null || category.isEmpty || product.category == category;
      final matchesSearch =
          normalizedSearch.isEmpty ||
          product.title.toLowerCase().contains(normalizedSearch) ||
          product.description.toLowerCase().contains(normalizedSearch);
      return matchesCategory && matchesSearch;
    }).toList();
    final start = skip.clamp(0, matches.length).toInt();
    final end = (start + limit).clamp(start, matches.length).toInt();

    return ProductResponseModel(
      products: matches.sublist(start, end),
      total: matches.length,
      skip: start,
      limit: limit,
    );
  }

  Future<void> saveProducts(Iterable<ProductModel> products) {
    return _updateCache((cache) {
      final savedProducts = {
        for (final product in (cache['products'] as List<dynamic>? ?? []))
          (product as Map)['id'] as int: Map<String, dynamic>.from(product),
      };
      for (final product in products) {
        savedProducts[product.id] = product.toJson();
      }
      cache['products'] = savedProducts.values.toList();
    });
  }

  Future<ProductModel?> getProductById(int id) async {
    for (final product in await getProducts()) {
      if (product.id == id) return product;
    }
    return null;
  }

  Future<void> saveCategories(List<String> categories) {
    return _updateCache((cache) {
      cache['categories'] = categories;
    });
  }

  Future<List<String>> getCategories() async {
    final cache = await _readCache();
    final categories = List<String>.from(
      cache['categories'] as List<dynamic>? ?? [],
    );
    if (categories.isNotEmpty) return categories;

    return (await getProducts())
        .map((product) => product.category)
        .toSet()
        .toList()
      ..sort();
  }
}
