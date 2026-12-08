import 'dart:async';

import 'package:falik/core/result/exceptions.dart';
import 'package:falik/core/result/failures.dart';
import 'package:falik/core/result/result.dart';
import 'package:falik/features/checkout/data/datasources/checkout_remote_data_source.dart';
import 'package:falik/features/checkout/data/exceptions/checkout_exceptions.dart';
import 'package:falik/features/checkout/data/models/json_field.dart';
import 'package:falik/features/checkout/data/models/order_request_model.dart';
import 'package:falik/features/checkout/data/models/order_response_model.dart';
import 'package:falik/features/checkout/data/models/product_model.dart';
import 'package:falik/features/checkout/data/models/promo_model.dart';
import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/entities/order.dart';
import 'package:falik/features/checkout/domain/entities/product_page.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';

class CheckoutRepositoryImpl implements CheckoutRepository {
  const CheckoutRepositoryImpl(this._dataSource);

  static const Duration _timeout = Duration(seconds: 5);

  final CheckoutRemoteDataSource _dataSource;

  @override
  Future<Result<ProductPage>> getProducts({
    required int offset,
    required int limit,
  }) => _guard(() async {
    final json = await _dataSource
        .fetchProducts(offset: offset, limit: limit)
        .timeout(_timeout);
    return ProductPage(
      products: [
        for (final item in readField<List<dynamic>>(json, 'items'))
          ProductModel.fromJson(item as Map<String, dynamic>).toEntity(),
      ],
      hasMore: readField<bool>(json, 'has_more'),
    );
  });

  @override
  Future<Result<Promo>> validatePromo(String code) => _guard(() async {
    final json = await _dataSource.validatePromo(code).timeout(_timeout);
    return PromoModel.fromJson(json).toEntity();
  });

  @override
  Future<Result<Order>> placeOrder(Cart cart) => _guard(() async {
    final request = OrderRequestModel.fromCart(cart).toJson();
    final json = await _dataSource.placeOrder(request).timeout(_timeout);
    return OrderResponseModel.fromJson(json).toEntity();
  });

  /// The single place where exceptions become failures. Nothing escapes.
  Future<Result<T>> _guard<T>(Future<T> Function() request) async {
    try {
      return Success(await request());
    } on InsufficientStockException catch (e) {
      return Failed(
        InsufficientStockFailure(
          productId: e.productId,
          requested: e.requested,
          available: e.available,
        ),
      );
    } on InvalidOrderException catch (e) {
      return Failed(
        ValidationFailure([RuleViolation(e.violation, productId: e.productId)]),
      );
    } on InvalidPromoException catch (e) {
      return Failed(InvalidPromoFailure(e.reason));
    } on NetworkException {
      return const Failed(NetworkFailure());
    } on TimeoutException {
      return const Failed(NetworkFailure());
    } on ServerException catch (e) {
      return Failed(ServerFailure(statusCode: e.statusCode));
    } catch (_) {
      // FormatException and anything unforeseen, including Errors.
      return const Failed(UnexpectedFailure());
    }
  }
}
