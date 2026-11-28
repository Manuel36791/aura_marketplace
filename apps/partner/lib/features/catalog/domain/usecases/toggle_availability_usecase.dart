import 'package:injectable/injectable.dart';

import '../entities/product.dart';
import '../repositories/catalog_repository.dart';

@injectable
class ToggleAvailabilityUseCase {
  const ToggleAvailabilityUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Product> call({required String productId, required bool isActive}) =>
      _repository.toggleAvailability(productId: productId, isActive: isActive);
}
