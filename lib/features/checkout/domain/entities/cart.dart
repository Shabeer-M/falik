import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:falik/features/checkout/domain/entities/cart_item.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';

/// The basket and its pricing. Amounts are integers in the currency's minor
/// unit, so no rounding error can creep in.
class Cart extends Equatable {
  Cart({required List<CartItem> items, this.promo})
    : items = List.unmodifiable(items);

  // Pricing assumptions for this assessment, in minor units of AED
  // (100 fils = 1 AED). A real backend would supply them.

  /// Free delivery from AED 200 of goods, before any discount.
  static const int freeDeliveryFromMinor = 20000;

  /// AED 15.
  static const int deliveryChargeMinor = 1500;

  /// UAE standard rate.
  static const int vatPercent = 5;

  final List<CartItem> items;
  final Promo? promo;

  bool get isEmpty => items.isEmpty;

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  int get subtotalMinor =>
      items.fold(0, (sum, item) => sum + item.lineTotalMinor);

  /// Never more than the subtotal and never below zero.
  int get discountMinor {
    final requested = _percentOf(subtotalMinor, promo?.discountPercent ?? 0);
    return math.max(0, math.min(requested, subtotalMinor));
  }

  /// Free for an empty or fully discounted cart, and for large orders.
  int get deliveryFeeMinor {
    if (subtotalMinor - discountMinor <= 0) return 0;
    return subtotalMinor >= freeDeliveryFromMinor ? 0 : deliveryChargeMinor;
  }

  /// Charged on the discounted goods, not on delivery (an assumption).
  int get vatMinor =>
      math.max(0, _percentOf(subtotalMinor - discountMinor, vatPercent));

  int get totalMinor =>
      math.max(0, subtotalMinor - discountMinor + deliveryFeeMinor + vatMinor);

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
