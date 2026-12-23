import 'package:product_explorer/features/products/data/datasources/product_remote_datasource.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response_model.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  ProductRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ProductResponseModel> getProducts({int limit = 20, int skip = 0}) {
    return remoteDataSource.getProducts(limit: limit, skip: skip);
  }

  @override
  Future<ProductModel> getProductById(int id) {
    return remoteDataSource.getProductById(id);
  }
}
