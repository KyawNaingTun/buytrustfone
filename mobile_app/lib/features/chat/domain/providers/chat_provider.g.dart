// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(chatRealtimeSource)
final chatRealtimeSourceProvider = ChatRealtimeSourceProvider._();

final class ChatRealtimeSourceProvider
    extends
        $FunctionalProvider<
          ChatRealtimeSource,
          ChatRealtimeSource,
          ChatRealtimeSource
        >
    with $Provider<ChatRealtimeSource> {
  ChatRealtimeSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatRealtimeSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatRealtimeSourceHash();

  @$internal
  @override
  $ProviderElement<ChatRealtimeSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChatRealtimeSource create(Ref ref) {
    return chatRealtimeSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatRealtimeSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChatRealtimeSource>(value),
    );
  }
}

String _$chatRealtimeSourceHash() =>
    r'b4e8a5b91a9f073dcb7b36d1127e06eb11d902fa';

@ProviderFor(chatRepository)
final chatRepositoryProvider = ChatRepositoryProvider._();

final class ChatRepositoryProvider
    extends $FunctionalProvider<ChatRepository, ChatRepository, ChatRepository>
    with $Provider<ChatRepository> {
  ChatRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChatRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChatRepository create(Ref ref) {
    return chatRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChatRepository>(value),
    );
  }
}

String _$chatRepositoryHash() => r'9a3fb36fc949a309e91357af992508e344e2731c';

@ProviderFor(messagesStream)
final messagesStreamProvider = MessagesStreamFamily._();

final class MessagesStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MessageModel>>,
          List<MessageModel>,
          Stream<List<MessageModel>>
        >
    with
        $FutureModifier<List<MessageModel>>,
        $StreamProvider<List<MessageModel>> {
  MessagesStreamProvider._({
    required MessagesStreamFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'messagesStreamProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$messagesStreamHash();

  @override
  String toString() {
    return r'messagesStreamProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<MessageModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<MessageModel>> create(Ref ref) {
    final argument = this.argument as String;
    return messagesStream(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MessagesStreamProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$messagesStreamHash() => r'96b7f87ade17fffefe99d4f879c8731452ac0be4';

final class MessagesStreamFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<MessageModel>>, String> {
  MessagesStreamFamily._()
    : super(
        retry: null,
        name: r'messagesStreamProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MessagesStreamProvider call(String conversationId) =>
      MessagesStreamProvider._(argument: conversationId, from: this);

  @override
  String toString() => r'messagesStreamProvider';
}

@ProviderFor(initialMessages)
final initialMessagesProvider = InitialMessagesFamily._();

final class InitialMessagesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MessageModel>>,
          List<MessageModel>,
          FutureOr<List<MessageModel>>
        >
    with
        $FutureModifier<List<MessageModel>>,
        $FutureProvider<List<MessageModel>> {
  InitialMessagesProvider._({
    required InitialMessagesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'initialMessagesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$initialMessagesHash();

  @override
  String toString() {
    return r'initialMessagesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<MessageModel>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MessageModel>> create(Ref ref) {
    final argument = this.argument as String;
    return initialMessages(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is InitialMessagesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$initialMessagesHash() => r'e5d8e17de0a54b859b8e420f395ee3fcb13b4ee7';

final class InitialMessagesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<MessageModel>>, String> {
  InitialMessagesFamily._()
    : super(
        retry: null,
        name: r'initialMessagesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  InitialMessagesProvider call(String conversationId) =>
      InitialMessagesProvider._(argument: conversationId, from: this);

  @override
  String toString() => r'initialMessagesProvider';
}

@ProviderFor(conversation)
final conversationProvider = ConversationFamily._();

final class ConversationProvider
    extends
        $FunctionalProvider<
          AsyncValue<ConversationModel>,
          ConversationModel,
          FutureOr<ConversationModel>
        >
    with
        $FutureModifier<ConversationModel>,
        $FutureProvider<ConversationModel> {
  ConversationProvider._({
    required ConversationFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'conversationProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$conversationHash();

  @override
  String toString() {
    return r'conversationProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ConversationModel> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ConversationModel> create(Ref ref) {
    final argument = this.argument as String;
    return conversation(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ConversationProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$conversationHash() => r'5daed20c31372f182e836218d617441cadc8cff2';

final class ConversationFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ConversationModel>, String> {
  ConversationFamily._()
    : super(
        retry: null,
        name: r'conversationProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ConversationProvider call(String conversationId) =>
      ConversationProvider._(argument: conversationId, from: this);

  @override
  String toString() => r'conversationProvider';
}

@ProviderFor(MessagesActivityTicker)
final messagesActivityTickerProvider = MessagesActivityTickerProvider._();

final class MessagesActivityTickerProvider
    extends $NotifierProvider<MessagesActivityTicker, int> {
  MessagesActivityTickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'messagesActivityTickerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$messagesActivityTickerHash();

  @$internal
  @override
  MessagesActivityTicker create() => MessagesActivityTicker();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$messagesActivityTickerHash() =>
    r'894a6efcc5c0f2a06f45dd68ba6fb06661845bba';

abstract class _$MessagesActivityTicker extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(userConversations)
final userConversationsProvider = UserConversationsFamily._();

final class UserConversationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ConversationSummaryModel>>,
          List<ConversationSummaryModel>,
          FutureOr<List<ConversationSummaryModel>>
        >
    with
        $FutureModifier<List<ConversationSummaryModel>>,
        $FutureProvider<List<ConversationSummaryModel>> {
  UserConversationsProvider._({
    required UserConversationsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'userConversationsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$userConversationsHash();

  @override
  String toString() {
    return r'userConversationsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ConversationSummaryModel>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ConversationSummaryModel>> create(Ref ref) {
    final argument = this.argument as String;
    return userConversations(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is UserConversationsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$userConversationsHash() => r'2b190517fae8ba6586b4001d14719d35c4383e3e';

final class UserConversationsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<ConversationSummaryModel>>,
          String
        > {
  UserConversationsFamily._()
    : super(
        retry: null,
        name: r'userConversationsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  UserConversationsProvider call(String userId) =>
      UserConversationsProvider._(argument: userId, from: this);

  @override
  String toString() => r'userConversationsProvider';
}

@ProviderFor(totalUnreadCount)
final totalUnreadCountProvider = TotalUnreadCountFamily._();

final class TotalUnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  TotalUnreadCountProvider._({
    required TotalUnreadCountFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'totalUnreadCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$totalUnreadCountHash();

  @override
  String toString() {
    return r'totalUnreadCountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    final argument = this.argument as String;
    return totalUnreadCount(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TotalUnreadCountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$totalUnreadCountHash() => r'4176505e9f3e7c83994f40c2c069bf6756997efb';

final class TotalUnreadCountFamily extends $Family
    with $FunctionalFamilyOverride<int, String> {
  TotalUnreadCountFamily._()
    : super(
        retry: null,
        name: r'totalUnreadCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TotalUnreadCountProvider call(String userId) =>
      TotalUnreadCountProvider._(argument: userId, from: this);

  @override
  String toString() => r'totalUnreadCountProvider';
}

@ProviderFor(conversationParticipants)
final conversationParticipantsProvider = ConversationParticipantsFamily._();

final class ConversationParticipantsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ConversationParticipantModel>>,
          List<ConversationParticipantModel>,
          FutureOr<List<ConversationParticipantModel>>
        >
    with
        $FutureModifier<List<ConversationParticipantModel>>,
        $FutureProvider<List<ConversationParticipantModel>> {
  ConversationParticipantsProvider._({
    required ConversationParticipantsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'conversationParticipantsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$conversationParticipantsHash();

  @override
  String toString() {
    return r'conversationParticipantsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ConversationParticipantModel>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ConversationParticipantModel>> create(Ref ref) {
    final argument = this.argument as String;
    return conversationParticipants(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ConversationParticipantsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$conversationParticipantsHash() =>
    r'7207a467e8dc44d8b7ad381a1645303fc5e6b3b6';

final class ConversationParticipantsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<ConversationParticipantModel>>,
          String
        > {
  ConversationParticipantsFamily._()
    : super(
        retry: null,
        name: r'conversationParticipantsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ConversationParticipantsProvider call(String conversationId) =>
      ConversationParticipantsProvider._(argument: conversationId, from: this);

  @override
  String toString() => r'conversationParticipantsProvider';
}
