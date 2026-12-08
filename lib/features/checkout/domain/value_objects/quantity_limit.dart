import 'dart:math' as math;

import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';
import 'package:falik/features/checkout/domain/value_objects/checkout_limits.dart';

enum QuantityLimitReason { perItemMax, orderMax, stock }


abstract final class QuantityGuard {
  static int maxFor(Product product) =>
      math.min(product.stock, CheckoutLimits.maxItemQuantity);


  static QuantityLimitReason? check(Cart cart, Product product, int requested) {
    final current = cart.items
        .where((item) => item.product.id == product.id)
        .fold(0, (sum, item) => sum + item.quantity);
    if (requested <= current) return null;

    if (requested > product.stock) return QuantityLimitReason.stock;
    if (requested > CheckoutLimits.maxItemQuantity) {
      return QuantityLimitReason.perItemMax;
    }
    if (cart.totalQuantity - current + requested >
        CheckoutLimits.maxTotalItems) {
      return QuantityLimitReason.orderMax;
    }
    return null;
  }
}
