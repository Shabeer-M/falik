import 'package:falik/features/checkout/data/datasources/checkout_remote_data_source.dart';
import 'package:falik/features/checkout/data/datasources/mock_checkout_remote_data_source.dart';
import 'package:falik/features/checkout/data/repositories/checkout_repository_impl.dart';
import 'package:falik/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:falik/features/checkout/domain/rules/item_quantity_rule.dart';
import 'package:falik/features/checkout/domain/rules/max_total_items_rule.dart';
import 'package:falik/features/checkout/domain/rules/non_empty_cart_rule.dart';
import 'package:falik/features/checkout/domain/rules/non_negative_total_rule.dart';
import 'package:falik/features/checkout/domain/rules/order_validator.dart';
import 'package:falik/features/checkout/domain/rules/promo_format_rule.dart';
import 'package:falik/features/checkout/domain/usecases/get_products.dart';
import 'package:falik/features/checkout/domain/usecases/place_order.dart';
import 'package:falik/features/checkout/domain/usecases/validate_promo.dart';
import 'package:falik/features/checkout/domain/value_objects/checkout_limits.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:get_it/get_it.dart';

void initCheckoutFeature(GetIt sl) {
  sl
    // Data
    ..registerLazySingleton<CheckoutRemoteDataSource>(
      () => MockCheckoutRemoteDataSource(sl()),
    )
    ..registerLazySingleton<CheckoutRepository>(
      () => CheckoutRepositoryImpl(sl()),
    )
    // Business rules: register new ones here.
    ..registerLazySingleton<OrderValidator>(
      () => const OrderValidator([
        NonEmptyCartRule(),
        ItemQuantityRule(
          min: CheckoutLimits.minItemQuantity,
          max: CheckoutLimits.maxItemQuantity,
        ),
        MaxTotalItemsRule(max: CheckoutLimits.maxTotalItems),
        PromoFormatRule(),
        NonNegativeTotalRule(),
      ]),
    )
    // Use cases
    ..registerLazySingleton<GetProducts>(() => GetProducts(sl()))
    ..registerLazySingleton<ValidatePromo>(() => ValidatePromo(sl()))
    ..registerLazySingleton<PlaceOrder>(() => PlaceOrder(sl(), sl()));

  sl.registerFactory<CheckoutBloc>(
    () => CheckoutBloc(
      getProducts: sl(),
      validatePromo: sl(),
      placeOrder: sl(),
      orderValidator: sl(),
    ),
  );
}
