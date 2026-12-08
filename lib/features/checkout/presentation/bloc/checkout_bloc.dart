import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:falik/core/result/failures.dart';
import 'package:falik/core/result/result.dart';
import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/entities/cart_item.dart';
import 'package:falik/features/checkout/domain/entities/order.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/rules/order_validator.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';
import 'package:falik/features/checkout/domain/usecases/get_products.dart';
import 'package:falik/features/checkout/domain/usecases/place_order.dart';
import 'package:falik/features/checkout/domain/usecases/validate_promo.dart';
import 'package:falik/features/checkout/domain/value_objects/checkout_limits.dart';
import 'package:falik/features/checkout/domain/value_objects/quantity_limit.dart';

part 'checkout_event.dart';
part 'checkout_state.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc({
    required this._getProducts,
    required this._validatePromo,
    required this._placeOrder,
    required this._orderValidator,
  }) : super(
         CheckoutState.initial(
           violations: _orderValidator.validate(Cart(items: const [])),
         ),
       ) {
    on<CheckoutStarted>(_onCheckoutStarted);
    on<NextProductsRequested>(
      _onNextProductsRequested,
      transformer: droppable(),
    );
    on<ItemAdded>(_onItemAdded);
    on<ItemQuantityIncremented>(_onItemQuantityIncremented);
    on<ItemQuantityDecremented>(_onItemQuantityDecremented);
    on<ItemQuantityChanged>(_onItemQuantityChanged);
    on<ItemRemoved>(_onItemRemoved);
    on<PromoCodeSubmitted>(_onPromoCodeSubmitted, transformer: restartable());
    on<PromoCodeCleared>(_onPromoCodeCleared);
    on<OrderSubmitted>(_onOrderSubmitted, transformer: droppable());
    on<FailureDismissed>(_onFailureDismissed);
    on<CheckoutReset>(_onCheckoutReset);
    on<QuantityNoticeConsumed>(_onQuantityNoticeConsumed);
  }

  final GetProducts _getProducts;
  final ValidatePromo _validatePromo;
  final PlaceOrder _placeOrder;
  final OrderValidator _orderValidator;

  /// Only ever increases, so two identical notices are still different.
  int _lastNoticeId = 0;

  Future<void> _onCheckoutStarted(
    CheckoutStarted event,
    Emitter<CheckoutState> emit,
  ) async {
    if (state.catalogStatus == CatalogStatus.loading) return;
    emit(
      state.copyWith(
        catalogStatus: CatalogStatus.loading,
        clearCatalogFailure: true,
      ),
    );

    final result = await _getProducts(0);
    if (emit.isDone) return;

    emit(switch (result) {
      Success(:final data) => state.copyWith(
        products: data.products,
        hasMoreProducts: data.hasMore,
        catalogStatus: CatalogStatus.ready,
      ),
      Failed(:final failure) => state.copyWith(
        catalogStatus: CatalogStatus.failure,
        catalogFailure: failure,
      ),
    });
  }

  Future<void> _onNextProductsRequested(
    NextProductsRequested event,
    Emitter<CheckoutState> emit,
  ) async {
    if (state.catalogStatus != CatalogStatus.ready || !state.hasMoreProducts) {
      return;
    }
    emit(state.copyWith(pageStatus: PageStatus.loading));

    final result = await _getProducts(state.products.length);
    if (emit.isDone) return;

    emit(switch (result) {
      Success(:final data) => state.copyWith(
        products: [...state.products, ...data.products],
        hasMoreProducts: data.hasMore,
        pageStatus: PageStatus.idle,
      ),
      Failed() => state.copyWith(pageStatus: PageStatus.failure),
    });
  }

  void _onItemAdded(ItemAdded event, Emitter<CheckoutState> emit) {
    if (state.isSubmitting || state.isInCart(event.productId)) return;

    for (final product in state.products) {
      if (product.id != event.productId) continue;
      const quantity = CheckoutLimits.minItemQuantity;
      final blocked = QuantityGuard.check(state.cart, product, quantity);
      if (blocked != null) return _emitNotice(blocked, product.id, emit);

      final item = CartItem(product: product, quantity: quantity);
      _emitCart(state.cart.copyWith(items: [...state.cart.items, item]), emit);
      return;
    }
  }

  void _onItemQuantityIncremented(
    ItemQuantityIncremented event,
    Emitter<CheckoutState> emit,
  ) => _setQuantity(
    event.productId,
    state.quantityOf(event.productId) + 1,
    emit,
  );

  void _onItemQuantityDecremented(
    ItemQuantityDecremented event,
    Emitter<CheckoutState> emit,
  ) => _setQuantity(
    event.productId,
    state.quantityOf(event.productId) - 1,
    emit,
  );

  void _onItemQuantityChanged(
    ItemQuantityChanged event,
    Emitter<CheckoutState> emit,
  ) => _setQuantity(event.productId, event.quantity, emit);

  void _onItemRemoved(ItemRemoved event, Emitter<CheckoutState> emit) {
    if (state.isSubmitting || !state.isInCart(event.productId)) return;

    final items = [
      for (final item in state.cart.items)
        if (item.product.id != event.productId) item,
    ];
    _emitCart(state.cart.copyWith(items: items), emit);
  }

  Future<void> _onPromoCodeSubmitted(
    PromoCodeSubmitted event,
    Emitter<CheckoutState> emit,
  ) async {
    if (state.isSubmitting) return;
    emit(
      state.copyWith(
        promoStatus: PromoStatus.validating,
        clearPromoFailure: true,
      ),
    );

    final result = await _validatePromo(event.code);
    if (emit.isDone || state.promoStatus != PromoStatus.validating) return;

    _emitPromoResult(result, emit);
  }

  void _emitPromoResult(Result<Promo> result, Emitter<CheckoutState> emit) {
    switch (result) {
      case Success(:final data):
        _emitCart(
          state.cart.copyWith(promo: data),
          emit,
          from: state.copyWith(promoStatus: PromoStatus.applied),
        );
      case Failed(:final failure):
        _emitCart(
          state.cart.copyWith(clearPromo: true),
          emit,
          from: state.copyWith(
            promoStatus: PromoStatus.rejected,
            promoFailure: failure,
          ),
        );
    }
  }

  void _onPromoCodeCleared(
    PromoCodeCleared event,
    Emitter<CheckoutState> emit,
  ) {
    if (state.isSubmitting) return;
    _emitCart(
      state.cart.copyWith(clearPromo: true),
      emit,
      from: state.copyWith(
        promoStatus: PromoStatus.idle,
        clearPromoFailure: true,
      ),
    );
  }

  Future<void> _onOrderSubmitted(
    OrderSubmitted event,
    Emitter<CheckoutState> emit,
  ) async {
    // A placed order stays in the cart until reset; never send it twice.
    final isPlaced = state.submissionStatus == SubmissionStatus.success;
    if (!state.canPlaceOrder || isPlaced) return;

    emit(
      state.copyWith(
        submissionStatus: SubmissionStatus.submitting,
        clearSubmissionFailure: true,
      ),
    );

    final result = await _placeOrder(state.cart);
    if (emit.isDone) return;

    emit(switch (result) {
      Success(:final data) => state.copyWith(
        submissionStatus: SubmissionStatus.success,
        placedOrder: data,
      ),
      Failed(:final failure) => state.copyWith(
        submissionStatus: SubmissionStatus.failure,
        submissionFailure: failure,
        violations: failure is ValidationFailure ? failure.violations : null,
      ),
    });
  }

  void _onFailureDismissed(
    FailureDismissed event,
    Emitter<CheckoutState> emit,
  ) {
    emit(
      state.copyWith(
        submissionStatus: state.submissionStatus == SubmissionStatus.failure
            ? SubmissionStatus.idle
            : null,
        promoStatus: state.promoStatus == PromoStatus.rejected
            ? PromoStatus.idle
            : null,
        clearSubmissionFailure: true,
        clearPromoFailure: true,
      ),
    );
  }

  void _onCheckoutReset(CheckoutReset event, Emitter<CheckoutState> emit) {
    if (state.isSubmitting) return;
    final empty = CheckoutState.initial(
      violations: _orderValidator.validate(Cart(items: const [])),
    );
    emit(
      empty.copyWith(
        products: state.products,
        catalogStatus: state.catalogStatus,
        catalogFailure: state.catalogFailure,
        hasMoreProducts: state.hasMoreProducts,
        pageStatus: state.pageStatus,
      ),
    );
  }

  /// Applies a quantity if [QuantityGuard] allows it, otherwise says why not.
  /// Below the minimum is ignored: removing an item is a separate action.
  void _setQuantity(
    String productId,
    int quantity,
    Emitter<CheckoutState> emit,
  ) {
    if (state.isSubmitting || quantity < CheckoutLimits.minItemQuantity) return;
    final current = state.cart.items
        .where((item) => item.product.id == productId)
        .firstOrNull;
    if (current == null) return;

    final blocked = QuantityGuard.check(state.cart, current.product, quantity);
    if (blocked != null) return _emitNotice(blocked, productId, emit);

    final items = [
      for (final item in state.cart.items)
        item.product.id == productId ? item.copyWith(quantity: quantity) : item,
    ];
    _emitCart(state.cart.copyWith(items: items), emit);
  }

  void _emitNotice(
    QuantityLimitReason reason,
    String productId,
    Emitter<CheckoutState> emit,
  ) {
    final notice = QuantityNotice(
      reason: reason,
      productId: productId,
      id: ++_lastNoticeId,
    );
    emit(state.copyWith(quantityNotice: notice));
  }

  void _onQuantityNoticeConsumed(
    QuantityNoticeConsumed event,
    Emitter<CheckoutState> emit,
  ) => emit(state.copyWith(clearQuantityNotice: true));

  void _emitCart(
    Cart cart,
    Emitter<CheckoutState> emit, {
    CheckoutState? from,
  }) {
    emit(
      (from ?? state).copyWith(
        cart: cart,
        violations: _orderValidator.validate(cart),
        submissionStatus: SubmissionStatus.idle,
        clearSubmissionFailure: true,
        clearPlacedOrder: true,
        clearQuantityNotice: true,
      ),
    );
  }
}
