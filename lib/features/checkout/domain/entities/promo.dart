import 'package:equatable/equatable.dart';

class Promo extends Equatable {
  const Promo({required this.code, required this.discountPercent});

  final String code;
  final int discountPercent;

  @override
  List<Object?> get props => [code, discountPercent];
}
