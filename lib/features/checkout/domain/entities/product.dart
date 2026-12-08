import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.unitPriceMinor,
    required this.stock,
    this.description = '',
    this.thumbnailUrl,
    this.imageUrls = const [],
  });

  final String id;
  final String name;

  /// In minor units.
  final int unitPriceMinor;
  final int stock;
  final String description;

  /// Small photo for lists; null when the product has none.
  final String? thumbnailUrl;

  /// Full-size photos for the product page.
  final List<String> imageUrls;

  @override
  List<Object?> get props => [
    id,
    name,
    unitPriceMinor,
    stock,
    description,
    thumbnailUrl,
    imageUrls,
  ];
}
