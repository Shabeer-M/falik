import 'package:falik/core/result/result.dart';
import 'package:falik/features/checkout/domain/entities/product_page.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/value_objects/quantity_limit.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/mappers/checkout_message_mapper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/bloc_harness.dart';
import '../../helpers/fixtures.dart';

void main() {
  late MockCheckoutRepository repository;

  setUpAll(() => registerFallbackValue(cartOf([])));

  setUp(() {
    repository = MockCheckoutRepository();
    when(() => repository.getProducts(offset: 0, limit: 20)).thenAnswer(
      (_) async => Success(
        ProductPage(
          products: [product('a', stock: 5), product('b', stock: 5)],
          hasMore: false,
        ),
      ),
    );
  });

  /// Orders 3 of "a" and 2 of "b"; the backend says only [available] of "a".
  Future<CheckoutBloc> rejected(int available) async {
    when(() => repository.placeOrder(any())).thenAnswer(
      (_) async => Failed(
        InsufficientStockFailure(
          productId: 'a',
          requested: 3,
          available: available,
        ),
      ),
    );
    final bloc = buildBloc(repository);
    addTearDown(bloc.close);
    await send(bloc, const [
      CheckoutStarted(),
      ItemAdded('a'),
      ItemQuantityChanged('a', 3),
      ItemAdded('b'),
      ItemQuantityChanged('b', 2),
      OrderSubmitted(),
    ]);
    return bloc;
  }

  test('lowers the basket line and the product to what is left', () async {
    final bloc = await rejected(2);
    final state = bloc.state;

    expect(state.quantityOf('a'), 2);
    expect(state.products.first.stock, 2);
    expect(state.cart.items.first.product.stock, 2);
    expect(state.limitFor(state.products.first), QuantityLimitReason.stock);
    expect(state.submissionStatus, SubmissionStatus.failure);
    expect(
      state.stockAdjustment!.toMessage(),
      'Only 2 left of Product a. We reduced your quantity from 3 to 2.',
    );
  });

  test('removes only the sold-out product', () async {
    final bloc = await rejected(0);
    final state = bloc.state;

    expect(state.isInCart('a'), isFalse);
    expect(state.products.first.stock, 0);
    expect(state.quantityOf('b'), 2);
    expect(state.products.last.stock, 5);
    expect(state.stockAdjustment!.toMessage(), contains('was removed'));

    await send(bloc, const [ItemAdded('a')]);
    expect(bloc.state.isInCart('a'), isFalse);
  });

  test('leaves other basket lines and totals consistent', () async {
    final bloc = await rejected(1);

    expect(bloc.state.cart.totalQuantity, 3);
    expect(bloc.state.cart.subtotalMinor, 3000);
    expect(bloc.state.canPlaceOrder, isTrue);
  });

  test('the notice survives unrelated changes', () async {
    final bloc = await rejected(2);
    final notice = bloc.state.stockAdjustment;
    when(() => repository.validatePromo('SAVE10'))
        .thenAnswer((_) async => const Success(save10));

    await send(bloc, const [
      PromoCodeSubmitted('SAVE10'),
      ItemQuantityDecremented('b'),
      ItemRemoved('b'),
    ]);

    expect(bloc.state.stockAdjustment, notice);
  });

  test('the notice goes when dismissed or its product is removed', () async {
    final dismissed = await rejected(2);
    await send(dismissed, const [StockNoticeDismissed()]);
    expect(dismissed.state.stockAdjustment, isNull);

    final removed = await rejected(2);
    await send(removed, const [ItemRemoved('a')]);
    expect(removed.state.stockAdjustment, isNull);
  });
}
