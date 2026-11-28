import '../../domain/entities/product.dart';
import '../models/product_model.dart';

class ProductMapper {
  Product toEntity(ProductModel model) => Product(
    id: model.id,
    name: model.name,
    sku: model.sku,
    category: model.category,
    price: model.price,
    stockQuantity: model.stockQuantity,
    isActive: model.isActive,
    description: model.description,
  );

  ProductModel toModel(Product entity) => ProductModel(
    id: entity.id,
    name: entity.name,
    sku: entity.sku,
    category: entity.category,
    price: entity.price,
    stockQuantity: entity.stockQuantity,
    isActive: entity.isActive,
    description: entity.description,
  );
}

extension ProductModelX on ProductModel {
  Product toEntity() => ProductMapper().toEntity(this);
}

extension ProductX on Product {
  ProductModel toModel() => ProductMapper().toModel(this);
}
