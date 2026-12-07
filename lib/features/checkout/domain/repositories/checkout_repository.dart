import 'package:falik/core/result/result.dart';
import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/entities/order.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';

abstract interface class CheckoutRepository {
  Future<Result<List<Product>>> getProducts();

  Future<Result<Promo>> validatePromo(String code);

  Future<Result<Order>> placeOrder(Cart cart);
}
