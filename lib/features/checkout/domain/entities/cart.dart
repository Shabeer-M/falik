import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:falik/features/checkout/domain/entities/cart_item.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';

/// The basket and its pricing. All amounts are in paise.
class Cart extends Equatable {
  const Cart({required this.items, this.promo});

  static const int freeDeliveryFrom = 500000;
  static const int deliveryCharge = 4900;
  static const int taxPercent = 5;

  final List<CartItem> items;
  final Promo? promo;

  bool get isEmpty => items.isEmpty;

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  int get subtotal => items.fold(0, (sum, item) => sum + item.lineTotal);

  /// Never more than the subtotal and never below zero.
  int get discount {
    final requested = _percentOf(subtotal, promo?.discountPercent ?? 0);
    return math.max(0, math.min(requested, subtotal));
  }

  /// Free for an empty or fully discounted cart, and for large orders.
  int get deliveryFee {
    final payable = subtotal - discount;
    return payable <= 0 || payable >= freeDeliveryFrom ? 0 : deliveryCharge;
  }

  /// Charged on the discounted amount, not on delivery.
  int get tax => math.max(0, _percentOf(subtotal - discount, taxPercent));

  int get total => math.max(0, subtotal - discount + deliveryFee + tax);

  /// Integer percentage, rounding halves up.
  static int _percentOf(int amount, int percent) =>
      (amount * percent + 50) ~/ 100;

  Cart copyWith({
    List<CartItem>? items,
    Promo? promo,
    bool clearPromo = false,
  }) {
    return Cart(
      items: items ?? this.items,
      promo: clearPromo ? null : promo ?? this.promo,
    );
  }

  @override
  List<Object?> get props => [items, promo];
}
