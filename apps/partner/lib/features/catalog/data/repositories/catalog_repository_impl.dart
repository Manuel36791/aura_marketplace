import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/product.dart';
import '../../domain/failures/catalog_failure.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_remote_data_source.dart';
import '../mappers/product_mapper.dart';

@LazySingleton(as: CatalogRepository)
class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._remote);
  final CatalogRemoteDataSource _remote;

  @override
  Future<List<Product>> getProducts() async {
    try {
      final models = await _remote.getProducts();
      return models.map((m) => m.toEntity()).toList();
    } on DioException catch (e) {
      throw _mapError(e);
    } catch (_) {
      throw const UnknownCatalogFailure('An unexpected catalog error occurred');
    }
  }

  @override
  Future<Product> createProduct({
    required String name,
    required String sku,
    required String category,
    required double price,
    required int stockQuantity,
    String? description,
  }) async {
    try {
      final model = await _remote.createProduct(
        name: name,
        sku: sku,
        category: category,
        price: price,
        stockQuantity: stockQuantity,
        description: description,
      );
      return model.toEntity();
    } on DioException catch (e) {
      throw _mapError(e);
    } catch (_) {
      throw const UnknownCatalogFailure('An unexpected catalog error occurred');
    }
  }

  @override
  Future<Product> updateStock({
    required String productId,
    required int stockQuantity,
  }) async {
    try {
      final model = await _remote.updateStock(
        productId: productId,
        stockQuantity: stockQuantity,
      );
      return model.toEntity();
    } on DioException catch (e) {
      throw _mapError(e);
    } catch (_) {
      throw const UnknownCatalogFailure('An unexpected catalog error occurred');
    }
  }

  @override
  Future<Product> toggleAvailability({
    required String productId,
    required bool isActive,
  }) async {
    try {
      final model = await _remote.toggleAvailability(
        productId: productId,
        isActive: isActive,
      );
      return model.toEntity();
    } on DioException catch (e) {
      throw _mapError(e);
    } catch (_) {
      throw const UnknownCatalogFailure('An unexpected catalog error occurred');
    }
  }

  CatalogFailure _mapError(DioException e) {
    final code = e.response?.statusCode;
    if (code == 404) return const ProductNotFoundFailure('Product not found');
    if (code == 409) return const DuplicateSkuFailure('Duplicate SKU');
    if (code == 400) return const InvalidProductFailure('Invalid product');
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const CatalogNetworkFailure('Network error');
    }
    return UnknownCatalogFailure(e.message ?? 'Unknown error');
  }
}
