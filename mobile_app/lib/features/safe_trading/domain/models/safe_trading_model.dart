/// Represents the lifecycle status of a safe-trading request, mirroring the
/// `status` column on `public.safe_trading_requests` and the values in
/// `api_app/src/features/safe-trading/safe-trading.schema.ts`.
enum SafeTradingStatus {
  pending('pending'),
  accepted('accepted'),
  rejected('rejected'),
  paymentVerified('payment_verified'),
  deliveryVerified('delivery_verified'),
  completed('completed'),
  disputed('disputed');

  const SafeTradingStatus(this.value);

  final String value;

  static SafeTradingStatus fromValue(String value) {
    return SafeTradingStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => SafeTradingStatus.pending,
    );
  }
}

/// Ordered happy-path of the trade lifecycle used to render the timeline.
/// `rejected` and `disputed` are terminal off-path states rendered separately.
const safeTradingTimelineSteps = <SafeTradingStatus>[
  SafeTradingStatus.pending,
  SafeTradingStatus.accepted,
  SafeTradingStatus.paymentVerified,
  SafeTradingStatus.deliveryVerified,
  SafeTradingStatus.completed,
];

class SafeTradingRequestModel {
  const SafeTradingRequestModel({
    required this.id,
    required this.status,
    required this.createdAt,
    this.conversationId,
    this.buyerId,
    this.sellerId,
    this.adminId,
    this.paymentVerifiedAt,
    this.deliveryVerifiedAt,
    this.completedAt,
  });

  final String id;
  final String? conversationId;
  final String? buyerId;
  final String? sellerId;
  final String? adminId;
  final SafeTradingStatus status;
  final DateTime? paymentVerifiedAt;
  final DateTime? deliveryVerifiedAt;
  final DateTime? completedAt;
  final DateTime createdAt;

  factory SafeTradingRequestModel.fromJson(Map<String, dynamic> json) {
    return SafeTradingRequestModel(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String?,
      buyerId: json['buyer_id'] as String?,
      sellerId: json['seller_id'] as String?,
      adminId: json['admin_id'] as String?,
      status: SafeTradingStatus.fromValue(
        json['status'] as String? ?? SafeTradingStatus.pending.value,
      ),
      paymentVerifiedAt: _parseDate(json['payment_verified_at']),
      deliveryVerifiedAt: _parseDate(json['delivery_verified_at']),
      completedAt: _parseDate(json['completed_at']),
      createdAt: _parseDate(json['created_at']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'conversation_id': conversationId,
        'buyer_id': buyerId,
        'seller_id': sellerId,
        'admin_id': adminId,
        'status': status.value,
        'payment_verified_at': paymentVerifiedAt?.toIso8601String(),
        'delivery_verified_at': deliveryVerifiedAt?.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
      };

  /// True when the given happy-path step has been reached. Terminal states
  /// (`rejected`, `disputed`) never count as reached steps.
  bool isStepReached(SafeTradingStatus step) {
    final current = _happyPathOrder(status);
    final target = _happyPathOrder(step);
    if (current == null || target == null) return false;
    return current >= target;
  }

  /// Best-effort timestamp for when a step was reached, or null if unknown.
  DateTime? timestampFor(SafeTradingStatus step) {
    switch (step) {
      case SafeTradingStatus.pending:
        return createdAt;
      case SafeTradingStatus.paymentVerified:
        return paymentVerifiedAt;
      case SafeTradingStatus.deliveryVerified:
        return deliveryVerifiedAt;
      case SafeTradingStatus.completed:
        return completedAt;
      case SafeTradingStatus.accepted:
      case SafeTradingStatus.rejected:
      case SafeTradingStatus.disputed:
        return null;
    }
  }

  static int? _happyPathOrder(SafeTradingStatus status) {
    switch (status) {
      case SafeTradingStatus.pending:
        return 0;
      case SafeTradingStatus.accepted:
        return 1;
      case SafeTradingStatus.paymentVerified:
        return 2;
      case SafeTradingStatus.deliveryVerified:
        return 3;
      case SafeTradingStatus.completed:
        return 4;
      case SafeTradingStatus.rejected:
      case SafeTradingStatus.disputed:
        return null;
    }
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}
