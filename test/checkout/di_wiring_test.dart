// Resolves everything from the app's own registrations, so removing a rule
// from dependency injection fails a test here.
import 'package:falik/core/di/injection.dart';
import 'package:falik/core/network/mock_server_config.dart';
import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/rules/order_validator.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';
import 'package:falik/features/checkout/domain/usecases/place_order.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

class _NegativeCart extends Cart {
  _NegativeCart() : super(items: [item('bottle', 1)]);

  @override
  int get totalMinor => -1;
}

void main() {
  setUp(() async {
    await sl.reset();
    await configureDependencies();
    sl<MockServerConfig>().latency = Duration.zero;
  });

  final cases = <String, (Cart, RuleViolation)>{
    'empty basket': (cartOf([]), const RuleViolation(ViolationType.emptyCart)),
    'below 1 of a product': (
      cartOf([item('a', 0)]),
      const RuleViolation(ViolationType.quantityOutOfRange, productId: 'a'),
    ),
    'above 5 of a product': (
      cartOf([item('a', 6)]),
      const RuleViolation(ViolationType.quantityOutOfRange, productId: 'a'),
    ),
    'above 10 items': (
      cartOf([item('a', 5), item('b', 5), item('c', 1)]),
      const RuleViolation(ViolationType.totalItemsExceeded),
    ),
    'bad promo format': (
      cartOf([
        item('a', 1),
      ], promo: const Promo(code: 'abc', discountPercent: 5)),
      const RuleViolation(ViolationType.invalidPromoFormat),
    ),
    'negative total': (
      _NegativeCart(),
      const RuleViolation(ViolationType.negativeTotal),
    ),
  };

  for (final MapEntry(key: name, value: (cart, violation)) in cases.entries) {
    test('$name is refused by the registered rules and use case', () async {
      expect(sl<OrderValidator>().validate(cart), contains(violation));

      final result = await sl<PlaceOrder>()(cart);
      expect(
        (failureOf(result) as ValidationFailure).violations,
        contains(violation),
      );
    });
  }

  test('a basket at every limit is accepted', () {
    final cart = cartOf([item('a', 5), item('b', 5)], promo: save10);

    expect(sl<OrderValidator>().validate(cart), isEmpty);
  });
}
