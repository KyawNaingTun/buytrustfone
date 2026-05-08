import 'package:json_annotation/json_annotation.dart';

import 'location_models.dart';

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
    required this.countryId,
    required this.stateId,
    required this.cityId,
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
    this.seller,
    this.soldAt,
    this.expiredAt,
    this.location,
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

  /// Required FKs into countries/states/cities. Backed by NOT NULL columns
  /// in the DB so these are always present on a returned device row.
  final int countryId;
  final int stateId;
  final int cityId;

  /// Resolved labels from the country/state/city joins. Optional only
  /// because cached older rows may not have it; new fetches always do.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final DeviceLocation? location;

  /// Lightweight seller info populated from the `seller:users(...)` join.
  /// Excluded from json_serializable so the .g.dart file does not need to be
  /// regenerated; we only ever populate this from `fromRow`.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final SellerInfo? seller;

  /// Set when the seller marks the listing as sold.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final DateTime? soldAt;

  /// Set when the listing expires (auto-managed by backend job).
  @JsonKey(includeFromJson: false, includeToJson: false)
  final DateTime? expiredAt;

  bool get isSold => status == 'sold';

  factory DeviceModel.fromJson(Map<String, dynamic> json) =>
      _$DeviceModelFromJson(json);

  DeviceModel copyWith({SellerInfo? seller}) => DeviceModel(
        id: id,
        sellerId: sellerId,
        title: title,
        price: price,
        status: status,
        warranty: warranty,
        storeWarrantyMonths: storeWarrantyMonths,
        hasCertificate: hasCertificate,
        createdAt: createdAt,
        updatedAt: updatedAt,
        countryId: countryId,
        stateId: stateId,
        cityId: cityId,
        brand: brand,
        model: model,
        year: year,
        description: description,
        category: category,
        condition: condition,
        certificateUrl: certificateUrl,
        specifications: specifications,
        features: features,
        images: images,
        seller: seller ?? this.seller,
        soldAt: soldAt,
        expiredAt: expiredAt,
        location: location,
      );

  factory DeviceModel.fromRow(Map<String, dynamic> row, String lang) {
    final brand = row['brand'];
    final category = row['category'];
    final condition = row['condition'];
    final specs = row['specifications'];
    final images = row['images'];
    final features = row['features'];
    final country = row['country'];
    final state = row['state'];
    final city = row['city'];
    DeviceLocation? location;
    if (country is Map && state is Map && city is Map) {
      final countryMap = Map<String, dynamic>.from(country);
      final stateMap = Map<String, dynamic>.from(state);
      final cityMap = Map<String, dynamic>.from(city);
      location = DeviceLocation(
        countryId: (countryMap['id'] as num).toInt(),
        stateId: (stateMap['id'] as num).toInt(),
        cityId: (cityMap['id'] as num).toInt(),
        countryName: countryMap['name'] as String,
        stateName: stateMap['name'] as String,
        cityName: cityMap['name'] as String,
        countryEmoji: countryMap['emoji'] as String?,
        stateNameMy: stateMap['name_my'] as String?,
        cityNameMy: cityMap['name_my'] as String?,
      );
    }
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
      countryId: (row['country_id'] as num).toInt(),
      stateId: (row['state_id'] as num).toInt(),
      cityId: (row['city_id'] as num).toInt(),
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
      seller: row['seller'] is Map
          ? SellerInfo.fromRow(Map<String, dynamic>.from(row['seller'] as Map))
          : null,
      soldAt: row['sold_at'] != null
          ? DateTime.parse(row['sold_at'] as String)
          : null,
      expiredAt: row['expired_at'] != null
          ? DateTime.parse(row['expired_at'] as String)
          : null,
      location: location,
    );
  }

  Map<String, dynamic> toJson() => _$DeviceModelToJson(this);
}

/// Lightweight projection of a seller, sourced from the
/// `seller:users(id, name, avatar_url)` join. Hand-rolled to avoid touching
/// `auth/UserModel` from the devices feature.
class SellerInfo {
  const SellerInfo({
    required this.id,
    this.name,
    this.avatarUrl,
    this.isVerified = false,
  });

  final String id;
  final String? name;
  final String? avatarUrl;
  final bool isVerified;

  factory SellerInfo.fromRow(Map<String, dynamic> row) {
    return SellerInfo(
      id: row['id'] as String,
      name: row['name'] as String?,
      avatarUrl: row['avatar_url'] as String?,
      isVerified: row['is_verified'] == true,
    );
  }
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

enum CollectionStyle {
  horizontalListing,
  mediaCard;

  static CollectionStyle fromValue(String? value) {
    switch (value) {
      case 'media_card':
        return CollectionStyle.mediaCard;
      case 'horizontal_listing':
      default:
        return CollectionStyle.horizontalListing;
    }
  }
}

class CollectionModel {
  const CollectionModel({
    required this.id,
    required this.slug,
    required this.style,
    required this.name,
    required this.devices,
    this.description,
    this.imageUrl,
    this.sort = 0,
  });

  final String id;
  final String slug;
  final CollectionStyle style;
  final String name;
  final String? description;
  final String? imageUrl;
  final int sort;
  final List<DeviceModel> devices;

  factory CollectionModel.fromRow(Map<String, dynamic> row, String lang) {
    final t = _pickTranslation(row['collection_translations'], lang);
    final rawDevices = row['collection_devices'];
    final devices = <_OrderedDevice>[];
    if (rawDevices is List) {
      for (final entry in rawDevices) {
        if (entry is! Map) continue;
        final map = Map<String, dynamic>.from(entry);
        final deviceMap = map['device'];
        if (deviceMap is! Map) continue;
        final device = DeviceModel.fromRow(
          Map<String, dynamic>.from(deviceMap),
          lang,
        );
        // Hide pending/rejected listings; sold devices stay so buyers see
        // the seller's full track record (rendered with the SOLD overlay).
        if (device.status != 'active' && device.status != 'sold') continue;
        final sort = (map['sort'] as num?)?.toInt() ?? 0;
        devices.add(_OrderedDevice(sort: sort, device: device));
      }
    }
    devices.sort((a, b) => a.sort.compareTo(b.sort));

    return CollectionModel(
      id: row['id'] as String,
      slug: row['slug'] as String,
      style: CollectionStyle.fromValue(row['style'] as String?),
      name: (t?['name'] as String?) ?? (row['slug'] as String),
      description: t?['description'] as String?,
      imageUrl: row['image_url'] as String?,
      sort: (row['sort'] as num?)?.toInt() ?? 0,
      devices: devices.map((e) => e.device).toList(),
    );
  }
}

class _OrderedDevice {
  const _OrderedDevice({required this.sort, required this.device});
  final int sort;
  final DeviceModel device;
}
