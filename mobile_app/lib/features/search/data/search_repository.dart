import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/errors/failure.dart';
import '../domain/models/device_filter_model.dart';

class SearchRepository {
  SearchRepository(this._dio);

  final Dio _dio;

  static const _path = '/api/search/devices';

  Future<Either<Failure, SearchResults>> search(
    DeviceFilterModel filter,
  ) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        _path,
        queryParameters: filter.toQueryParameters(),
      );
      final data = response.data;
      if (data == null) {
        return const Left(NetworkFailure('Empty response from server.'));
      }
      return Right(SearchResults.fromJson(data));
    } on DioException catch (e) {
      return Left(NetworkFailure(_dioErrorMessage(e)));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  String _dioErrorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    if (data is Map && data['error'] is String) {
      return data['error'] as String;
    }
    return e.message ?? 'Network error';
  }
}
