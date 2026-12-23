import 'package:product_explorer/features/products/data/datasources/product_remote_datasource.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response_model.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  ProductRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ProductResponseModel> getProducts({
    int limit = 20,
    int skip = 0,
    String search = '',
    String? category,
  }) {
    return remoteDataSource.getProducts(
      limit: limit,
      skip: skip,
      search: search,
      category: category,
    );
  }

  @override
  Future<ProductModel> getProductById(int id) {
    return remoteDataSource.getProductById(id);
  }

  @override
  Future<List<String>> getCategories() {
    return remoteDataSource.getCategories();
  }
}
