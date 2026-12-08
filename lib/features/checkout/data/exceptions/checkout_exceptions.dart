import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';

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
