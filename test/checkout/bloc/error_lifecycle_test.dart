import 'package:falik/core/result/failures.dart';
import 'package:falik/core/result/result.dart';
import 'package:falik/features/checkout/domain/entities/product_page.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/bloc_harness.dart';
import '../../helpers/fixtures.dart';

const _expired = InvalidPromoFailure(PromoRejectionReason.expired);

void main() {
  late MockCheckoutRepository repository;

  setUpAll(() => registerFallbackValue(cartOf([])));

  setUp(() {
    repository = MockCheckoutRepository();
    when(() => repository.getProducts(offset: 0, limit: 20)).thenAnswer(
      (_) async => Success(
        ProductPage(products: [product('a'), product('b')], hasMore: false),
      ),
    );
    when(() => repository.validatePromo('SAVE10'))
        .thenAnswer((_) async => const Success(save10));
    when(() => repository.validatePromo('NOPE123')).thenAnswer(
      (_) async =>
          const Failed(InvalidPromoFailure(PromoRejectionReason.invalid)),
    );
  });

  Future<CheckoutBloc> failedOrder(
    Failure failure, [
    List<CheckoutEvent> before = const [],
  ]) async {
    when(() => repository.placeOrder(any()))
        .thenAnswer((_) async => Failed(failure));
    final bloc = buildBloc(repository);
    addTearDown(bloc.close);
    await send(bloc, [
      const CheckoutStarted(),
      const ItemAdded('a'),
      ...before,
      const OrderSubmitted(),
    ]);
    return bloc;
  }

  test('a network error survives basket and promo changes', () async {
    final bloc = await failedOrder(const NetworkFailure());

    await send(bloc, const [
      ItemQuantityIncremented('a'),
      ItemAdded('b'),
      PromoCodeSubmitted('SAVE10'),
      PromoCodeCleared(),
    ]);

    expect(bloc.state.submissionFailure, const NetworkFailure());
    expect(bloc.state.submissionStatus, SubmissionStatus.failure);
  });

  test('editing a rejected promo clears only the promo error', () async {
    final bloc = await failedOrder(const NetworkFailure(), const [
      PromoCodeSubmitted('NOPE123'),
    ]);

    await send(bloc, const [PromoErrorDismissed()]);

    expect(bloc.state.promoFailure, isNull);
    expect(bloc.state.promoStatus, PromoStatus.idle);
    expect(bloc.state.submissionFailure, const NetworkFailure());
  });

  test('an order error goes once the basket is empty', () async {
    final bloc = await failedOrder(const ServerFailure());

    await send(bloc, const [ItemRemoved('a')]);

    expect(bloc.state.submissionFailure, isNull);
  });

  test('a code that expires before ordering stops discounting', () async {
    final bloc = await failedOrder(_expired, const [
      PromoCodeSubmitted('SAVE10'),
    ]);
    final state = bloc.state;

    expect(state.cart.promo, isNull);
    expect(state.cart.discountMinor, 0);
    expect(state.promoStatus, PromoStatus.rejected);
    expect(state.promoFailure, _expired);
    expect(state.submissionFailure, _expired);

    await send(bloc, const [ItemQuantityIncremented('a')]);
    expect(bloc.state.submissionFailure, _expired);
    await send(bloc, const [PromoCodeSubmitted('SAVE10')]);
    expect(bloc.state.submissionFailure, isNull);
  });

  test('a rejected new code removes the one already applied', () async {
    final bloc = await failedOrder(const NetworkFailure(), const [
      PromoCodeSubmitted('SAVE10'),
    ]);

    await send(bloc, const [PromoCodeSubmitted('NOPE123')]);

    expect(bloc.state.cart.promo, isNull);
    expect(bloc.state.promoStatus, PromoStatus.rejected);
  });

  test('unchanged lists keep their identity', () async {
    final bloc = await failedOrder(const NetworkFailure());
    final state = bloc.state;

    expect(identical(state.copyWith().products, state.products), isTrue);
    await send(bloc, const [ItemQuantityIncremented('a')]);
    expect(identical(bloc.state.products, state.products), isTrue);
    expect(() => bloc.state.products.clear(), throwsUnsupportedError);
  });
}
