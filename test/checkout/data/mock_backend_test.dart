import 'package:falik/core/network/mock_server_config.dart';
import 'package:falik/core/network/simulated_network.dart';
import 'package:falik/core/result/exceptions.dart';
import 'package:falik/features/checkout/data/datasources/mock_catalogue.dart';
import 'package:falik/features/checkout/data/datasources/mock_checkout_remote_data_source.dart';
import 'package:falik/features/checkout/data/exceptions/checkout_exceptions.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> order(String id, int quantity, {String? promo}) => {
  'items': [
    {'productId': id, 'quantity': quantity},
  ],
  'promoCode': promo,
};

Matcher rejectsPromo(PromoRejectionReason reason) => throwsA(
  isA<InvalidPromoException>().having((e) => e.reason, 'reason', reason),
);

void main() {
  late MockServerConfig config;
  late SimulatedNetwork network;
  late MockCheckoutRemoteDataSource source;

  setUp(() {
    config = MockServerConfig()..latency = Duration.zero;
    network = SimulatedNetwork(config);
    source = MockCheckoutRemoteDataSource(network);
  });

  group('SimulatedNetwork', () {
    test('succeeds when normal or when only stock changed', () async {
      for (final scenario in [MockScenario.normal, MockScenario.stockChanged]) {
        config.scenario = scenario;
        await expectLater(network(), completes);
      }
    });

    test('throws for timeout and server error', () async {
      config.scenario = MockScenario.timeout;
      await expectLater(network(), throwsA(isA<NetworkException>()));
      config.scenario = MockScenario.serverError;
      await expectLater(network(), throwsA(isA<ServerException>()));
    });
  });

  test('the catalogue has 100 products with unique ids', () {
    expect(mockCatalogue, hasLength(100));
    expect({for (final p in mockCatalogue) p['id']}, hasLength(100));
  });

  test('fetchProducts pages to the end', () async {
    final first = await source.fetchProducts(offset: 0, limit: 20);
    final last = await source.fetchProducts(offset: 80, limit: 20);
    final past = await source.fetchProducts(offset: 100, limit: 20);

    expect(first['items'], hasLength(20));
    expect(first['has_more'], isTrue);
    expect(last['items'], hasLength(20));
    expect(last['has_more'], isFalse);
    expect(past['items'], isEmpty);
  });

  test('validatePromo accepts known codes only', () async {
    expect((await source.validatePromo('SAVE10'))['discountPercent'], 10);
    expect((await source.validatePromo('WELCOME20'))['discountPercent'], 20);
    await expectLater(
      source.validatePromo('EXPIRED'),
      rejectsPromo(PromoRejectionReason.expired),
    );
    await expectLater(
      source.validatePromo('NOPE123'),
      rejectsPromo(PromoRejectionReason.invalid),
    );
  });

  group('placeOrder', () {
    test('prices the order itself, including the promo', () async {
      final response = await source.placeOrder(
        order('bottle', 2, promo: 'SAVE10'),
      );

      expect(response, containsPair('subtotal_minor', 11800));
      expect(response, containsPair('discount_minor', 1180));
      expect(response, containsPair('delivery_fee_minor', 1500));
      expect(response, containsPair('vat_minor', 531));
      // 11800 - 1180 + 1500 + 531
      expect(response, containsPair('total_minor', 12651));
      expect(response['orderId'], startsWith('ORD-'));
    });

    test('rejects more than the stock', () async {
      await expectLater(
        source.placeOrder(order('headphones', 4)),
        throwsA(
          isA<InsufficientStockException>()
              .having((e) => e.productId, 'productId', 'headphones')
              .having((e) => e.available, 'available', 3),
        ),
      );
    });

    test('sees one fewer in stock after stock changed', () async {
      config.scenario = MockScenario.stockChanged;

      await expectLater(
        source.placeOrder(order('headphones', 3)),
        throwsA(isA<InsufficientStockException>()),
      );
    });

    test('rejects an expired promo', () async {
      await expectLater(
        source.placeOrder(order('bottle', 1, promo: 'EXPIRED')),
        rejectsPromo(PromoRejectionReason.expired),
      );
    });
  });
}
