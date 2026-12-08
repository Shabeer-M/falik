import 'package:falik/features/checkout/data/models/json_field.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';

class PromoModel {
  const PromoModel({required this.code, required this.discountPercent});

  factory PromoModel.fromJson(Map<String, dynamic> json) => PromoModel(
    code: readField<String>(json, 'code'),
    discountPercent: readField<int>(json, 'discountPercent'),
  );

  final String code;
  final int discountPercent;

  Promo toEntity() => Promo(code: code, discountPercent: discountPercent);
}
