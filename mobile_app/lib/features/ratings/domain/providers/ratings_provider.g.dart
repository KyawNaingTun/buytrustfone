// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ratings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ratingsRepository)
final ratingsRepositoryProvider = RatingsRepositoryProvider._();

final class RatingsRepositoryProvider
    extends
        $FunctionalProvider<
          RatingsRepository,
          RatingsRepository,
          RatingsRepository
        >
    with $Provider<RatingsRepository> {
  RatingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ratingsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ratingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<RatingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RatingsRepository create(Ref ref) {
    return ratingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RatingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RatingsRepository>(value),
    );
  }
}

String _$ratingsRepositoryHash() => r'02ba4a8b377468c7687b17cb9dc7067c21ff52cd';

@ProviderFor(userRatings)
final userRatingsProvider = UserRatingsFamily._();

final class UserRatingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RatingModel>>,
          List<RatingModel>,
          FutureOr<List<RatingModel>>
        >
    with
        $FutureModifier<List<RatingModel>>,
        $FutureProvider<List<RatingModel>> {
  UserRatingsProvider._({
    required UserRatingsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'userRatingsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$userRatingsHash();

  @override
  String toString() {
    return r'userRatingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<RatingModel>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RatingModel>> create(Ref ref) {
    final argument = this.argument as String;
    return userRatings(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is UserRatingsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$userRatingsHash() => r'b46c6a1e748f61764a930e1027229b3559a29df1';

final class UserRatingsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<RatingModel>>, String> {
  UserRatingsFamily._()
    : super(
        retry: null,
        name: r'userRatingsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  UserRatingsProvider call(String userId) =>
      UserRatingsProvider._(argument: userId, from: this);

  @override
  String toString() => r'userRatingsProvider';
}
