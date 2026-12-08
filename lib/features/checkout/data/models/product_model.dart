import 'package:falik/features/checkout/data/models/json_field.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: readField<String>(json, 'id'),
    name: readField<String>(json, 'name'),
    price: readField<int>(json, 'price'),
    stock: readField<int>(json, 'stock'),
  );

  final String id;
  final String name;
  final int price;
  final int stock;

  Product toEntity() =>
      Product(id: id, name: name, unitPrice: price, stock: stock);
}
