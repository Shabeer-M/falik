// Calls the data source directly, so nothing in the app can pre-filter.
import 'package:falik/core/network/mock_server_config.dart';
import 'package:falik/core/network/simulated_network.dart';
import 'package:falik/core/result/exceptions.dart';
import 'package:falik/features/checkout/data/datasources/mock_checkout_remote_data_source.dart';
import 'package:falik/features/checkout/data/exceptions/checkout_exceptions.dart';
import 'package:falik/features/checkout/data/repositories/checkout_repository_impl.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

Map<String, dynamic> request(Map<String, int> lines, {String? promo}) => {
  'items': [
    for (final MapEntry(:key, :value) in lines.entries)
      {'productId': key, 'quantity': value},
  ],
  'promoCode': promo,
};

Matcher rejects(ViolationType type, [String? productId]) => throwsA(
  isA<InvalidOrderException>()
      .having((e) => e.violation, 'violation', type)
      .having((e) => e.productId, 'productId', productId),
);

void main() {
  final network = SimulatedNetwork(MockServerConfig()..latency = Duration.zero);
  // The shop's real products all have enough stock for these limits.
  final server = MockCheckoutRemoteDataSource(network);

  test('an empty order', () async {
    await expectLater(
      server.placeOrder(request({})),
      rejects(ViolationType.emptyCart),
    );
  });

  test('a quantity below 1', () async {
    for (final quantity in [0, -3]) {
      await expectLater(
        server.placeOrder(request({'bottle': quantity})),
        rejects(ViolationType.quantityOutOfRange, 'bottle'),
      );
    }
  });

  test('a negative line cannot offset a positive one', () async {
    await expectLater(
      server.placeOrder({
        'items': [
          {'productId': 'bottle', 'quantity': 8},
          {'productId': 'bottle', 'quantity': -4},
        ],
      }),
      rejects(ViolationType.quantityOutOfRange, 'bottle'),
    );
  });

  test('more than 5 of a product, also when split across lines', () async {
    await expectLater(
      server.placeOrder(request({'bottle': 6})),
      rejects(ViolationType.quantityOutOfRange, 'bottle'),
    );
    await expectLater(
      server.placeOrder({
        'items': [
          {'productId': 'bottle', 'quantity': 3},
          {'productId': 'bottle', 'quantity': 3},
        ],
      }),
      rejects(ViolationType.quantityOutOfRange, 'bottle'),
    );
  });

  test('more than 10 items, while exactly 10 is accepted', () async {
    await expectLater(
      server.placeOrder(request({'bottle': 5, 'notebook': 5, 'lamp': 1})),
      rejects(ViolationType.totalItemsExceeded),
    );
    await expectLater(
      server.placeOrder(request({'bottle': 5, 'notebook': 5})),
      completes,
    );
  });

  test('a negative total', () async {
    final broken = MockCheckoutRemoteDataSource(
      network,
      catalogue: const [
        {'id': 'x', 'name': 'X', 'price_minor': -100, 'stock': 5},
      ],
    );

    await expectLater(
      broken.placeOrder(request({'x': 1})),
      rejects(ViolationType.negativeTotal),
    );
  });

  test('an unknown product', () async {
    await expectLater(
      server.placeOrder(request({'nothing': 1})),
      rejects(ViolationType.unknownProduct, 'nothing'),
    );
  });

  test('a malformed line', () async {
    await expectLater(
      server.placeOrder({
        'items': [
          {'productId': 'bottle', 'quantity': '1'},
        ],
      }),
      throwsA(isA<ServerException>()),
    );
  });

  test('insufficient stock, including none at all', () async {
    for (final (id, quantity, left) in [
      ('headphones', 4, 3),
      ('speaker', 1, 0),
    ]) {
      await expectLater(
        server.placeOrder(request({id: quantity})),
        throwsA(
          isA<InsufficientStockException>().having(
            (e) => e.available,
            'available',
            left,
          ),
        ),
      );
    }
  });

  test('an invalid or expired promo', () async {
    for (final code in ['NOPE123', 'EXPIRED', 'x']) {
      await expectLater(
        server.placeOrder(request({'bottle': 1}, promo: code)),
        throwsA(isA<InvalidPromoException>()),
      );
    }
  });

  test('a backend rejection reaches the app as a typed failure', () async {
    final repository = CheckoutRepositoryImpl(server);

    final result = await repository.placeOrder(cartOf([item('bottle', 6)]));

    expect(
      failureOf(result),
      const ValidationFailure([
        RuleViolation(ViolationType.quantityOutOfRange, productId: 'bottle'),
      ]),
    );
  });
}
