import 'package:injectable/injectable.dart';

import '../entities/product.dart';
import '../repositories/catalog_repository.dart';

@injectable
class UpdateStockUseCase {
  const UpdateStockUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Product> call({
    required String productId,
    required int stockQuantity,
  }) => _repository.updateStock(
    productId: productId,
    stockQuantity: stockQuantity,
  );
}
