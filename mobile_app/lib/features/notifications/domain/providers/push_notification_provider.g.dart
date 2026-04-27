// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_notification_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pushNotificationService)
final pushNotificationServiceProvider = PushNotificationServiceProvider._();

final class PushNotificationServiceProvider
    extends
        $FunctionalProvider<
          PushNotificationService,
          PushNotificationService,
          PushNotificationService
        >
    with $Provider<PushNotificationService> {
  PushNotificationServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pushNotificationServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pushNotificationServiceHash();

  @$internal
  @override
  $ProviderElement<PushNotificationService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PushNotificationService create(Ref ref) {
    return pushNotificationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PushNotificationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PushNotificationService>(value),
    );
  }
}

String _$pushNotificationServiceHash() =>
    r'091f18f4528123c58856faf6f9d3b3bb9ec0a657';

@ProviderFor(foregroundPushMessages)
final foregroundPushMessagesProvider = ForegroundPushMessagesProvider._();

final class ForegroundPushMessagesProvider
    extends
        $FunctionalProvider<
          AsyncValue<PushNotificationPayload>,
          PushNotificationPayload,
          Stream<PushNotificationPayload>
        >
    with
        $FutureModifier<PushNotificationPayload>,
        $StreamProvider<PushNotificationPayload> {
  ForegroundPushMessagesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'foregroundPushMessagesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$foregroundPushMessagesHash();

  @$internal
  @override
  $StreamProviderElement<PushNotificationPayload> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<PushNotificationPayload> create(Ref ref) {
    return foregroundPushMessages(ref);
  }
}

String _$foregroundPushMessagesHash() =>
    r'9563ae74eb36276a7ffc3003b0184188de246ee6';

@ProviderFor(notificationTaps)
final notificationTapsProvider = NotificationTapsProvider._();

final class NotificationTapsProvider
    extends
        $FunctionalProvider<
          AsyncValue<RemoteMessage>,
          RemoteMessage,
          Stream<RemoteMessage>
        >
    with $FutureModifier<RemoteMessage>, $StreamProvider<RemoteMessage> {
  NotificationTapsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationTapsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationTapsHash();

  @$internal
  @override
  $StreamProviderElement<RemoteMessage> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<RemoteMessage> create(Ref ref) {
    return notificationTaps(ref);
  }
}

String _$notificationTapsHash() => r'1d5cd0d0b94594673b59a4f6f0d03dc9e79d848d';
