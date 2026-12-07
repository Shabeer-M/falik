import 'package:falik/core/result/result.dart';
import 'package:falik/core/usecase/usecase.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';
import 'package:falik/features/checkout/domain/repositories/checkout_repository.dart';

class GetProducts implements UseCase<List<Product>, NoParams> {
  const GetProducts(this._repository);

  final CheckoutRepository _repository;

  @override
  Future<Result<List<Product>>> call(NoParams params) =>
      _repository.getProducts();
}
