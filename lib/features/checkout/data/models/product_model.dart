import 'package:falik/features/checkout/data/models/json_field.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.priceMinor,
    required this.stock,
    this.description = '',
    this.thumbnailUrl,
    this.imageUrls = const [],
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: readField<String>(json, 'id'),
    name: readField<String>(json, 'name'),
    priceMinor: readField<int>(json, 'price_minor'),
    stock: readField<int>(json, 'stock'),
    // Presentation extras: a product without them is still sellable.
    description: json['description'] as String? ?? '',
    thumbnailUrl: json['thumbnail'] as String?,
    imageUrls: [...?(json['images'] as List<dynamic>?)?.cast<String>()],
  );

  final String id;
  final String name;
  final int priceMinor;
  final int stock;
  final String description;
  final String? thumbnailUrl;
  final List<String> imageUrls;

  Product toEntity() => Product(
    id: id,
    name: name,
    unitPriceMinor: priceMinor,
    stock: stock,
    description: description,
    thumbnailUrl: thumbnailUrl,
    imageUrls: imageUrls,
  );
}
