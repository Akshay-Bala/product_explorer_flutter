import 'package:dio/dio.dart';
import 'package:product_explorer/core/constants/api_constants.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response_model.dart';

class ProductRemoteDataSource {
  final Dio _dio;

  ProductRemoteDataSource(this._dio);

  Future<ProductResponseModel> getProducts({
    int limit = ApiConstants.defaultLimit,
    int skip = 0,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.products,
        queryParameters: {
          'limit': limit,
          'skip': skip,
        },
      );

      return ProductResponseModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to parse product response: $e');
    }
  }

  Future<ProductModel> getProductById(int id) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.products}/$id',
      );

      return ProductModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to parse product details: $e');
    }
  }
}