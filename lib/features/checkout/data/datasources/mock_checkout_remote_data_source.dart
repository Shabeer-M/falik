import 'package:falik/core/network/simulated_network.dart';
import 'package:falik/core/result/exceptions.dart';
import 'package:falik/features/checkout/data/datasources/checkout_remote_data_source.dart';
import 'package:falik/features/checkout/data/exceptions/checkout_exceptions.dart';
import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/entities/cart_item.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';


class MockCheckoutRemoteDataSource implements CheckoutRemoteDataSource {
  const MockCheckoutRemoteDataSource(this._network);

  final SimulatedNetwork _network;

  static const List<Map<String, dynamic>> _catalogue = [
    {
      'id': 'headphones',
      'name': 'Wireless Headphones',
      'price': 249900,
      'stock': 3,
    },
    {
      'id': 'bottle',
      'name': 'Stainless Steel Bottle',
      'price': 79900,
      'stock': 24,
    },
    {'id': 'lamp', 'name': 'Minimal Desk Lamp', 'price': 129900, 'stock': 12},
    {'id': 'notebook', 'name': 'Linen Notebook', 'price': 34900, 'stock': 40},
    {'id': 'speaker', 'name': 'Portable Speaker', 'price': 189900, 'stock': 0},
  ];

  static const Map<String, int> _promoPercents = {
    'SAVE10': 10,
    'WELCOME20': 20,
  };

  @override
  Future<List<Map<String, dynamic>>> fetchProducts() async {
    await _network();
    return [for (final product in _catalogue) Map.of(product)];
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
      'total': cart.total,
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

      if (total > product.stock) {
        throw InsufficientStockException(
          productId: id,
          requested: total,
          available: product.stock,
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

  Product _findProduct(String id) {
    for (final json in _catalogue) {
      if (json['id'] == id) {
        return Product(
          id: id,
          name: json['name'] as String,
          unitPrice: json['price'] as int,
          stock: json['stock'] as int,
        );
      }
    }
    // An unknown product is a bad request.
    throw const ServerException(statusCode: 400);
  }
}
