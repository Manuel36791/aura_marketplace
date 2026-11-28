import 'package:injectable/injectable.dart';

import '../entities/product.dart';
import '../repositories/catalog_repository.dart';

@injectable
class CreateProductUseCase {
  const CreateProductUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Product> call({
    required String name,
    required String sku,
    required String category,
    required double price,
    required int stockQuantity,
    String? description,
  }) => _repository.createProduct(
    name: name,
    sku: sku,
    category: category,
    price: price,
    stockQuantity: stockQuantity,
    description: description,
  );
}
