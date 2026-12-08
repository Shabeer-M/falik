import 'package:falik/core/result/failures.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';
import 'package:falik/features/checkout/domain/value_objects/checkout_limits.dart';
import 'package:falik/features/checkout/domain/value_objects/quantity_limit.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';

const String _genericMessage = 'Something went wrong. Please try again.';
const String _unknownProduct = 'this item';

String _nameOf(String? productId, List<Product> products) {
  for (final product in products) {
    if (product.id == productId) return product.name;
  }
  return _unknownProduct;
}

extension FailureMessage on Failure {
  String toMessage({List<Product> products = const []}) => switch (this) {
    final CheckoutFailure failure => _checkoutMessage(failure, products),
    NetworkFailure() =>
      "Couldn't reach the server. Check your connection and try again.",
    ServerFailure() => 'Something went wrong on our side. Please try again.',
    _ => _genericMessage,
  };
}

String _checkoutMessage(CheckoutFailure failure, List<Product> products) =>
    switch (failure) {
      InsufficientStockFailure(:final productId, available: 0) =>
        'Sorry, ${_nameOf(productId, products)} is out of stock.',
      InsufficientStockFailure(:final productId, :final available) =>
        'Only $available left of ${_nameOf(productId, products)}.',
      InvalidPromoFailure(reason: PromoRejectionReason.expired) =>
        'This promo code has expired.',
      InvalidPromoFailure(reason: PromoRejectionReason.invalid) =>
        "This promo code isn't valid.",
      ValidationFailure(:final violations) =>
        violations.isEmpty
            ? _genericMessage
            : violations.first.toMessage(products: products),
    };

extension StockAdjustmentMessage on StockAdjustment {
  String toMessage() {
    if (available == 0) {
      return '$productName is out of stock and was removed from your basket.';
    }
    if (previousQuantity > available) {
      return 'Only $available left of $productName. We reduced your quantity '
          'from $previousQuantity to $available.';
    }
    return 'Only $available left of $productName.';
  }
}

extension RuleViolationMessage on RuleViolation {
  String toMessage({List<Product> products = const []}) => switch (type) {
    ViolationType.emptyCart => 'Your basket is empty.',
    ViolationType.quantityOutOfRange =>
      'Choose between ${CheckoutLimits.minItemQuantity} and '
          '${CheckoutLimits.maxItemQuantity} of '
          '${_nameOf(productId, products)}.',
    ViolationType.totalItemsExceeded =>
      'You can order up to ${CheckoutLimits.maxTotalItems} items at a time.',
    ViolationType.invalidPromoFormat =>
      'Promo codes are 6 to 10 capital letters or numbers.',
    ViolationType.negativeTotal =>
      "This order total isn't valid. Please review your basket.",
    ViolationType.unknownProduct =>
      'An item in your basket is no longer available.',
  };
}

/// Shown while the whole order is at its item limit.
String get orderLimitMessage =>
    'Orders are limited to ${CheckoutLimits.maxTotalItems} items in total.';

extension QuantityLimitMessage on QuantityLimitReason {
  /// [stock] is the product's stock, used when stock is what blocks.
  String toMessage({required int stock}) => switch (this) {
    QuantityLimitReason.stock =>
      stock == 0 ? 'Out of stock.' : 'Only $stock left in stock.',
    QuantityLimitReason.perItemMax =>
      'You can order up to ${CheckoutLimits.maxItemQuantity} of each item.',
    QuantityLimitReason.orderMax => orderLimitMessage,
  };

  /// A hint to keep under one item. The order limit is not about any single
  /// item, so it is shown once near the total instead.
  String? itemHint({required int stock}) => switch (this) {
    QuantityLimitReason.stock ||
    QuantityLimitReason.perItemMax => toMessage(stock: stock),
    QuantityLimitReason.orderMax => null,
  };
}
