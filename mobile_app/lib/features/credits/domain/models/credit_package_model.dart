class CreditPackageModel {
  const CreditPackageModel({
    required this.id,
    required this.name,
    required this.nameMy,
    required this.credits,
    required this.bonus,
    required this.priceMmk,
    required this.isActive,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final String nameMy;
  final int credits;
  final int bonus;
  final int priceMmk;
  final bool isActive;
  final int sortOrder;

  /// Total credits awarded (base + bonus).
  int get totalCredits => credits + bonus;

  String localizedName(String languageCode) {
    return languageCode == 'my' ? nameMy : name;
  }

  factory CreditPackageModel.fromJson(Map<String, dynamic> json) {
    return CreditPackageModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      nameMy: json['name_my'] as String? ?? '',
      credits: (json['credits'] as num?)?.toInt() ?? 0,
      bonus: (json['bonus'] as num?)?.toInt() ?? 0,
      priceMmk: (json['price_mmk'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}
