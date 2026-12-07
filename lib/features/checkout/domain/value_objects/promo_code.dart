abstract final class PromoCode {
  static final RegExp _format = RegExp(r'^[A-Z0-9]{6,10}$');

  static bool isValidFormat(String code) => _format.hasMatch(code);
}
