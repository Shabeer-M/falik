import 'package:falik/core/result/failures.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';
import 'package:falik/features/checkout/domain/value_objects/quantity_limit.dart';
import 'package:falik/features/checkout/presentation/mappers/checkout_message_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  final products = [product('a')];

  test('transport failures have their own messages', () {
    expect(const NetworkFailure().toMessage(), contains('connection'));
    expect(const ServerFailure().toMessage(), contains('our side'));
    expect(const UnexpectedFailure().toMessage(), contains('went wrong'));
  });

  test('stock messages name the product', () {
    String message(int available) => InsufficientStockFailure(
      productId: 'a',
      requested: 3,
      available: available,
    ).toMessage(products: products);

    expect(message(2), startsWith('Only 2 left of Product a.'));
    expect(message(0), contains('Product a is out of stock'));
  });

  test('promo rejections say why', () {
    expect(
      const InvalidPromoFailure(PromoRejectionReason.expired).toMessage(),
      contains('expired'),
    );
    expect(
      const InvalidPromoFailure(PromoRejectionReason.invalid).toMessage(),
      contains("isn't valid"),
    );
  });

  test('each rule violation explains itself', () {
    String message(ViolationType type) =>
        RuleViolation(type, productId: 'a').toMessage(products: products);

    expect(message(ViolationType.emptyCart), 'Your basket is empty.');
    expect(
      message(ViolationType.quantityOutOfRange),
      'Choose between 1 and 5 of Product a.',
    );
    expect(
      message(ViolationType.totalItemsExceeded),
      'You can order up to 10 items at a time.',
    );
    expect(
      message(ViolationType.invalidPromoFormat),
      'Promo codes are 6 to 10 capital letters or numbers.',
    );
    expect(message(ViolationType.negativeTotal), contains("isn't valid"));
    expect(
      message(ViolationType.unknownProduct),
      contains('no longer available'),
    );
  });

  test('a validation failure shows its first violation', () {
    expect(
      const ValidationFailure([RuleViolation(ViolationType.emptyCart)])
          .toMessage(),
      'Your basket is empty.',
    );
    expect(const ValidationFailure([]).toMessage(), contains('went wrong'));
  });

  test('limit hints are per item; the order limit has none', () {
    expect(
      QuantityLimitReason.stock.itemHint(stock: 3),
      'Only 3 left in stock.',
    );
    expect(QuantityLimitReason.stock.toMessage(stock: 0), 'Out of stock.');
    expect(QuantityLimitReason.perItemMax.itemHint(stock: 9), contains('5'));
    expect(QuantityLimitReason.orderMax.itemHint(stock: 9), isNull);
    expect(QuantityLimitReason.orderMax.toMessage(stock: 9), contains('10'));
  });
}
