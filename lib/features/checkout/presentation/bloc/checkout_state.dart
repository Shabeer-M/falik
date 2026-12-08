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

final class CheckoutState extends Equatable {
  CheckoutState._({
    required List<Product> products,
    required this.cart,
    required List<RuleViolation> violations,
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
  }) : products = List.unmodifiable(products),
       violations = List.unmodifiable(violations);

  /// Pass the validator's verdict on an empty cart as [violations].
  CheckoutState.initial({List<RuleViolation> violations = const []})
    : this._(
        products: const [],
        cart: Cart(items: const []),
        violations: violations,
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

  /// The product the backend rejected for low stock, if any.
  String? get stockErrorProductId => switch (submissionFailure) {
    InsufficientStockFailure(:final productId) => productId,
    _ => null,
  };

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
    bool clearCatalogFailure = false,
    bool clearPromoFailure = false,
    bool clearSubmissionFailure = false,
    bool clearPlacedOrder = false,
    bool clearQuantityNotice = false,
  }) {
    return CheckoutState._(
      products: products ?? this.products,
      cart: cart ?? this.cart,
      violations: violations ?? this.violations,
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
  ];
}
