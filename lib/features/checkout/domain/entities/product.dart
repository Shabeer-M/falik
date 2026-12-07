import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.unitPrice,
    required this.stock,
  });

  final String id;
  final String name;

  /// In paise.
  final int unitPrice;
  final int stock;

  @override
  List<Object?> get props => [id, name, unitPrice, stock];
}
