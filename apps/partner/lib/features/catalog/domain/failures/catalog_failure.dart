import 'package:equatable/equatable.dart';

sealed class CatalogFailure extends Equatable {
  const CatalogFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class ProductNotFoundFailure extends CatalogFailure {
  const ProductNotFoundFailure(super.message);
}

class InvalidProductFailure extends CatalogFailure {
  const InvalidProductFailure(super.message);
}

class DuplicateSkuFailure extends CatalogFailure {
  const DuplicateSkuFailure(super.message);
}

class CatalogNetworkFailure extends CatalogFailure {
  const CatalogNetworkFailure(super.message);
}

class UnknownCatalogFailure extends CatalogFailure {
  const UnknownCatalogFailure(super.message);
}
