/// Stable identifiers for each spendable feature. Mirrors the `key` column
/// in the `credit_spend_rates` table on the backend. Use these to pick
/// localized labels and to look up a specific rate by name.
class CreditRateKey {
  const CreditRateKey._();

  static const safeTradingBuyer = 'safe_trading_buyer';
  static const safeTradingSeller = 'safe_trading_seller';
  static const featuredListing = 'featured_listing';
  static const listingRenewal = 'listing_renewal';
  static const verifiedSellerBadge = 'verified_seller_badge';
  static const urgentBadge = 'urgent_badge';
}

class CreditSpendRateModel {
  const CreditSpendRateModel({
    required this.key,
    required this.amount,
    required this.label,
    this.description,
    this.updatedAt,
  });

  /// Stable feature identifier — see [CreditRateKey].
  final String key;

  /// Cost in credits. Always non-negative.
  final int amount;

  /// English label as configured by the admin. Use a localized override
  /// when available; fall back to this for unknown keys.
  final String label;

  /// One-line explanation, English. Optional.
  final String? description;

  final DateTime? updatedAt;

  factory CreditSpendRateModel.fromJson(Map<String, dynamic> json) {
    return CreditSpendRateModel(
      key: json['key'] as String,
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      label: json['label'] as String? ?? '',
      description: json['description'] as String?,
      updatedAt: DateTime.tryParse(
        json['updated_at']?.toString() ?? '',
      )?.toLocal(),
    );
  }
}
