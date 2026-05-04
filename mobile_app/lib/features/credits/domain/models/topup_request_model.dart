enum TopupStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  const TopupStatus(this.value);

  final String value;

  static TopupStatus fromValue(String value) {
    return TopupStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => TopupStatus.pending,
    );
  }
}

enum PaymentMethod {
  kbzpay('kbzpay'),
  wavemoney('wavemoney'),
  mpt('mpt'),
  mytel('mytel'),
  ooredoo('ooredoo'),
  cash('cash'),
  agent('agent');

  const PaymentMethod(this.value);

  final String value;

  static PaymentMethod fromValue(String value) {
    return PaymentMethod.values.firstWhere(
      (m) => m.value == value,
      orElse: () => PaymentMethod.kbzpay,
    );
  }
}

class TopupRequestModel {
  const TopupRequestModel({
    required this.id,
    required this.userId,
    required this.credits,
    required this.amountMmk,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.packageId,
    this.paymentRef,
    this.screenshotUrl,
    this.note,
    this.approvedAt,
    this.rejectedAt,
  });

  final String id;
  final String userId;
  final String? packageId;
  final int credits;
  final int amountMmk;
  final PaymentMethod paymentMethod;
  final String? paymentRef;
  final String? screenshotUrl;
  final TopupStatus status;
  final String? note;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final DateTime createdAt;

  factory TopupRequestModel.fromJson(Map<String, dynamic> json) {
    return TopupRequestModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      packageId: json['package_id'] as String?,
      credits: (json['credits'] as num?)?.toInt() ?? 0,
      amountMmk: (json['amount_mmk'] as num?)?.toInt() ?? 0,
      paymentMethod: PaymentMethod.fromValue(
        json['payment_method'] as String? ?? PaymentMethod.kbzpay.value,
      ),
      paymentRef: json['payment_ref'] as String?,
      screenshotUrl: json['screenshot_url'] as String?,
      status: TopupStatus.fromValue(
        json['status'] as String? ?? TopupStatus.pending.value,
      ),
      note: json['note'] as String?,
      approvedAt: _parseDate(json['approved_at']),
      rejectedAt: _parseDate(json['rejected_at']),
      createdAt: _parseDate(json['created_at']) ?? DateTime.now(),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}
