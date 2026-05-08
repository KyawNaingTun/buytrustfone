/// Stable identifiers for each earning rule. Mirrors the `key` column in
/// `credit_earning_rules` on the backend. Mobile uses these to pick a
/// localized label per rule and to look up the user's earned status.
class EarningRuleKey {
  const EarningRuleKey._();

  static const signupBonus = 'signup_bonus';
  static const phoneVerified = 'phone_verified';
  static const profileCompleted = 'profile_completed';
  static const firstListing = 'first_listing';
  static const referral = 'referral';
  static const dailyLogin = 'daily_login';
}

class CreditEarningRuleModel {
  const CreditEarningRuleModel({
    required this.key,
    required this.amount,
    required this.label,
    required this.isActive,
    required this.sortOrder,
    this.description,
    this.updatedAt,
  });

  /// Stable feature identifier — see [EarningRuleKey].
  final String key;

  /// Reward amount in credits. Always non-negative.
  final int amount;

  /// English label as configured by the admin. Used as a fallback when
  /// the app build doesn't have a localized label for this key.
  final String label;

  /// One-line explanation, English. Shown verbatim if no localized
  /// description exists.
  final String? description;

  /// Inactive rules are filtered out of the UI list.
  final bool isActive;

  final int sortOrder;
  final DateTime? updatedAt;

  factory CreditEarningRuleModel.fromJson(Map<String, dynamic> json) {
    return CreditEarningRuleModel(
      key: json['key'] as String,
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      label: json['label'] as String? ?? '',
      description: json['description'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 100,
      updatedAt: DateTime.tryParse(
        json['updated_at']?.toString() ?? '',
      )?.toLocal(),
    );
  }
}

/// One row from `user_credit_earnings` — represents an already-claimed
/// earning. Pair with the rules list to render "earned ✓" status.
class UserCreditEarningModel {
  const UserCreditEarningModel({
    required this.ruleKey,
    required this.referenceId,
    required this.amount,
    required this.awardedAt,
  });

  final String ruleKey;

  /// Distinguishes repeatable rules: empty for one-shots,
  /// `YYYY-MM-DD` for daily login, the referee user id for referral payouts.
  final String referenceId;
  final int amount;
  final DateTime awardedAt;

  factory UserCreditEarningModel.fromJson(Map<String, dynamic> json) {
    return UserCreditEarningModel(
      ruleKey: json['rule_key'] as String,
      referenceId: json['reference_id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      awardedAt: DateTime.tryParse(
            json['awarded_at']?.toString() ?? '',
          )?.toLocal() ??
          DateTime.now(),
    );
  }
}

/// Result of `POST /api/credits/award/daily-login`. `awarded` is `false`
/// when the user has already claimed today's bonus.
class DailyLoginClaimResult {
  const DailyLoginClaimResult({
    required this.awarded,
    required this.amount,
    required this.date,
  });

  final bool awarded;
  final int amount;
  final String date;

  factory DailyLoginClaimResult.fromJson(Map<String, dynamic> json) {
    return DailyLoginClaimResult(
      awarded: json['awarded'] as bool? ?? false,
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      date: json['date'] as String? ?? '',
    );
  }
}
