import 'package:equatable/equatable.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';

class CartItem extends Equatable {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  /// In minor units.
  int get lineTotalMinor => product.unitPriceMinor * quantity;

  CartItem copyWith({Product? product, int? quantity}) => CartItem(
    product: product ?? this.product,
    quantity: quantity ?? this.quantity,
  );

  @override
  List<Object?> get props => [product, quantity];
}
