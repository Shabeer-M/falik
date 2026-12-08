import 'package:bloc_test/bloc_test.dart';
import 'package:falik/core/result/failures.dart';
import 'package:falik/core/result/result.dart';
import 'package:falik/features/checkout/domain/entities/product_page.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/usecases/get_products.dart';
import 'package:falik/features/checkout/domain/usecases/place_order.dart';
import 'package:falik/features/checkout/domain/usecases/validate_promo.dart';
import 'package:falik/features/checkout/domain/value_objects/quantity_limit.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/orders.dart';

final _a = product('a');
final _low = product('low', stock: 2);
final _soldOut = product('gone', stock: 0);
final _b = product('b');
final _order = orderOf();

void main() {
  late MockCheckoutRepository repository;

  setUpAll(() => registerFallbackValue(cartOf([])));

  setUp(() {
    repository = MockCheckoutRepository();
    when(() => repository.getProducts(offset: 0, limit: 20)).thenAnswer(
      (_) async =>
          Success(ProductPage(products: [_a, _low, _soldOut], hasMore: true)),
    );
    when(() => repository.getProducts(offset: 3, limit: 20)).thenAnswer(
      (_) async => Success(ProductPage(products: [_b], hasMore: false)),
    );
    when(() => repository.validatePromo('SAVE10'))
        .thenAnswer((_) async => const Success(save10));
    when(() => repository.placeOrder(any()))
        .thenAnswer((_) async => Success(_order));
  });

  CheckoutBloc build() => CheckoutBloc(
    getProducts: GetProducts(repository),
    validatePromo: ValidatePromo(repository),
    placeOrder: PlaceOrder(repository, validator),
    orderValidator: validator,
  );

  /// Lets the bloc finish what it was sent.
  Future<void> send(CheckoutBloc bloc, List<CheckoutEvent> events) async {
    for (final event in events) {
      bloc.add(event);
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<CheckoutBloc> loaded([List<CheckoutEvent> events = const []]) async {
    final bloc = build();
    addTearDown(bloc.close);
    await send(bloc, [const CheckoutStarted(), ...events]);
    return bloc;
  }

  group('catalogue', () {
    blocTest<CheckoutBloc, CheckoutState>(
      'goes from loading to ready',
      build: build,
      act: (bloc) => bloc.add(const CheckoutStarted()),
      expect: () => [
        isA<CheckoutState>().having(
          (s) => s.catalogStatus,
          'status',
          CatalogStatus.loading,
        ),
        isA<CheckoutState>()
            .having((s) => s.catalogStatus, 'status', CatalogStatus.ready)
            .having((s) => s.products.length, 'products', 3),
      ],
    );

    test('keeps the failure when loading fails', () async {
      when(() => repository.getProducts(offset: 0, limit: 20))
          .thenAnswer((_) async => const Failed(NetworkFailure()));

      final bloc = await loaded();

      expect(bloc.state.catalogStatus, CatalogStatus.failure);
      expect(bloc.state.catalogFailure, const NetworkFailure());
    });

    test('appends the next page and stops at the end', () async {
      final bloc = await loaded([
        const NextProductsRequested(),
        const NextProductsRequested(),
      ]);

      expect(bloc.state.products, hasLength(4));
      expect(bloc.state.hasMoreProducts, isFalse);
      verify(() => repository.getProducts(offset: 3, limit: 20)).called(1);
    });

    test('a failed page keeps the products already loaded', () async {
      when(() => repository.getProducts(offset: 3, limit: 20))
          .thenAnswer((_) async => const Failed(ServerFailure()));

      final bloc = await loaded([const NextProductsRequested()]);

      expect(bloc.state.pageStatus, PageStatus.failure);
      expect(bloc.state.products, hasLength(3));
    });
  });

  group('basket', () {
    test('adds a product once', () async {
      final bloc = await loaded([const ItemAdded('a'), const ItemAdded('a')]);

      expect(bloc.state.quantityOf('a'), 1);
      expect(bloc.state.isInCart('a'), isTrue);
    });

    test('ignores an unknown product', () async {
      final bloc = await loaded([const ItemAdded('nothing')]);

      expect(bloc.state.cart.isEmpty, isTrue);
    });

    test('will not add a sold-out product and says why', () async {
      final bloc = await loaded([const ItemAdded('gone')]);

      expect(bloc.state.cart.isEmpty, isTrue);
      expect(bloc.state.quantityNotice?.reason, QuantityLimitReason.stock);
    });

    test('increments up to the stock only', () async {
      final bloc = await loaded([
        const ItemAdded('low'),
        const ItemQuantityIncremented('low'),
        const ItemQuantityIncremented('low'),
      ]);

      expect(bloc.state.quantityOf('low'), 2);
      expect(bloc.state.quantityNotice?.reason, QuantityLimitReason.stock);
    });

    test('a repeated refusal is a new notice, and can be consumed', () async {
      final bloc = await loaded([const ItemAdded('gone')]);
      final first = bloc.state.quantityNotice;
      await send(bloc, [const ItemAdded('gone')]);
      expect(bloc.state.quantityNotice, isNot(first));

      await send(bloc, [const QuantityNoticeConsumed()]);
      expect(bloc.state.quantityNotice, isNull);
    });

    test('sets, decrements and never goes below one', () async {
      final bloc = await loaded([
        const ItemAdded('a'),
        const ItemQuantityChanged('a', 4),
        const ItemQuantityDecremented('a'),
      ]);
      expect(bloc.state.quantityOf('a'), 3);

      await send(bloc, [const ItemQuantityChanged('a', 0)]);
      expect(bloc.state.quantityOf('a'), 3);
    });

    test('removes an item', () async {
      final bloc = await loaded([const ItemAdded('a'), const ItemRemoved('a')]);

      expect(bloc.state.cart.isEmpty, isTrue);
      expect(bloc.state.canPlaceOrder, isFalse);
    });
  });

  group('promo', () {
    test('applies a valid code', () async {
      final bloc = await loaded([const PromoCodeSubmitted('SAVE10')]);

      expect(bloc.state.promoStatus, PromoStatus.applied);
      expect(bloc.state.cart.promo, save10);
    });

    test('rejects a code, then dismisses the error', () async {
      when(() => repository.validatePromo('NOPE123')).thenAnswer(
        (_) async =>
            const Failed(InvalidPromoFailure(PromoRejectionReason.invalid)),
      );

      final bloc = await loaded([const PromoCodeSubmitted('NOPE123')]);
      expect(bloc.state.promoStatus, PromoStatus.rejected);
      expect(bloc.state.promoFailure, isA<InvalidPromoFailure>());

      await send(bloc, [const PromoErrorDismissed()]);
      expect(bloc.state.promoStatus, PromoStatus.idle);
      expect(bloc.state.promoFailure, isNull);
    });

    test('clears an applied code', () async {
      final bloc = await loaded([
        const PromoCodeSubmitted('SAVE10'),
        const PromoCodeCleared(),
      ]);

      expect(bloc.state.cart.promo, isNull);
      expect(bloc.state.promoStatus, PromoStatus.idle);
    });
  });

  group('order', () {
    test('is not sent for an empty basket', () async {
      await loaded([const OrderSubmitted()]);

      verifyNever(() => repository.placeOrder(any()));
    });

    test('succeeds and is never sent twice', () async {
      final bloc = await loaded([
        const ItemAdded('a'),
        const OrderSubmitted(),
        const OrderSubmitted(),
      ]);

      expect(bloc.state.submissionStatus, SubmissionStatus.success);
      expect(bloc.state.placedOrder, _order);
      verify(() => repository.placeOrder(any())).called(1);
    });

    test('reset empties the basket and keeps the catalogue', () async {
      final bloc = await loaded([
        const ItemAdded('a'),
        const OrderSubmitted(),
        const CheckoutReset(),
      ]);

      expect(bloc.state.cart.isEmpty, isTrue);
      expect(bloc.state.placedOrder, isNull);
      expect(bloc.state.products, hasLength(3));
      expect(bloc.state.hasMoreProducts, isTrue);
    });
  });
}
