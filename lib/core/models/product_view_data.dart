import 'package:flutter/material.dart';

/// Static data for the UI only. Replaced by domain entities later.
/// Prices are whole rupees.
class ProductViewData {
  const ProductViewData({
    required this.id,
    required this.name,
    required this.variant,
    required this.price,
    required this.stock,
    required this.icon,
    this.originalPrice,
  });

  final String id;
  final String name;
  final String variant;
  final int price;
  final int? originalPrice;
  final int stock;
  final IconData icon;

  int? get discountPercent => originalPrice == null
      ? null
      : ((originalPrice! - price) * 100 / originalPrice!).round();
}

class BasketLine {
  const BasketLine(this.product, this.quantity);

  final ProductViewData product;
  final int quantity;

  int get total => product.price * quantity;

  BasketLine copyWith({int? quantity}) =>
      BasketLine(product, quantity ?? this.quantity);
}

/// Display limits for the quantity controls.
abstract final class BasketLimits {
  static const int perProduct = 5;
  static const int perOrder = 10;
}

const headphones = ProductViewData(
  id: 'headphones',
  name: 'Wireless Headphones',
  variant: 'Matte Black',
  price: 2499,
  originalPrice: 3499,
  stock: 3,
  icon: Icons.headphones_outlined,
);

const bottle = ProductViewData(
  id: 'bottle',
  name: 'Stainless Steel Bottle',
  variant: '750 ml · Silver',
  price: 799,
  stock: 24,
  icon: Icons.water_drop_outlined,
);

const lamp = ProductViewData(
  id: 'lamp',
  name: 'Minimal Desk Lamp',
  variant: 'Warm White',
  price: 1299,
  originalPrice: 1599,
  stock: 12,
  icon: Icons.light_outlined,
);

const notebook = ProductViewData(
  id: 'notebook',
  name: 'Linen Notebook',
  variant: 'A5 · Dotted',
  price: 349,
  stock: 40,
  icon: Icons.menu_book_outlined,
);

const speaker = ProductViewData(
  id: 'speaker',
  name: 'Portable Speaker',
  variant: 'Stone Grey',
  price: 1899,
  stock: 0,
  icon: Icons.speaker_outlined,
);

const List<ProductViewData> dummyProducts = [
  headphones,
  bottle,
  lamp,
  notebook,
  speaker,
];

const List<BasketLine> dummyBasket = [
  BasketLine(headphones, 1),
  BasketLine(bottle, 2),
  BasketLine(lamp, 1),
];
