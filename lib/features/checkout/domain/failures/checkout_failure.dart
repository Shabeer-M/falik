import 'package:falik/core/result/failures.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';

sealed class CheckoutFailure extends Failure {
  const CheckoutFailure();
}

final class InsufficientStockFailure extends CheckoutFailure {
  const InsufficientStockFailure({
    required this.productId,
    required this.requested,
    required this.available,
  });

  final String productId;
  final int requested;
  final int available;

  @override
  List<Object?> get props => [productId, requested, available];
}

enum PromoRejectionReason { invalid, expired }

final class InvalidPromoFailure extends CheckoutFailure {
  const InvalidPromoFailure(this.reason);

  final PromoRejectionReason reason;

  @override
  List<Object?> get props => [reason];
}

final class ValidationFailure extends CheckoutFailure {
  const ValidationFailure(this.violations);

  final List<RuleViolation> violations;

  @override
  List<Object?> get props => [violations];
}
