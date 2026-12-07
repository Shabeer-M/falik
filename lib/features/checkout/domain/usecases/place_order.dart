import 'package:falik/core/result/result.dart';
import 'package:falik/core/usecase/usecase.dart';
import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/entities/order.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:falik/features/checkout/domain/rules/order_validator.dart';

class PlaceOrder implements UseCase<Order, Cart> {
  const PlaceOrder(this._repository, this._validator);

  final CheckoutRepository _repository;
  final OrderValidator _validator;

  @override
  Future<Result<Order>> call(Cart cart) async {
    final violations = _validator.validate(cart);
    if (violations.isNotEmpty) {
      return Failed(ValidationFailure(violations));
    }
    return _repository.placeOrder(cart);
  }
}
