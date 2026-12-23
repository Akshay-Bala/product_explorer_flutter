import '../../data/models/product_model.dart';
import '../../data/models/product_response_model.dart';

abstract class ProductRepository {
  Future<ProductResponseModel> getProducts({int limit = 20, int skip = 0});

  Future<ProductModel> getProductById(int id);
}
