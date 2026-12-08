import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';

class InsufficientStockException implements Exception {
  const InsufficientStockException({
    required this.productId,
    required this.requested,
    required this.available,
  });

  final String productId;
  final int requested;
  final int available;
}

class InvalidPromoException implements Exception {
  const InvalidPromoException(this.reason);

  final PromoRejectionReason reason;
}

/// The backend refused an order that breaks one of its rules.
class InvalidOrderException implements Exception {
  const InvalidOrderException(this.violation, {this.productId});

  final ViolationType violation;
  final String? productId;
}
