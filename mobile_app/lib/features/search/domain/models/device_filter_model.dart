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
    this.minPrice,
    this.maxPrice,
    this.ram,
    this.storage,
    this.processor,
    this.sortBy = SortBy.newest,
    this.page = 0,
    this.pageSize = 20,
  });

  final String? query;
  final String? brandId;
  final String? categoryId;
  final String? conditionId;
  final double? minPrice;
  final double? maxPrice;
  final String? ram;
  final String? storage;
  final String? processor;
  final SortBy sortBy;
  final int page;
  final int pageSize;

  DeviceFilterModel copyWith({int? page, SortBy? sortBy}) {
    return DeviceFilterModel(
      query: query,
      brandId: brandId,
      categoryId: categoryId,
      conditionId: conditionId,
      minPrice: minPrice,
      maxPrice: maxPrice,
      ram: ram,
      storage: storage,
      processor: processor,
      sortBy: sortBy ?? this.sortBy,
      page: page ?? this.page,
      pageSize: pageSize,
    );
  }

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
      if (minPrice != null) 'min_price': minPrice,
      if (maxPrice != null) 'max_price': maxPrice,
      if (ramV != null && ramV.isNotEmpty) 'ram': ramV,
      if (storageV != null && storageV.isNotEmpty) 'storage': storageV,
      if (processorV != null && processorV.isNotEmpty) 'processor': processorV,
      'sort_by': sortBy.apiValue,
      'page': page,
      'page_size': pageSize,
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
    return count;
  }
}

class SearchResults {
  const SearchResults({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<DeviceModel> items;
  final int total;
  final int page;
  final int pageSize;

  factory SearchResults.fromJson(Map<String, dynamic> json) {
    final raw = (json['items'] as List?) ?? const [];
    return SearchResults(
      items: raw
          .whereType<Map<String, dynamic>>()
          .map(DeviceModel.fromJson)
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 0,
      pageSize: (json['page_size'] as num?)?.toInt() ?? 0,
    );
  }
}
