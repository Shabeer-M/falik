import 'package:falik/core/result/result.dart';
import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/entities/order.dart';
import 'package:falik/features/checkout/domain/entities/product_page.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';

abstract interface class CheckoutRepository {
  Future<Result<ProductPage>> getProducts({
    required int offset,
    required int limit,
  });

  Future<Result<Promo>> validatePromo(String code);

  Future<Result<Order>> placeOrder(Cart cart);
}
