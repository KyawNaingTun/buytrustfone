import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/providers/dio_provider.dart';
import '../../data/search_repository.dart';

part 'search_provider.g.dart';

@riverpod
SearchRepository searchRepository(Ref ref) {
  return SearchRepository(ref.watch(dioProvider));
}
