import 'package:json_annotation/json_annotation.dart';

part 'device_model.g.dart';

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
    required this.name,
    this.logoUrl,
  });

  final String id;
  final String name;
  final String? logoUrl;

  factory BrandModel.fromJson(Map<String, dynamic> json) =>
      _$BrandModelFromJson(json);

  Map<String, dynamic> toJson() => _$BrandModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class CategoryModel {
  const CategoryModel({required this.id, required this.name});

  final String id;
  final String name;

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ConditionModel {
  const ConditionModel({required this.id, required this.name});

  final String id;
  final String name;

  factory ConditionModel.fromJson(Map<String, dynamic> json) =>
      _$ConditionModelFromJson(json);

  Map<String, dynamic> toJson() => _$ConditionModelToJson(this);
}
