import 'package:falik/core/result/failures.dart';
import 'package:falik/core/result/result.dart';
import 'package:falik/features/checkout/checkout_injection.dart';
import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/entities/cart_item.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';
import 'package:falik/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:falik/features/checkout/domain/rules/order_validator.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

class MockCheckoutRepository extends Mock implements CheckoutRepository {}

Product product(String id, {int price = 1000, int stock = 20}) =>
    Product(id: id, name: 'Product $id', unitPriceMinor: price, stock: stock);

CartItem item(String id, int quantity, {int price = 1000, int stock = 20}) =>
    CartItem(
      product: product(id, price: price, stock: stock),
      quantity: quantity,
    );

Cart cartOf(List<CartItem> items, {Promo? promo}) =>
    Cart(items: items, promo: promo);

const save10 = Promo(code: 'SAVE10', discountPercent: 10);

/// The validator the app really registers, so tests break if a rule is
/// unwired.
final OrderValidator validator = () {
  final getIt = GetIt.asNewInstance();
  initCheckoutFeature(getIt);
  return getIt<OrderValidator>();
}();

Failure failureOf(Result<Object?> result) => (result as Failed).failure;

T dataOf<T>(Result<T> result) => (result as Success<T>).data;
