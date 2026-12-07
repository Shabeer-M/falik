/// Dummy promo codes for the UI demo. Real validation comes later.
enum PromoStatus { none, applied, invalid, expired }

const Map<String, int> _validCodes = {'SAVE10': 10, 'WELCOME20': 20};

PromoStatus lookUpPromo(String code) {
  if (_validCodes.containsKey(code)) return PromoStatus.applied;
  if (code == 'EXPIRED') return PromoStatus.expired;
  return PromoStatus.invalid;
}

int promoPercent(String? code) => _validCodes[code] ?? 0;
