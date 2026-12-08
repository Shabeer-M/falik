import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:falik/core/result/failures.dart';
import 'package:falik/core/result/result.dart';
import 'package:falik/core/usecase/usecase.dart';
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
  }

  final GetProducts _getProducts;
  final ValidatePromo _validatePromo;
  final PlaceOrder _placeOrder;
  final OrderValidator _orderValidator;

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

    final result = await _getProducts(const NoParams());
    if (emit.isDone) return;

    emit(switch (result) {
      Success(:final data) => state.copyWith(
        products: data,
        catalogStatus: CatalogStatus.ready,
      ),
      Failed(:final failure) => state.copyWith(
        catalogStatus: CatalogStatus.failure,
        catalogFailure: failure,
      ),
    });
  }

  void _onItemAdded(ItemAdded event, Emitter<CheckoutState> emit) {
    if (state.isSubmitting || state.isInCart(event.productId)) return;
    if (!state.canIncrementTotal) return;

    for (final product in state.products) {
      if (product.id != event.productId) continue;
      final item = CartItem(
        product: product,
        quantity: CheckoutLimits.minItemQuantity,
      );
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
      ),
    );
  }

  void _setQuantity(
    String productId,
    int quantity,
    Emitter<CheckoutState> emit,
  ) {
    if (state.isSubmitting || !state.isInCart(productId)) return;
    final newTotal =
        state.cart.totalQuantity - state.quantityOf(productId) + quantity;
    if (quantity < CheckoutLimits.minItemQuantity ||
        quantity > CheckoutLimits.maxItemQuantity ||
        newTotal > CheckoutLimits.maxTotalItems) {
      return;
    }

    final items = [
      for (final item in state.cart.items)
        item.product.id == productId ? item.copyWith(quantity: quantity) : item,
    ];
    _emitCart(state.cart.copyWith(items: items), emit);
  }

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
      ),
    );
  }
}
