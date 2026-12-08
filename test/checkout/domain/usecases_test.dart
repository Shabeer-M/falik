import 'package:falik/core/result/failures.dart';
import 'package:falik/core/result/result.dart';
import 'package:falik/features/checkout/domain/entities/product_page.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/usecases/get_products.dart';
import 'package:falik/features/checkout/domain/usecases/place_order.dart';
import 'package:falik/features/checkout/domain/usecases/validate_promo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/orders.dart';

void main() {
  late MockCheckoutRepository repository;

  setUpAll(() => registerFallbackValue(cartOf([])));
  setUp(() => repository = MockCheckoutRepository());

  test('GetProducts asks for one page from the offset', () async {
    const page = ProductPage(products: [], hasMore: false);
    when(() => repository.getProducts(offset: 40, limit: 20))
        .thenAnswer((_) async => const Success(page));

    expect(await GetProducts(repository)(40), const Success(page));
  });

  group('ValidatePromo', () {
    test('rejects a bad format without calling the backend', () async {
      final result = await ValidatePromo(repository)('abc');

      expect(failureOf(result), isA<ValidationFailure>());
      verifyNever(() => repository.validatePromo(any()));
    });

    test('asks the backend about a well-formed code', () async {
      when(() => repository.validatePromo('SAVE10'))
          .thenAnswer((_) async => const Success(save10));

      expect(dataOf(await ValidatePromo(repository)('SAVE10')), save10);
    });
  });

  group('PlaceOrder', () {
    test('never sends an invalid cart', () async {
      final result = await PlaceOrder(repository, validator)(cartOf([]));

      expect(failureOf(result), isA<ValidationFailure>());
      verifyNever(() => repository.placeOrder(any()));
    });

    test('sends a valid cart and returns what the backend says', () async {
      final order = orderOf();
      final cart = cartOf([item('a', 1)]);
      when(() => repository.placeOrder(cart))
          .thenAnswer((_) async => Success(order));

      expect(dataOf(await PlaceOrder(repository, validator)(cart)), order);
    });

    test('passes a backend failure through', () async {
      when(() => repository.placeOrder(any()))
          .thenAnswer((_) async => const Failed(NetworkFailure()));

      final result = await PlaceOrder(repository, validator)(
        cartOf([item('a', 1)]),
      );

      expect(failureOf(result), const NetworkFailure());
    });
  });
}
