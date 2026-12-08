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
  const MockCheckoutRemoteDataSource(this._network);

  final SimulatedNetwork _network;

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
        for (final product in mockCatalogue.skip(offset).take(limit))
          Map.of(product),
      ],
      'has_more': offset + limit < mockCatalogue.length,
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

  Cart _priceCart(Map<String, dynamic> request) {
    final requested = <String, int>{};
    final items = <CartItem>[];

    for (final line in request['items'] as List<dynamic>) {
      final {'productId': String id, 'quantity': int quantity} =
          line as Map<String, dynamic>;
      final product = _findProduct(id);
      final total = requested[id] = (requested[id] ?? 0) + quantity;
      final available = _availableStock(product);

      if (total > available) {
        throw InsufficientStockException(
          productId: id,
          requested: total,
          available: available,
        );
      }
      items.add(CartItem(product: product, quantity: quantity));
    }

    final code = request['promoCode'] as String?;
    return Cart(
      items: items,
      promo: code == null
          ? null
          : Promo(code: code, discountPercent: _percentFor(code)),
    );
  }

  /// Under [MockScenario.stockChanged] another customer has just bought one
  /// of everything. It exists so the stock rejection can still be shown even
  /// though the app respects the stock it already knows about.
  int _availableStock(Product product) =>
      _network.scenario == MockScenario.stockChanged
      ? math.max(0, product.stock - _boughtElsewhere)
      : product.stock;

  Product _findProduct(String id) {
    for (final json in mockCatalogue) {
      if (json['id'] == id) {
        return Product(
          id: id,
          name: json['name'] as String,
          unitPriceMinor: json['price_minor'] as int,
          stock: json['stock'] as int,
        );
      }
    }
    throw const ServerException(statusCode: 400);
  }
}
