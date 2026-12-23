import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response_model.dart';

abstract class ProductRepository {
  Future<ProductResponseModel> getProducts({
    int limit = 20,
    int skip = 0,
    String search = '',
    String? category,
  });

  Future<ProductModel> getProductById(int id);

  Future<List<String>> getCategories();
}
