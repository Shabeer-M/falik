import 'package:equatable/equatable.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';

class ProductPage extends Equatable {
  const ProductPage({required this.products, required this.hasMore});

  final List<Product> products;
  final bool hasMore;

  @override
  List<Object?> get props => [products, hasMore];
}
