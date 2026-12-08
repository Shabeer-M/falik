import 'package:falik/core/result/result.dart';
import 'package:falik/core/usecase/usecase.dart';
import 'package:falik/features/checkout/domain/entities/product_page.dart';
import 'package:falik/features/checkout/domain/repositories/checkout_repository.dart';

/// Loads the page of products that starts at the given offset.
class GetProducts implements UseCase<ProductPage, int> {
  const GetProducts(this._repository);

  static const int pageSize = 20;

  final CheckoutRepository _repository;

  @override
  Future<Result<ProductPage>> call(int offset) =>
      _repository.getProducts(offset: offset, limit: pageSize);
}
