import 'package:falik/features/checkout/domain/entities/promo.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  group('Cart totals', () {
    test('an empty cart costs nothing', () {
      final cart = cartOf([]);
      expect(cart.isEmpty, isTrue);
      expect(cart.totalQuantity, 0);
      expect(cart.totalMinor, 0);
      expect(cart.deliveryFeeMinor, 0);
    });

    test('adds line totals and quantities', () {
      final cart = cartOf([item('a', 2, price: 500), item('b', 3, price: 100)]);
      expect(cart.subtotalMinor, 1300);
      expect(cart.totalQuantity, 5);
    });

    test('discount, delivery and VAT, rounding halves up', () {
      final cart = cartOf([item('a', 1, price: 12345)], promo: save10);
      expect(cart.discountMinor, 1235); // 1234.5
      expect(cart.deliveryFeeMinor, 1500);
      expect(cart.vatMinor, 556); // 5% of 11110
      expect(cart.totalMinor, 12345 - 1235 + 1500 + 556);
    });

    test('delivery is free from AED 200, judged before the discount', () {
      expect(cartOf([item('a', 1, price: 19999)]).deliveryFeeMinor, 1500);
      expect(cartOf([item('a', 1, price: 20000)]).deliveryFeeMinor, 0);
      expect(
        cartOf([item('a', 1, price: 20000)], promo: save10).deliveryFeeMinor,
        0,
      );
    });

    test('a discount over 100% cannot make the total negative', () {
      final cart = cartOf([
        item('a', 1),
      ], promo: const Promo(code: 'TOOMUCH', discountPercent: 200));
      expect(cart.discountMinor, cart.subtotalMinor);
      expect(cart.totalMinor, 0);
    });

    test('a negative discount is ignored', () {
      final cart = cartOf([
        item('a', 1),
      ], promo: const Promo(code: 'NEGATIVE', discountPercent: -50));
      expect(cart.discountMinor, 0);
    });

    test('a negative price cannot make the total negative', () {
      expect(cartOf([item('a', 1, price: -500)]).totalMinor, 0);
    });
  });

  group('Cart copyWith', () {
    final cart = cartOf([item('a', 1)], promo: save10);

    test('keeps what is not given', () {
      expect(cart.copyWith(), cart);
    });

    test('clearPromo removes the promo', () {
      expect(cart.copyWith(clearPromo: true).promo, isNull);
    });

    test('items cannot be changed from outside', () {
      expect(() => cart.items.clear(), throwsUnsupportedError);
    });
  });

  test('CartItem line total and copyWith', () {
    final line = item('a', 3, price: 250);
    expect(line.lineTotalMinor, 750);
    expect(line.copyWith(quantity: 4).lineTotalMinor, 1000);
    expect(line.copyWith(), line);
  });
}
