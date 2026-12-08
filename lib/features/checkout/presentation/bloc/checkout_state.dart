part of 'checkout_bloc.dart';

enum CatalogStatus { initial, loading, ready, failure }

/// Loading of the pages after the first.
enum PageStatus { idle, loading, failure }

enum PromoStatus { idle, validating, applied, rejected }

enum SubmissionStatus { idle, submitting, success, failure }

/// A one-off explanation for an increase that was refused.
final class QuantityNotice extends Equatable {
  const QuantityNotice({
    required this.reason,
    required this.productId,
    required this.id,
  });

  final QuantityLimitReason reason;
  final String productId;

  /// Distinguishes repeated taps that are otherwise identical.
  final int id;

  @override
  List<Object?> get props => [reason, productId, id];
}

/// What the app changed after the backend reported less stock than the basket
/// asked for. Kept apart from the order error, so unrelated actions cannot
/// erase it.
final class StockAdjustment extends Equatable {
  const StockAdjustment({
    required this.productId,
    required this.productName,
    required this.previousQuantity,
    required this.available,
  });

  final String productId;
  final String productName;
  final int previousQuantity;

  /// Zero means the product was removed from the basket.
  final int available;

  @override
  List<Object?> get props => [
    productId,
    productName,
    previousQuantity,
    available,
  ];
}

final class CheckoutState extends Equatable {
  const CheckoutState._({
    required this.products,
    required this.cart,
    required this.violations,
    required this.catalogStatus,
    required this.promoStatus,
    required this.submissionStatus,
    required this.hasMoreProducts,
    required this.pageStatus,
    this.catalogFailure,
    this.promoFailure,
    this.submissionFailure,
    this.placedOrder,
    this.quantityNotice,
    this.stockAdjustment,
  });

  /// Pass the validator's verdict on an empty cart as [violations].
  CheckoutState.initial({List<RuleViolation> violations = const []})
    : this._(
        products: const [],
        cart: Cart(items: const []),
        violations: List.unmodifiable(violations),
        catalogStatus: CatalogStatus.initial,
        promoStatus: PromoStatus.idle,
        submissionStatus: SubmissionStatus.idle,
        hasMoreProducts: false,
        pageStatus: PageStatus.idle,
      );

  final List<Product> products;
  final Cart cart;
  final List<RuleViolation> violations;
  final CatalogStatus catalogStatus;
  final bool hasMoreProducts;
  final PageStatus pageStatus;
  final PromoStatus promoStatus;
  final SubmissionStatus submissionStatus;
  final Failure? catalogFailure;
  final Failure? promoFailure;
  final Failure? submissionFailure;
  final Order? placedOrder;
  final QuantityNotice? quantityNotice;
  final StockAdjustment? stockAdjustment;

  bool get isSubmitting => submissionStatus == SubmissionStatus.submitting;

  bool get canPlaceOrder =>
      violations.isEmpty &&
      !isSubmitting &&
      promoStatus != PromoStatus.validating;

  bool get canIncrementTotal =>
      cart.totalQuantity < CheckoutLimits.maxTotalItems;

  /// What would stop one more of [product], or null if it can be added.
  QuantityLimitReason? limitFor(Product product) =>
      QuantityGuard.check(cart, product, quantityOf(product.id) + 1);

  int quantityOf(String productId) => cart.items
      .where((item) => item.product.id == productId)
      .fold(0, (sum, item) => sum + item.quantity);

  bool isInCart(String productId) =>
      cart.items.any((item) => item.product.id == productId);

  /// A null argument keeps the current value, so nullable fields are cleared
  /// with explicit `clear...` flags, matching `Cart.copyWith`.
  CheckoutState copyWith({
    List<Product>? products,
    Cart? cart,
    List<RuleViolation>? violations,
    CatalogStatus? catalogStatus,
    PromoStatus? promoStatus,
    SubmissionStatus? submissionStatus,
    bool? hasMoreProducts,
    PageStatus? pageStatus,
    Failure? catalogFailure,
    Failure? promoFailure,
    Failure? submissionFailure,
    Order? placedOrder,
    QuantityNotice? quantityNotice,
    StockAdjustment? stockAdjustment,
    bool clearCatalogFailure = false,
    bool clearPromoFailure = false,
    bool clearSubmissionFailure = false,
    bool clearPlacedOrder = false,
    bool clearQuantityNotice = false,
    bool clearStockAdjustment = false,
  }) {
    return CheckoutState._(
      // Copied only when replaced: the UI compares these lists by identity.
      products: products == null ? this.products : List.unmodifiable(products),
      cart: cart ?? this.cart,
      violations: violations == null
          ? this.violations
          : List.unmodifiable(violations),
      catalogStatus: catalogStatus ?? this.catalogStatus,
      promoStatus: promoStatus ?? this.promoStatus,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      hasMoreProducts: hasMoreProducts ?? this.hasMoreProducts,
      pageStatus: pageStatus ?? this.pageStatus,
      catalogFailure: clearCatalogFailure
          ? null
          : catalogFailure ?? this.catalogFailure,
      promoFailure: clearPromoFailure
          ? null
          : promoFailure ?? this.promoFailure,
      submissionFailure: clearSubmissionFailure
          ? null
          : submissionFailure ?? this.submissionFailure,
      placedOrder: clearPlacedOrder ? null : placedOrder ?? this.placedOrder,
      quantityNotice: clearQuantityNotice
          ? null
          : quantityNotice ?? this.quantityNotice,
      stockAdjustment: clearStockAdjustment
          ? null
          : stockAdjustment ?? this.stockAdjustment,
    );
  }

  @override
  List<Object?> get props => [
    products,
    cart,
    violations,
    catalogStatus,
    promoStatus,
    submissionStatus,
    hasMoreProducts,
    pageStatus,
    catalogFailure,
    promoFailure,
    submissionFailure,
    placedOrder,
    quantityNotice,
    stockAdjustment,
  ];
}
