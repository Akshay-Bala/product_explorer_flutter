import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:product_explorer/core/network/http_client.dart';
import 'package:product_explorer/features/products/data/datasources/product_local_datasource.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_datasource.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response_model.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository_impl.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  final client = HttpClient.create();
  ref.onDispose(client.close);
  return client;
});

final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>((
  ref,
) {
  return ProductRemoteDataSource(ref.watch(httpClientProvider));
});

final productLocalDataSourceProvider = Provider<ProductLocalDataSource>((ref) {
  return ProductLocalDataSource();
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(
    remoteDataSource: ref.watch(productRemoteDataSourceProvider),
    localDataSource: ref.watch(productLocalDataSourceProvider),
  );
});

final productDetailsProvider = FutureProvider.family<ProductModel, int>((
  ref,
  id,
) {
  return ref.watch(productRepositoryProvider).getProductById(id);
});

final categoriesProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(productRepositoryProvider).getCategories();
});

final productListProvider =
    AsyncNotifierProvider<ProductListController, ProductResponseModel>(
      ProductListController.new,
    );

class ProductListController extends AsyncNotifier<ProductResponseModel> {
  static const int pageSize = 20;

  String _search = '';
  String? _category;
  bool _isLoadingMore = false;

  @override
  Future<ProductResponseModel> build() async {
    return _fetchProducts(skip: 0);
  }

  Future<ProductResponseModel> _fetchProducts({required int skip}) {
    return ref
        .read(productRepositoryProvider)
        .getProducts(
          limit: pageSize,
          skip: skip,
          search: _search,
          category: _category,
        );
  }

  Future<void> applyFilters({String search = '', String? category}) async {
    _search = search;
    _category = category;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _fetchProducts(skip: 0));
  }

  Future<void> refreshProducts() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _fetchProducts(skip: 0));
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !state.hasValue) return;

    final currentData = state.value!;

    if (currentData.products.length >= currentData.total) {
      return;
    }

    _isLoadingMore = true;

    try {
      final nextPage = await _fetchProducts(skip: currentData.products.length);

      state = AsyncData(
        ProductResponseModel(
          products: [...currentData.products, ...nextPage.products],
          total: nextPage.total,
          skip: nextPage.skip,
          limit: nextPage.limit,
        ),
      );
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    } finally {
      _isLoadingMore = false;
    }
  }
}
