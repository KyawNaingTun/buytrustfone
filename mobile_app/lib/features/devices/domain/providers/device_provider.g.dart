// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(deviceRepository)
final deviceRepositoryProvider = DeviceRepositoryProvider._();

final class DeviceRepositoryProvider
    extends
        $FunctionalProvider<
          DeviceRepository,
          DeviceRepository,
          DeviceRepository
        >
    with $Provider<DeviceRepository> {
  DeviceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceRepositoryHash();

  @$internal
  @override
  $ProviderElement<DeviceRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceRepository create(Ref ref) {
    return deviceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceRepository>(value),
    );
  }
}

String _$deviceRepositoryHash() => r'bdc3d49c596293e638ab63dee9b75ad8ef420088';

@ProviderFor(activeDevices)
final activeDevicesProvider = ActiveDevicesProvider._();

final class ActiveDevicesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DeviceModel>>,
          List<DeviceModel>,
          FutureOr<List<DeviceModel>>
        >
    with
        $FutureModifier<List<DeviceModel>>,
        $FutureProvider<List<DeviceModel>> {
  ActiveDevicesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeDevicesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeDevicesHash();

  @$internal
  @override
  $FutureProviderElement<List<DeviceModel>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<DeviceModel>> create(Ref ref) {
    return activeDevices(ref);
  }
}

String _$activeDevicesHash() => r'3c41ea021afcb44d7eb0e2ef3657741547648ae8';

@ProviderFor(deviceDetail)
final deviceDetailProvider = DeviceDetailFamily._();

final class DeviceDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<DeviceModel>,
          DeviceModel,
          FutureOr<DeviceModel>
        >
    with $FutureModifier<DeviceModel>, $FutureProvider<DeviceModel> {
  DeviceDetailProvider._({
    required DeviceDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'deviceDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$deviceDetailHash();

  @override
  String toString() {
    return r'deviceDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<DeviceModel> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<DeviceModel> create(Ref ref) {
    final argument = this.argument as String;
    return deviceDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceDetailHash() => r'9ef672da193c4bbdfb8a83c90288905a0da026d3';

final class DeviceDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<DeviceModel>, String> {
  DeviceDetailFamily._()
    : super(
        retry: null,
        name: r'deviceDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DeviceDetailProvider call(String id) =>
      DeviceDetailProvider._(argument: id, from: this);

  @override
  String toString() => r'deviceDetailProvider';
}

@ProviderFor(devicesBySeller)
final devicesBySellerProvider = DevicesBySellerFamily._();

final class DevicesBySellerProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DeviceModel>>,
          List<DeviceModel>,
          FutureOr<List<DeviceModel>>
        >
    with
        $FutureModifier<List<DeviceModel>>,
        $FutureProvider<List<DeviceModel>> {
  DevicesBySellerProvider._({
    required DevicesBySellerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'devicesBySellerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$devicesBySellerHash();

  @override
  String toString() {
    return r'devicesBySellerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<DeviceModel>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<DeviceModel>> create(Ref ref) {
    final argument = this.argument as String;
    return devicesBySeller(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DevicesBySellerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$devicesBySellerHash() => r'1438c22bd120f983dd858e6b995f87aeff967e9a';

final class DevicesBySellerFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<DeviceModel>>, String> {
  DevicesBySellerFamily._()
    : super(
        retry: null,
        name: r'devicesBySellerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DevicesBySellerProvider call(String sellerId) =>
      DevicesBySellerProvider._(argument: sellerId, from: this);

  @override
  String toString() => r'devicesBySellerProvider';
}
