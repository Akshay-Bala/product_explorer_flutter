import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:product_explorer/core/constants/api_constants.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response_model.dart';

class ProductNetworkException implements Exception {
  const ProductNetworkException(this.cause);

  final Object cause;

  @override
  String toString() => 'Product network request failed: $cause';
}

class ProductRemoteDataSource {
  final http.Client _client;

  ProductRemoteDataSource(this._client);

  Future<http.Response> _get(
    String endpoint, {
    Map<String, String> queryParameters = const {},
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}$endpoint',
    ).replace(queryParameters: queryParameters);
    late final http.Response response;
    try {
      response = await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));
    } on http.ClientException catch (error) {
      throw ProductNetworkException(error);
    } on SocketException catch (error) {
      throw ProductNetworkException(error);
    } on TimeoutException catch (error) {
      throw ProductNetworkException(error);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'Request failed with status code ${response.statusCode}',
        uri,
      );
    }

    return response;
  }

  Future<ProductResponseModel> getProducts({
    int limit = ApiConstants.defaultLimit,
    int skip = 0,
    String search = '',
    String? category,
  }) async {
    try {
      String endpoint = ApiConstants.products;

      if (search.trim().isNotEmpty) {
        endpoint = ApiConstants.searchProducts;
      } else if (category != null && category.isNotEmpty) {
        endpoint = '${ApiConstants.products}/category/$category';
      }

      final response = await _get(
        endpoint,
        queryParameters: {
          'limit': '$limit',
          'skip': '$skip',
          if (search.trim().isNotEmpty) 'q': search.trim(),
        },
      );

      return ProductResponseModel.fromJson(
        Map<String, dynamic>.from(jsonDecode(response.body) as Map),
      );
    } on ProductNetworkException {
      rethrow;
    } on http.ClientException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  Future<ProductModel> getProductById(int id) async {
    try {
      final response = await _get('${ApiConstants.products}/$id');

      return ProductModel.fromJson(
        Map<String, dynamic>.from(jsonDecode(response.body) as Map),
      );
    } on ProductNetworkException {
      rethrow;
    } on http.ClientException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to load product details: $e');
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await _get(ApiConstants.categories);

      return List<String>.from(jsonDecode(response.body) as List);
    } on ProductNetworkException {
      rethrow;
    } on http.ClientException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }
}
