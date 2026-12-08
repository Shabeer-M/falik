// The backend answers only when a test says so, which makes the order of
// events exact.
import 'dart:async';

import 'package:falik/core/result/failures.dart';
import 'package:falik/core/result/result.dart';
import 'package:falik/features/checkout/domain/entities/order.dart';
import 'package:falik/features/checkout/domain/entities/product_page.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/bloc_harness.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/orders.dart';

const _welcome = Promo(code: 'WELCOME20', discountPercent: 20);

void main() {
  late MockCheckoutRepository repository;
  late Completer<Result<Order>> order;
  late Map<String, Completer<Result<Promo>>> promos;

  setUpAll(() => registerFallbackValue(cartOf([])));

  setUp(() {
    repository = MockCheckoutRepository();
    order = Completer();
    promos = {'SAVE10': Completer(), 'WELCOME20': Completer()};
    when(() => repository.getProducts(offset: 0, limit: 20)).thenAnswer(
      (_) async =>
          Success(ProductPage(products: [product('a')], hasMore: true)),
    );
    when(() => repository.placeOrder(any())).thenAnswer((_) => order.future);
    when(() => repository.validatePromo(any()))
        .thenAnswer((call) => promos[call.positionalArguments.single]!.future);
  });

  Future<CheckoutBloc> basket([List<CheckoutEvent> events = const []]) async {
    final bloc = buildBloc(repository);
    addTearDown(bloc.close);
    await send(bloc, [
      const CheckoutStarted(),
      const ItemAdded('a'),
      ...events,
    ]);
    return bloc;
  }

  Future<void> answer<T>(Completer<T> completer, T value) async {
    completer.complete(value);
    await Future<void>.delayed(Duration.zero);
  }

  group('order submission', () {
    test('pressing twice sends one order', () async {
      final bloc = await basket(const [OrderSubmitted(), OrderSubmitted()]);

      expect(bloc.state.isSubmitting, isTrue);
      verify(() => repository.placeOrder(any())).called(1);

      await answer(order, Success(orderOf()));
      await send(bloc, const [OrderSubmitted()]);
      verifyNever(() => repository.placeOrder(any()));
    });

    test('nothing can change the basket while it is being sent', () async {
      final bloc = await basket(const [OrderSubmitted()]);
      final sent = bloc.state.cart;

      await send(bloc, const [
        ItemQuantityIncremented('a'),
        ItemQuantityChanged('a', 4),
        ItemRemoved('a'),
        PromoCodeSubmitted('SAVE10'),
        PromoCodeCleared(),
        CheckoutReset(),
      ]);

      expect(bloc.state.cart, sent);
      expect(bloc.state.isSubmitting, isTrue);
      verifyNever(() => repository.validatePromo(any()));
    });

    test('cannot start while a promo is being checked', () async {
      await basket(const [PromoCodeSubmitted('SAVE10'), OrderSubmitted()]);

      verifyNever(() => repository.placeOrder(any()));
    });

    test('a failed order can be retried', () async {
      final bloc = await basket(const [OrderSubmitted()]);
      await answer(order, const Failed<Order>(NetworkFailure()));
      expect(bloc.state.submissionFailure, const NetworkFailure());

      order = Completer()..complete(Success(orderOf()));
      await send(bloc, const [OrderSubmitted()]);

      expect(bloc.state.submissionStatus, SubmissionStatus.success);
      expect(bloc.state.submissionFailure, isNull);
    });
  });

  group('promo validation', () {
    test('a newer code wins even if the older answer arrives first', () async {
      final bloc = await basket(const [
        PromoCodeSubmitted('SAVE10'),
        PromoCodeSubmitted('WELCOME20'),
      ]);

      await answer(promos['SAVE10']!, const Success(save10));
      expect(bloc.state.promoStatus, PromoStatus.validating);
      expect(bloc.state.cart.promo, isNull);

      await answer(promos['WELCOME20']!, const Success(_welcome));
      expect(bloc.state.cart.promo, _welcome);
    });

    test('a late older answer cannot overwrite the newer one', () async {
      final bloc = await basket(const [
        PromoCodeSubmitted('SAVE10'),
        PromoCodeSubmitted('WELCOME20'),
      ]);

      await answer(promos['WELCOME20']!, const Success(_welcome));
      await answer(promos['SAVE10']!, const Success(save10));

      expect(bloc.state.cart.promo, _welcome);
    });

    test('an answer after the code was cleared is ignored', () async {
      final bloc = await basket(const [
        PromoCodeSubmitted('SAVE10'),
        PromoCodeCleared(),
      ]);

      await answer(promos['SAVE10']!, const Success(save10));

      expect(bloc.state.cart.promo, isNull);
      expect(bloc.state.promoStatus, PromoStatus.idle);
    });
  });

  test('asking twice for the next page fetches it once', () async {
    final page = Completer<Result<ProductPage>>();
    when(() => repository.getProducts(offset: 1, limit: 20))
        .thenAnswer((_) => page.future);

    final bloc = await basket(const [
      NextProductsRequested(),
      NextProductsRequested(),
    ]);
    await answer(
      page,
      Success(ProductPage(products: [product('b')], hasMore: false)),
    );

    expect([for (final p in bloc.state.products) p.id], ['a', 'b']);
    verify(() => repository.getProducts(offset: 1, limit: 20)).called(1);
  });
}
