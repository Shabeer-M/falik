part of 'checkout_bloc.dart';

sealed class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

final class CheckoutStarted extends CheckoutEvent {
  const CheckoutStarted();
}

/// The user is near the end of the loaded products.
final class NextProductsRequested extends CheckoutEvent {
  const NextProductsRequested();
}

sealed class ItemEvent extends CheckoutEvent {
  const ItemEvent(this.productId);

  final String productId;

  @override
  List<Object?> get props => [productId];
}

final class ItemAdded extends ItemEvent {
  const ItemAdded(super.productId);
}

final class ItemQuantityIncremented extends ItemEvent {
  const ItemQuantityIncremented(super.productId);
}

final class ItemQuantityDecremented extends ItemEvent {
  const ItemQuantityDecremented(super.productId);
}

/// Sets an exact quantity, e.g. to match the available stock.
final class ItemQuantityChanged extends ItemEvent {
  const ItemQuantityChanged(super.productId, this.quantity);

  final int quantity;

  @override
  List<Object?> get props => [productId, quantity];
}

final class ItemRemoved extends ItemEvent {
  const ItemRemoved(super.productId);
}

final class PromoCodeSubmitted extends CheckoutEvent {
  const PromoCodeSubmitted(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

final class PromoCodeCleared extends CheckoutEvent {
  const PromoCodeCleared();
}

final class OrderSubmitted extends CheckoutEvent {
  const OrderSubmitted();
}

/// The user is editing a rejected promo code.
final class PromoErrorDismissed extends CheckoutEvent {
  const PromoErrorDismissed();
}

final class CheckoutReset extends CheckoutEvent {
  const CheckoutReset();
}

/// The user has read the [StockAdjustment].
final class StockNoticeDismissed extends CheckoutEvent {
  const StockNoticeDismissed();
}

/// The UI has shown the current [QuantityNotice].
final class QuantityNoticeConsumed extends CheckoutEvent {
  const QuantityNoticeConsumed();
}
