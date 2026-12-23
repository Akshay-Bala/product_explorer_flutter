import 'package:product_explorer/features/products/data/datasources/product_local_datasource.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_datasource.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response_model.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<ProductResponseModel> getProducts({
    int limit = 20,
    int skip = 0,
    String search = '',
    String? category,
  }) async {
    try {
      final response = await remoteDataSource.getProducts(
        limit: limit,
        skip: skip,
        search: search,
        category: category,
      );
      await localDataSource.saveProducts(response.products);
      return response;
    } on ProductNetworkException {
      if (!await localDataSource.hasProducts()) rethrow;
      return localDataSource.getProductPage(
        limit: limit,
        skip: skip,
        search: search,
        category: category,
      );
    }
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    try {
      final product = await remoteDataSource.getProductById(id);
      await localDataSource.saveProducts([product]);
      return product;
    } on ProductNetworkException {
      final product = await localDataSource.getProductById(id);
      if (product == null) rethrow;
      return product;
    }
  }

  @override
  Future<List<String>> getCategories() async {
    try {
      final categories = await remoteDataSource.getCategories();
      await localDataSource.saveCategories(categories);
      return categories;
    } on ProductNetworkException {
      final categories = await localDataSource.getCategories();
      if (categories.isEmpty) rethrow;
      return categories;
    }
  }
}
