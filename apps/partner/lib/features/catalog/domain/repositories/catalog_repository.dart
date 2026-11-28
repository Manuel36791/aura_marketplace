import '../entities/product.dart';

abstract class CatalogRepository {
  Future<List<Product>> getProducts();
  Future<Product> createProduct({
    required String name,
    required String sku,
    required String category,
    required double price,
    required int stockQuantity,
    String? description,
  });
  Future<Product> updateStock({
    required String productId,
    required int stockQuantity,
  });
  Future<Product> toggleAvailability({
    required String productId,
    required bool isActive,
  });
}
