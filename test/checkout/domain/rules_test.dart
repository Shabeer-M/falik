import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';
import 'package:falik/features/checkout/domain/value_objects/promo_code.dart';
import 'package:falik/features/checkout/domain/value_objects/quantity_limit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

List<ViolationType> types(Cart cart) => [
  for (final violation in validator.validate(cart)) violation.type,
];

class _NegativeCart extends Cart {
  _NegativeCart() : super(items: [item('a', 1)]);

  @override
  int get totalMinor => -1;
}

void main() {
  group('OrderValidator', () {
    test('an empty basket is rejected', () {
      expect(types(cartOf([])), [ViolationType.emptyCart]);
      expect(validator.validate(cartOf([])).isEmpty, isFalse);
    });

    test('quantity must be from 1 to 5', () {
      for (final quantity in [1, 5]) {
        expect(types(cartOf([item('a', quantity)])), isEmpty);
      }
      for (final quantity in [-1, 0, 6]) {
        expect(types(cartOf([item('a', quantity)])), [
          ViolationType.quantityOutOfRange,
        ]);
      }
    });

    test('lines of the same product are added together', () {
      final violations = validator.validate(
        cartOf([item('a', 3), item('a', 3)]),
      );
      expect(violations, [
        const RuleViolation(ViolationType.quantityOutOfRange, productId: 'a'),
      ]);
    });

    test('an order holds at most 10 items', () {
      expect(types(cartOf([item('a', 5), item('b', 5)])), isEmpty);
      expect(types(cartOf([item('a', 5), item('b', 5), item('c', 1)])), [
        ViolationType.totalItemsExceeded,
      ]);
    });

    test('a badly formatted promo is rejected', () {
      final cart = cartOf([
        item('a', 1),
      ], promo: const Promo(code: 'ab', discountPercent: 5));
      expect(types(cart), [ViolationType.invalidPromoFormat]);
    });

    test('a negative total is rejected', () {
      // Cart clamps its own total, so only a pricing mistake could do this.
      // The rule is the second line of defence.
      expect(types(_NegativeCart()), [ViolationType.negativeTotal]);
    });
  });

  group('PromoCode', () {
    test('accepts 6 to 10 capitals or digits', () {
      for (final code in ['ABCDEF', 'ABCDEFGHIJ', 'SAVE10', '123456']) {
        expect(PromoCode.isValidFormat(code), isTrue, reason: code);
      }
    });

    test('rejects everything else', () {
      for (final code in [
        '',
        'ABCDE',
        'ABCDEFGHIJK',
        'abcdef',
        'ABC-12',
        'ABC 12',
        'ABCDEF\n',
      ]) {
        expect(PromoCode.isValidFormat(code), isFalse, reason: code);
      }
    });
  });

  group('QuantityGuard', () {
    final plenty = product('a');

    test('allows a quantity inside every limit', () {
      expect(QuantityGuard.check(cartOf([]), plenty, 5), isNull);
    });

    test('reports stock before the per-item limit', () {
      expect(
        QuantityGuard.check(cartOf([]), product('a', stock: 3), 6),
        QuantityLimitReason.stock,
      );
    });

    test('reports the per-item limit', () {
      expect(
        QuantityGuard.check(cartOf([]), plenty, 6),
        QuantityLimitReason.perItemMax,
      );
    });

    test('reports the order limit', () {
      final full = cartOf([item('b', 5), item('c', 5)]);
      expect(
        QuantityGuard.check(full, plenty, 1),
        QuantityLimitReason.orderMax,
      );
    });

    test('always allows a reduction', () {
      final over = cartOf([item('a', 8), item('b', 5)]);
      expect(QuantityGuard.check(over, plenty, 7), isNull);
    });
  });
}
