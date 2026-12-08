import 'package:falik/features/checkout/domain/usecases/get_products.dart';
import 'package:falik/features/checkout/domain/usecases/place_order.dart';
import 'package:falik/features/checkout/domain/usecases/validate_promo.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';

import 'fixtures.dart';

CheckoutBloc buildBloc(MockCheckoutRepository repository) => CheckoutBloc(
  getProducts: GetProducts(repository),
  validatePromo: ValidatePromo(repository),
  placeOrder: PlaceOrder(repository, validator),
  orderValidator: validator,
);

/// Sends events one at a time, letting each be handled.
Future<void> send(CheckoutBloc bloc, List<CheckoutEvent> events) async {
  for (final event in events) {
    bloc.add(event);
    await Future<void>.delayed(Duration.zero);
  }
}
