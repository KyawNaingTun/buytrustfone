import '../../../devices/domain/models/device_model.dart';

enum SortBy { newest, priceAsc, priceDesc, relevance }

extension SortByX on SortBy {
  String get apiValue => switch (this) {
        SortBy.newest => 'newest',
        SortBy.priceAsc => 'price_asc',
        SortBy.priceDesc => 'price_desc',
        SortBy.relevance => 'relevance',
      };
}

class DeviceFilterModel {
  const DeviceFilterModel({
    this.query,
    this.brandId,
    this.categoryId,
    this.conditionId,
    this.status = 'active',
    this.minPrice,
    this.maxPrice,
    this.ram,
    this.storage,
    this.processor,
    this.countryId,
    this.stateId,
    this.cityId,
    this.sortBy = SortBy.relevance,
    this.page = 1,
    this.limit = 20,
  });

  final String? query;
  final String? brandId;
  final String? categoryId;
  final String? conditionId;
  final String status;
  final double? minPrice;
  final double? maxPrice;
  final String? ram;
  final String? storage;
  final String? processor;
  final int? countryId;
  final int? stateId;
  final int? cityId;
  final SortBy sortBy;
  final int page;
  final int limit;

  DeviceFilterModel copyWith({
    int? page,
    SortBy? sortBy,
    Object? query = _sentinel,
    Object? brandId = _sentinel,
    Object? categoryId = _sentinel,
    Object? conditionId = _sentinel,
    Object? minPrice = _sentinel,
    Object? maxPrice = _sentinel,
    Object? ram = _sentinel,
    Object? storage = _sentinel,
    Object? processor = _sentinel,
    Object? countryId = _sentinel,
    Object? stateId = _sentinel,
    Object? cityId = _sentinel,
  }) {
    return DeviceFilterModel(
      query: query == _sentinel ? this.query : query as String?,
      brandId: brandId == _sentinel ? this.brandId : brandId as String?,
      categoryId:
          categoryId == _sentinel ? this.categoryId : categoryId as String?,
      conditionId:
          conditionId == _sentinel ? this.conditionId : conditionId as String?,
      status: status,
      minPrice: minPrice == _sentinel ? this.minPrice : minPrice as double?,
      maxPrice: maxPrice == _sentinel ? this.maxPrice : maxPrice as double?,
      ram: ram == _sentinel ? this.ram : ram as String?,
      storage: storage == _sentinel ? this.storage : storage as String?,
      processor:
          processor == _sentinel ? this.processor : processor as String?,
      countryId:
          countryId == _sentinel ? this.countryId : countryId as int?,
      stateId: stateId == _sentinel ? this.stateId : stateId as int?,
      cityId: cityId == _sentinel ? this.cityId : cityId as int?,
      sortBy: sortBy ?? this.sortBy,
      page: page ?? this.page,
      limit: limit,
    );
  }

  static const _sentinel = Object();

  /// Maps to the keys expected by `GET /api/search/devices`.
  /// See DEVICE_SEARCH_FTS.md.
  Map<String, dynamic> toQueryParameters() {
    final q = query?.trim();
    final ramV = ram?.trim();
    final storageV = storage?.trim();
    final processorV = processor?.trim();
    return {
      if (q != null && q.isNotEmpty) 'q': q,
      if (brandId != null) 'brand_id': brandId,
      if (categoryId != null) 'category_id': categoryId,
      if (conditionId != null) 'condition_id': conditionId,
      'status': status,
      if (minPrice != null) 'min_price': minPrice,
      if (maxPrice != null) 'max_price': maxPrice,
      if (ramV != null && ramV.isNotEmpty) 'ram': ramV,
      if (storageV != null && storageV.isNotEmpty) 'storage': storageV,
      if (processorV != null && processorV.isNotEmpty) 'processor': processorV,
      if (countryId != null) 'country_id': countryId,
      if (stateId != null) 'state_id': stateId,
      if (cityId != null) 'city_id': cityId,
      'sort': sortBy.apiValue,
      'page': page,
      'limit': limit,
    };
  }

  int get activeFilterCount {
    var count = 0;
    if (brandId != null) count++;
    if (categoryId != null) count++;
    if (conditionId != null) count++;
    if (minPrice != null) count++;
    if (maxPrice != null) count++;
    if (ram != null && ram!.trim().isNotEmpty) count++;
    if (storage != null && storage!.trim().isNotEmpty) count++;
    if (processor != null && processor!.trim().isNotEmpty) count++;
    if (countryId != null) count++;
    if (stateId != null) count++;
    if (cityId != null) count++;
    return count;
  }
}

/// Response shape from `/api/search/devices`:
/// `{ data: [...], meta: { total, page, limit, total_pages } }`
class SearchResults {
  const SearchResults({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  final List<DeviceModel> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  bool get hasMore => page < totalPages;

  factory SearchResults.fromJson(Map<String, dynamic> json) {
    final raw = (json['data'] as List?) ?? const [];
    final meta = (json['meta'] as Map?) ?? const {};
    return SearchResults(
      items: raw
          .whereType<Map<String, dynamic>>()
          .map(_deviceFromSearchHit)
          .toList(),
      total: (meta['total'] as num?)?.toInt() ?? 0,
      page: (meta['page'] as num?)?.toInt() ?? 1,
      limit: (meta['limit'] as num?)?.toInt() ?? 0,
      totalPages: (meta['total_pages'] as num?)?.toInt() ?? 1,
    );
  }
}

/// The `search_devices` RPC returns a flat row (without nested brand /
/// category / condition objects) plus a single `primary_image_url`. We adapt
/// it to a partial [DeviceModel] so the existing UI (DeviceCard, detail
/// route) can render it. Brand / category / condition names are looked up
/// via separate providers when needed.
DeviceModel _deviceFromSearchHit(Map<String, dynamic> hit) {
  final specs = hit['specifications'];
  final imageUrl = hit['primary_image_url'] as String?;
  final features = hit['features'];
  final sellerId = hit['seller_id'] as String?;
  final seller = sellerId == null
      ? null
      : SellerInfo(
          id: sellerId,
          name: hit['seller_name'] as String?,
          avatarUrl: hit['seller_avatar_url'] as String?,
          isVerified: hit['seller_is_verified'] == true,
        );
  return DeviceModel(
    id: hit['id'] as String,
    sellerId: sellerId ?? '',
    title: hit['title'] as String,
    price: (hit['price'] as num).toDouble(),
    status: (hit['status'] as String?) ?? 'active',
    warranty: (hit['warranty'] as String?) ?? 'none',
    storeWarrantyMonths: (hit['store_warranty_months'] as num?)?.toInt() ?? 0,
    hasCertificate: (hit['has_certificate'] as bool?) ?? false,
    createdAt: DateTime.parse(hit['created_at'] as String),
    updatedAt: DateTime.parse(hit['created_at'] as String),
    countryId: (hit['country_id'] as num).toInt(),
    stateId: (hit['state_id'] as num).toInt(),
    cityId: (hit['city_id'] as num).toInt(),
    model: hit['model'] as String?,
    specifications: specs is Map
        ? DeviceSpecsModel.fromJson(Map<String, dynamic>.from(specs))
        : null,
    features: features is List
        ? features.map((e) => e as String).toList()
        : const [],
    images: imageUrl != null
        ? [
            DeviceImageModel(
              id: '${hit['id']}-primary',
              url: imageUrl,
              isPrimary: true,
            ),
          ]
        : const [],
    seller: seller,
  );
}
