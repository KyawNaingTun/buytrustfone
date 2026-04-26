import 'package:json_annotation/json_annotation.dart';

part 'device_model.g.dart';

Map<String, dynamic>? _pickTranslation(dynamic list, String lang) {
  if (list is! List) return null;
  Map<String, dynamic>? langMatch;
  Map<String, dynamic>? enMatch;
  for (final t in list) {
    if (t is! Map) continue;
    final map = Map<String, dynamic>.from(t);
    final code = map['lang_code'];
    if (code == lang) langMatch = map;
    if (code == 'en') enMatch = map;
  }
  return langMatch ?? enMatch;
}

@JsonSerializable(fieldRename: FieldRename.snake)
class DeviceModel {
  const DeviceModel({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.price,
    required this.status,
    required this.warranty,
    required this.storeWarrantyMonths,
    required this.hasCertificate,
    required this.createdAt,
    required this.updatedAt,
    this.brand,
    this.model,
    this.year,
    this.description,
    this.category,
    this.condition,
    this.certificateUrl,
    this.specifications,
    this.features = const [],
    this.images = const [],
  });

  final String id;
  final String sellerId;
  final String title;
  final BrandModel? brand;
  final String? model;
  final int? year;
  final String? description;
  final double price;
  final CategoryModel? category;
  final ConditionModel? condition;
  final String status;
  final String warranty;
  final int storeWarrantyMonths;
  final bool hasCertificate;
  final String? certificateUrl;
  final DeviceSpecsModel? specifications;
  final List<String> features;
  final List<DeviceImageModel> images;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory DeviceModel.fromJson(Map<String, dynamic> json) =>
      _$DeviceModelFromJson(json);

  factory DeviceModel.fromRow(Map<String, dynamic> row, String lang) {
    final brand = row['brand'];
    final category = row['category'];
    final condition = row['condition'];
    final specs = row['specifications'];
    final images = row['images'];
    final features = row['features'];
    return DeviceModel(
      id: row['id'] as String,
      sellerId: row['seller_id'] as String,
      title: row['title'] as String,
      price: (row['price'] as num).toDouble(),
      status: row['status'] as String,
      warranty: row['warranty'] as String,
      storeWarrantyMonths: (row['store_warranty_months'] as num).toInt(),
      hasCertificate: row['has_certificate'] as bool,
      createdAt: DateTime.parse(row['created_at'] as String),
      updatedAt: DateTime.parse(row['updated_at'] as String),
      brand: brand is Map
          ? BrandModel.fromRow(Map<String, dynamic>.from(brand), lang)
          : null,
      model: row['model'] as String?,
      year: (row['year'] as num?)?.toInt(),
      description: row['description'] as String?,
      category: category is Map
          ? CategoryModel.fromRow(Map<String, dynamic>.from(category), lang)
          : null,
      condition: condition is Map
          ? ConditionModel.fromRow(Map<String, dynamic>.from(condition), lang)
          : null,
      certificateUrl: row['certificate_url'] as String?,
      specifications: specs is Map
          ? DeviceSpecsModel.fromJson(Map<String, dynamic>.from(specs))
          : null,
      features: features is List
          ? features.map((e) => e as String).toList()
          : const [],
      images: images is List
          ? images
              .map(
                (e) => DeviceImageModel.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => _$DeviceModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class DeviceSpecsModel {
  const DeviceSpecsModel({
    this.ram,
    this.storage,
    this.battery,
    this.camera,
    this.display,
    this.processor,
  });

  final String? ram;
  final String? storage;
  final String? battery;
  final String? camera;
  final String? display;
  final String? processor;

  factory DeviceSpecsModel.fromJson(Map<String, dynamic> json) =>
      _$DeviceSpecsModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceSpecsModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class DeviceImageModel {
  const DeviceImageModel({
    required this.id,
    required this.url,
    this.deviceId,
    this.isPrimary = false,
    this.sortOrder = 0,
  });

  final String id;
  final String? deviceId;
  final String url;
  final bool isPrimary;
  final int sortOrder;

  factory DeviceImageModel.fromJson(Map<String, dynamic> json) =>
      _$DeviceImageModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceImageModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class BrandModel {
  const BrandModel({
    required this.id,
    required this.slug,
    required this.name,
    this.logoUrl,
  });

  final String id;
  final String slug;
  final String name;
  final String? logoUrl;

  factory BrandModel.fromJson(Map<String, dynamic> json) =>
      _$BrandModelFromJson(json);

  factory BrandModel.fromRow(Map<String, dynamic> row, String lang) {
    final t = _pickTranslation(row['brand_translations'], lang);
    return BrandModel(
      id: row['id'] as String,
      slug: row['slug'] as String,
      name: (t?['name'] as String?) ?? (row['slug'] as String),
      logoUrl: row['logo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => _$BrandModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.slug,
    required this.name,
  });

  final String id;
  final String slug;
  final String name;

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);

  factory CategoryModel.fromRow(Map<String, dynamic> row, String lang) {
    final t = _pickTranslation(row['category_translations'], lang);
    return CategoryModel(
      id: row['id'] as String,
      slug: row['slug'] as String,
      name: (t?['name'] as String?) ?? (row['slug'] as String),
    );
  }

  Map<String, dynamic> toJson() => _$CategoryModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ConditionModel {
  const ConditionModel({
    required this.id,
    required this.slug,
    required this.name,
    this.description,
    this.sort = 0,
  });

  final String id;
  final String slug;
  final String name;
  final String? description;
  final int sort;

  factory ConditionModel.fromJson(Map<String, dynamic> json) =>
      _$ConditionModelFromJson(json);

  factory ConditionModel.fromRow(Map<String, dynamic> row, String lang) {
    final t = _pickTranslation(row['condition_translations'], lang);
    return ConditionModel(
      id: row['id'] as String,
      slug: row['slug'] as String,
      name: (t?['name'] as String?) ?? (row['slug'] as String),
      description: t?['description'] as String?,
      sort: (row['sort'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => _$ConditionModelToJson(this);
}
