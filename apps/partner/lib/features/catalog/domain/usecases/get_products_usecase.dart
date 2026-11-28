import 'package:injectable/injectable.dart';

import '../entities/product.dart';
import '../repositories/catalog_repository.dart';

@injectable
class GetProductsUseCase {
  const GetProductsUseCase(this._repository);
  final CatalogRepository _repository;

  Future<List<Product>> call() => _repository.getProducts();
}
