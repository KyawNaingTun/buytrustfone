class CreditWalletModel {
  const CreditWalletModel({
    required this.id,
    required this.userId,
    required this.balance,
    required this.updatedAt,
  });

  final String? id;
  final String userId;
  final int balance;
  final DateTime? updatedAt;

  factory CreditWalletModel.fromJson(Map<String, dynamic> json) {
    return CreditWalletModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      balance: (json['balance'] as num?)?.toInt() ?? 0,
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  /// An empty wallet for users who haven't purchased any credits yet.
  factory CreditWalletModel.empty(String userId) {
    return CreditWalletModel(
      id: null,
      userId: userId,
      balance: 0,
      updatedAt: null,
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}
