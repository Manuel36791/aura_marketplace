import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'product_model.g.dart';

@JsonSerializable()
class ProductModel extends Equatable {
  const ProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.price,
    required this.stockQuantity,
    this.isActive = true,
    this.description,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  final String id;
  final String name;
  final String sku;
  final String category;
  final double price;
  final int stockQuantity;
  final bool isActive;
  final String? description;

  Map<String, dynamic> toJson() => _$ProductModelToJson(this);

  @override
  List<Object?> get props => [
    id,
    name,
    sku,
    category,
    price,
    stockQuantity,
    isActive,
    description,
  ];
}
