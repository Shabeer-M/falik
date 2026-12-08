import 'package:falik/features/checkout/domain/entities/cart.dart';

class OrderRequestModel {
  const OrderRequestModel({required this.items, this.promoCode});

  factory OrderRequestModel.fromCart(Cart cart) => OrderRequestModel(
    items: [
      for (final item in cart.items)
        (productId: item.product.id, quantity: item.quantity),
    ],
    promoCode: cart.promo?.code,
  );

  final List<({String productId, int quantity})> items;
  final String? promoCode;

  Map<String, dynamic> toJson() => {
    'items': [
      for (final item in items)
        {'productId': item.productId, 'quantity': item.quantity},
    ],
    'promoCode': promoCode,
  };
}
