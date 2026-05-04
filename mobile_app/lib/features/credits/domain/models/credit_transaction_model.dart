enum CreditTransactionType {
  purchase('purchase'),
  spend('spend'),
  refund('refund'),
  bonus('bonus'),
  adjustment('adjustment');

  const CreditTransactionType(this.value);

  final String value;

  static CreditTransactionType fromValue(String value) {
    return CreditTransactionType.values.firstWhere(
      (t) => t.value == value,
      orElse: () => CreditTransactionType.adjustment,
    );
  }
}

class CreditTransactionModel {
  const CreditTransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.balanceAfter,
    required this.description,
    required this.createdAt,
    this.referenceId,
    this.referenceType,
  });

  final String id;
  final CreditTransactionType type;

  /// Positive when credits flow into the wallet, negative when spent.
  final int amount;
  final int balanceAfter;
  final String description;
  final String? referenceId;
  final String? referenceType;
  final DateTime createdAt;

  bool get isCredit => amount > 0;
  bool get isDebit => amount < 0;

  factory CreditTransactionModel.fromJson(Map<String, dynamic> json) {
    return CreditTransactionModel(
      id: json['id'] as String,
      type: CreditTransactionType.fromValue(
        json['type'] as String? ?? 'adjustment',
      ),
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      balanceAfter: (json['balance_after'] as num?)?.toInt() ?? 0,
      description: json['description'] as String? ?? '',
      referenceId: json['reference_id'] as String?,
      referenceType: json['reference_type'] as String?,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '')
              ?.toLocal() ??
          DateTime.now(),
    );
  }
}
