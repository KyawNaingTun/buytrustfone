// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceModel _$DeviceModelFromJson(Map<String, dynamic> json) => DeviceModel(
  id: json['id'] as String,
  sellerId: json['seller_id'] as String,
  title: json['title'] as String,
  price: (json['price'] as num).toDouble(),
  status: json['status'] as String,
  warranty: json['warranty'] as String,
  storeWarrantyMonths: (json['store_warranty_months'] as num).toInt(),
  hasCertificate: json['has_certificate'] as bool,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  countryId: (json['country_id'] as num).toInt(),
  stateId: (json['state_id'] as num).toInt(),
  cityId: (json['city_id'] as num).toInt(),
  brand: json['brand'] == null
      ? null
      : BrandModel.fromJson(json['brand'] as Map<String, dynamic>),
  model: json['model'] as String?,
  year: (json['year'] as num?)?.toInt(),
  description: json['description'] as String?,
  category: json['category'] == null
      ? null
      : CategoryModel.fromJson(json['category'] as Map<String, dynamic>),
  condition: json['condition'] == null
      ? null
      : ConditionModel.fromJson(json['condition'] as Map<String, dynamic>),
  certificateUrl: json['certificate_url'] as String?,
  specifications: json['specifications'] == null
      ? null
      : DeviceSpecsModel.fromJson(
          json['specifications'] as Map<String, dynamic>,
        ),
  features:
      (json['features'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  images:
      (json['images'] as List<dynamic>?)
          ?.map((e) => DeviceImageModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$DeviceModelToJson(DeviceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'seller_id': instance.sellerId,
      'title': instance.title,
      'brand': instance.brand,
      'model': instance.model,
      'year': instance.year,
      'description': instance.description,
      'price': instance.price,
      'category': instance.category,
      'condition': instance.condition,
      'status': instance.status,
      'warranty': instance.warranty,
      'store_warranty_months': instance.storeWarrantyMonths,
      'has_certificate': instance.hasCertificate,
      'certificate_url': instance.certificateUrl,
      'specifications': instance.specifications,
      'features': instance.features,
      'images': instance.images,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'country_id': instance.countryId,
      'state_id': instance.stateId,
      'city_id': instance.cityId,
    };

DeviceSpecsModel _$DeviceSpecsModelFromJson(Map<String, dynamic> json) =>
    DeviceSpecsModel(
      ram: json['ram'] as String?,
      storage: json['storage'] as String?,
      battery: json['battery'] as String?,
      camera: json['camera'] as String?,
      display: json['display'] as String?,
      processor: json['processor'] as String?,
    );

Map<String, dynamic> _$DeviceSpecsModelToJson(DeviceSpecsModel instance) =>
    <String, dynamic>{
      'ram': instance.ram,
      'storage': instance.storage,
      'battery': instance.battery,
      'camera': instance.camera,
      'display': instance.display,
      'processor': instance.processor,
    };

DeviceImageModel _$DeviceImageModelFromJson(Map<String, dynamic> json) =>
    DeviceImageModel(
      id: json['id'] as String,
      url: json['url'] as String,
      deviceId: json['device_id'] as String?,
      isPrimary: json['is_primary'] as bool? ?? false,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$DeviceImageModelToJson(DeviceImageModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'device_id': instance.deviceId,
      'url': instance.url,
      'is_primary': instance.isPrimary,
      'sort_order': instance.sortOrder,
    };

BrandModel _$BrandModelFromJson(Map<String, dynamic> json) => BrandModel(
  id: json['id'] as String,
  slug: json['slug'] as String,
  name: json['name'] as String,
  logoUrl: json['logo_url'] as String?,
);

Map<String, dynamic> _$BrandModelToJson(BrandModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'name': instance.name,
      'logo_url': instance.logoUrl,
    };

CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    CategoryModel(
      id: json['id'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$CategoryModelToJson(CategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'name': instance.name,
    };

ConditionModel _$ConditionModelFromJson(Map<String, dynamic> json) =>
    ConditionModel(
      id: json['id'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      sort: (json['sort'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ConditionModelToJson(ConditionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'name': instance.name,
      'description': instance.description,
      'sort': instance.sort,
    };
