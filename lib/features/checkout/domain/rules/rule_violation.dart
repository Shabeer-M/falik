import 'package:equatable/equatable.dart';

enum ViolationType {
  emptyCart,
  quantityOutOfRange,
  totalItemsExceeded,
  invalidPromoFormat,
  negativeTotal,

  /// Only the backend can know this.
  unknownProduct,
}

class RuleViolation extends Equatable {
  const RuleViolation(this.type, {this.productId});

  final ViolationType type;

  final String? productId;

  @override
  List<Object?> get props => [type, productId];
}
