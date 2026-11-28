import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../models/product_model.dart';

abstract class CatalogRemoteDataSource {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> createProduct({
    required String name,
    required String sku,
    required String category,
    required double price,
    required int stockQuantity,
    String? description,
  });
  Future<ProductModel> updateStock({
    required String productId,
    required int stockQuantity,
  });
  Future<ProductModel> toggleAvailability({
    required String productId,
    required bool isActive,
  });
}

@LazySingleton(as: CatalogRemoteDataSource)
class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  const CatalogRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<List<ProductModel>> getProducts() async {
    final response = await _dio.get<List<dynamic>>('/partner/products');
    return response.data!
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ProductModel> createProduct({
    required String name,
    required String sku,
    required String category,
    required double price,
    required int stockQuantity,
    String? description,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/partner/products',
      data: {
        'name': name,
        'sku': sku,
        'category': category,
        'price': price,
        'stockQuantity': stockQuantity,
        'description': description,
      },
    );
    return ProductModel.fromJson(response.data!);
  }

  @override
  Future<ProductModel> updateStock({
    required String productId,
    required int stockQuantity,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/partner/products/$productId/stock',
      data: {'stockQuantity': stockQuantity},
    );
    return ProductModel.fromJson(response.data!);
  }

  @override
  Future<ProductModel> toggleAvailability({
    required String productId,
    required bool isActive,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/partner/products/$productId/status',
      data: {'isActive': isActive},
    );
    return ProductModel.fromJson(response.data!);
  }
}
