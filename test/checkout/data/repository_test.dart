import 'dart:async';

import 'package:falik/core/result/exceptions.dart';
import 'package:falik/core/result/failures.dart';
import 'package:falik/core/result/result.dart';
import 'package:falik/features/checkout/data/datasources/checkout_remote_data_source.dart';
import 'package:falik/features/checkout/data/exceptions/checkout_exceptions.dart';
import 'package:falik/features/checkout/data/repositories/checkout_repository_impl.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockDataSource extends Mock implements CheckoutRemoteDataSource {}

void main() {
  late _MockDataSource source;
  late CheckoutRepositoryImpl repository;

  setUp(() {
    source = _MockDataSource();
    repository = CheckoutRepositoryImpl(source);
  });

  test('getProducts turns JSON into a page', () async {
    when(() => source.fetchProducts(offset: 0, limit: 2)).thenAnswer(
      (_) async => {
        'items': [
          {'id': 'a', 'name': 'A', 'price_minor': 1, 'stock': 1},
        ],
        'has_more': true,
      },
    );

    final page = dataOf(await repository.getProducts(offset: 0, limit: 2));

    expect(page.products.single.id, 'a');
    expect(page.hasMore, isTrue);
  });

  test('placeOrder sends the request and reads the response', () async {
    when(() => source.placeOrder(any())).thenAnswer(
      (_) async => {
        'orderId': 'ORD-1',
        'subtotal_minor': 4,
        'discount_minor': 0,
        'delivery_fee_minor': 3,
        'vat_minor': 0,
        'total_minor': 7,
        'placedAt': '2026-01-01T00:00:00Z',
      },
    );

    final order = dataOf(await repository.placeOrder(cartOf([item('a', 1)])));

    expect(order.totalMinor, 7);
    verify(
      () => source.placeOrder({
        'items': [
          {'productId': 'a', 'quantity': 1},
        ],
        'promoCode': null,
      }),
    ).called(1);
  });

  group('maps exceptions to failures', () {
    final cases = <String, (Object, Failure)>{
      'stock': (
        const InsufficientStockException(
          productId: 'a',
          requested: 3,
          available: 1,
        ),
        const InsufficientStockFailure(
          productId: 'a',
          requested: 3,
          available: 1,
        ),
      ),
      'promo': (
        const InvalidPromoException(PromoRejectionReason.expired),
        const InvalidPromoFailure(PromoRejectionReason.expired),
      ),
      'network': (const NetworkException(), const NetworkFailure()),
      'timeout': (TimeoutException('slow'), const NetworkFailure()),
      'server': (
        const ServerException(statusCode: 503),
        const ServerFailure(statusCode: 503),
      ),
      'anything else': (StateError('boom'), const UnexpectedFailure()),
    };

    for (final MapEntry(key: name, value: (thrown, failure)) in cases.entries) {
      test(name, () async {
        when(() => source.validatePromo(any()))
            .thenAnswer((_) async => throw thrown);

        expect(failureOf(await repository.validatePromo('SAVE10')), failure);
      });
    }

    test('a malformed response', () async {
      when(() => source.validatePromo(any()))
          .thenAnswer((_) async => {'code': 'SAVE10'});

      expect(
        failureOf(await repository.validatePromo('SAVE10')),
        const UnexpectedFailure(),
      );
    });
  });

  testWidgets('gives up on a silent backend after 5 seconds', (tester) async {
    when(() => source.validatePromo(any()))
        .thenAnswer((_) => Completer<Map<String, dynamic>>().future);

    Result<Promo>? result;
    unawaited(repository.validatePromo('SAVE10').then((r) => result = r));
    await tester.pump(const Duration(seconds: 4));
    expect(result, isNull);

    await tester.pump(const Duration(seconds: 2));
    expect(failureOf(result!), const NetworkFailure());
  });
}
