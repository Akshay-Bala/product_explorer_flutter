// Dio Provider
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:product_explorer/core/network/dio_client.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_datasource.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response_model.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository_impl.dart';

final dioProvider = Provider<Dio>((ref) {
  return DioClient.create();
});

// Remote Data Source Provider
final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>((
  ref,
) {
  final dio = ref.watch(dioProvider);

  return ProductRemoteDataSource(dio);
});

// Repository Provider
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final remoteDataSource = ref.watch(productRemoteDataSourceProvider);

  return ProductRepositoryImpl(remoteDataSource: remoteDataSource);
});

// Product Listing Provider
final productListProvider = FutureProvider<ProductResponseModel>((ref) async {
  final repository = ref.watch(productRepositoryProvider);

  return repository.getProducts();
});

// Product Details Provider
final productDetailsProvider = FutureProvider.family<ProductModel, int>((
  ref,
  productId,
) async {
  final repository = ref.watch(productRepositoryProvider);

  return repository.getProductById(productId);
});
