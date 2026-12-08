import 'dart:math' as math;

import 'package:falik/core/network/mock_server_config.dart';
import 'package:falik/core/network/simulated_network.dart';
import 'package:falik/core/result/exceptions.dart';
import 'package:falik/features/checkout/data/datasources/checkout_remote_data_source.dart';
import 'package:falik/features/checkout/data/datasources/mock_catalogue.dart';
import 'package:falik/features/checkout/data/exceptions/checkout_exceptions.dart';
import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/entities/cart_item.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';
import 'package:falik/features/checkout/domain/value_objects/checkout_limits.dart';

/// Simulated backend. Every call goes through [SimulatedNetwork] first.
///
/// How to trigger each scenario:
/// - Insufficient stock: fill a basket to a product's shown stock (3
///   headphones), choose "Stock changed since loading", then place the order.
///   The app blocks quantities above known stock, so this is how the backend
///   comes to disagree with it.
/// - Expired promo: apply `EXPIRED`. Invalid: e.g. `NOPE123`.
/// - Valid promos: `SAVE10` (10%) and `WELCOME20` (20%).
/// - Network error / server error: the "Timeout" and "Server error" options.
class MockCheckoutRemoteDataSource implements CheckoutRemoteDataSource {
  const MockCheckoutRemoteDataSource(
    this._network, {
    this._catalogue = mockCatalogue,
  });

  final SimulatedNetwork _network;

  /// Replaceable so tests can describe stock and prices of their own.
  final List<Map<String, dynamic>> _catalogue;

  static const int _boughtElsewhere = 1;

  static const Map<String, int> _promoPercents = {
    'SAVE10': 10,
    'WELCOME20': 20,
  };

  @override
  Future<Map<String, dynamic>> fetchProducts({
    required int offset,
    required int limit,
  }) async {
    await _network();
    return {
      'items': [
        for (final product in _catalogue.skip(offset).take(limit))
          Map.of(product),
      ],
      'has_more': offset + limit < _catalogue.length,
    };
  }

  @override
  Future<Map<String, dynamic>> validatePromo(String code) async {
    await _network();
    return {'code': code, 'discountPercent': _percentFor(code)};
  }

  @override
  Future<Map<String, dynamic>> placeOrder(Map<String, dynamic> request) async {
    await _network();

    final cart = _priceCart(request);
    final now = DateTime.now().toUtc();

    return {
      'orderId': 'ORD-${now.millisecondsSinceEpoch}',
      'subtotal_minor': cart.subtotalMinor,
      'discount_minor': cart.discountMinor,
      'delivery_fee_minor': cart.deliveryFeeMinor,
      'vat_minor': cart.vatMinor,
      'total_minor': cart.totalMinor,
      'placedAt': now.toIso8601String(),
    };
  }

  int _percentFor(String code) {
    if (code == 'EXPIRED') {
      throw const InvalidPromoException(PromoRejectionReason.expired);
    }
    return _promoPercents[code] ??
        (throw const InvalidPromoException(PromoRejectionReason.invalid));
  }

  /// Checks the order as a real server would, trusting nothing the app may
  /// already have checked, then prices it from the server's own catalogue.
  Cart _priceCart(Map<String, dynamic> request) {
    final lines = _readLines(request);
    final quantities = _checkQuantities(lines);

    final products = {for (final id in quantities.keys) id: _findProduct(id)};
    for (final MapEntry(key: id, value: quantity) in quantities.entries) {
      final available = _availableStock(products[id]!);
      if (quantity > available) {
        throw InsufficientStockException(
          productId: id,
          requested: quantity,
          available: available,
        );
      }
    }

    final code = request['promoCode'] as String?;
    final cart = Cart(
      items: [
        for (final MapEntry(key: id, value: quantity) in quantities.entries)
          CartItem(product: products[id]!, quantity: quantity),
      ],
      promo: code == null
          ? null
          : Promo(code: code, discountPercent: _percentFor(code)),
    );

    // The clamped total hides a bad price, so check the goods themselves.
    if (cart.subtotalMinor < 0 || cart.totalMinor < 0) {
      throw const InvalidOrderException(ViolationType.negativeTotal);
    }
    return cart;
  }

  List<(String, int)> _readLines(Map<String, dynamic> request) => [
    for (final line in request['items'] as List<dynamic>)
      if (line case {'productId': final String id, 'quantity': final int q})
        (id, q)
      else
        throw const ServerException(statusCode: 400),
  ];

  /// Returns the quantity per product, with repeated lines added together.
  Map<String, int> _checkQuantities(List<(String, int)> lines) {
    if (lines.isEmpty) {
      throw const InvalidOrderException(ViolationType.emptyCart);
    }

    final quantities = <String, int>{};
    for (final (id, quantity) in lines) {
      // Per line, so a negative line cannot cancel out a large one.
      if (quantity < CheckoutLimits.minItemQuantity) {
        throw InvalidOrderException(
          ViolationType.quantityOutOfRange,
          productId: id,
        );
      }
      quantities[id] = (quantities[id] ?? 0) + quantity;
    }

    for (final MapEntry(key: id, value: quantity) in quantities.entries) {
      if (quantity > CheckoutLimits.maxItemQuantity) {
        throw InvalidOrderException(
          ViolationType.quantityOutOfRange,
          productId: id,
        );
      }
    }
    final total = quantities.values.fold(0, (sum, quantity) => sum + quantity);
    if (total > CheckoutLimits.maxTotalItems) {
      throw const InvalidOrderException(ViolationType.totalItemsExceeded);
    }
    return quantities;
  }

  /// Under [MockScenario.stockChanged] another customer has just bought one
  /// of everything. It exists so the stock rejection can still be shown even
  /// though the app respects the stock it already knows about.
  int _availableStock(Product product) =>
      _network.scenario == MockScenario.stockChanged
      ? math.max(0, product.stock - _boughtElsewhere)
      : product.stock;

  Product _findProduct(String id) {
    for (final json in _catalogue) {
      if (json['id'] == id) {
        return Product(
          id: id,
          name: json['name'] as String,
          unitPriceMinor: json['price_minor'] as int,
          stock: json['stock'] as int,
        );
      }
    }
    throw InvalidOrderException(ViolationType.unknownProduct, productId: id);
  }
}
