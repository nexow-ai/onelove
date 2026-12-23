// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(api)
final apiProvider = ApiProvider._();

final class ApiProvider extends $FunctionalProvider<Api, Api, Api> with $Provider<Api> {
  ApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiHash();

  @$internal
  @override
  $ProviderElement<Api> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Api create(Ref ref) {
    return api(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Api value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<Api>(value));
  }
}

String _$apiHash() => r'1376ab82f4b56df3b9c0e49d9b64da712299fa32';

/// The signed-in user, or null. Everything below watches it, so switching user drops the old data.

@ProviderFor(UserId)
final userIdProvider = UserIdProvider._();

/// The signed-in user, or null. Everything below watches it, so switching user drops the old data.
final class UserIdProvider extends $NotifierProvider<UserId, String?> {
  /// The signed-in user, or null. Everything below watches it, so switching user drops the old data.
  UserIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userIdHash();

  @$internal
  @override
  UserId create() => UserId();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<String?>(value));
  }
}

String _$userIdHash() => r'3ac58d1b05adc598b3b246bf3b1da32d6851b153';

/// The signed-in user, or null. Everything below watches it, so switching user drops the old data.

abstract class _$UserId extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<String?, String?>, String?, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

/// The next step of signing up. Never loads while signed out.

@ProviderFor(Onboarding)
final onboardingProvider = OnboardingProvider._();

/// The next step of signing up. Never loads while signed out.
final class OnboardingProvider extends $AsyncNotifierProvider<Onboarding, OnboardingStep> {
  /// The next step of signing up. Never loads while signed out.
  OnboardingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingHash();

  @$internal
  @override
  Onboarding create() => Onboarding();
}

String _$onboardingHash() => r'ba2bfcea2d09d703e03a174c80be09504919f371';

/// The next step of signing up. Never loads while signed out.

abstract class _$Onboarding extends $AsyncNotifier<OnboardingStep> {
  FutureOr<OnboardingStep> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<OnboardingStep>, OnboardingStep>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<OnboardingStep>, OnboardingStep>,
              AsyncValue<OnboardingStep>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Videos are recorded in the app only (decision 003). The web says so.

@ProviderFor(recordsHere)
final recordsHereProvider = RecordsHereProvider._();

/// Videos are recorded in the app only (decision 003). The web says so.

final class RecordsHereProvider extends $FunctionalProvider<bool, bool, bool> with $Provider<bool> {
  /// Videos are recorded in the app only (decision 003). The web says so.
  RecordsHereProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recordsHereProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recordsHereHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return recordsHere(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<bool>(value));
  }
}

String _$recordsHereHash() => r'edc3bfb295dfbedce1204bfe686db99cba7bf1ca';

@ProviderFor(legalText)
final legalTextProvider = LegalTextFamily._();

final class LegalTextProvider extends $FunctionalProvider<AsyncValue<LegalText>, LegalText, FutureOr<LegalText>>
    with $FutureModifier<LegalText>, $FutureProvider<LegalText> {
  LegalTextProvider._({required LegalTextFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'legalTextProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$legalTextHash();

  @override
  String toString() {
    return r'legalTextProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<LegalText> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<LegalText> create(Ref ref) {
    final argument = this.argument as String;
    return legalText(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LegalTextProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$legalTextHash() => r'b6112d6f5875f6c5336f45d3066a5658b73aaabd';

final class LegalTextFamily extends $Family with $FunctionalFamilyOverride<FutureOr<LegalText>, String> {
  LegalTextFamily._()
    : super(
        retry: null,
        name: r'legalTextProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LegalTextProvider call(String kind) => LegalTextProvider._(argument: kind, from: this);

  @override
  String toString() => r'legalTextProvider';
}

@ProviderFor(biometricMatching)
final biometricMatchingProvider = BiometricMatchingProvider._();

final class BiometricMatchingProvider extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  BiometricMatchingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'biometricMatchingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$biometricMatchingHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return biometricMatching(ref);
  }
}

String _$biometricMatchingHash() => r'18221654011993f81dd95f555f363940fb06b175';

@ProviderFor(likedVideos)
final likedVideosProvider = LikedVideosProvider._();

final class LikedVideosProvider
    extends $FunctionalProvider<AsyncValue<List<VideoCard>>, List<VideoCard>, FutureOr<List<VideoCard>>>
    with $FutureModifier<List<VideoCard>>, $FutureProvider<List<VideoCard>> {
  LikedVideosProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'likedVideosProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$likedVideosHash();

  @$internal
  @override
  $FutureProviderElement<List<VideoCard>> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<VideoCard>> create(Ref ref) {
    return likedVideos(ref);
  }
}

String _$likedVideosHash() => r'f1d366c00b80a0d538e4a280891859a76a8405bc';

@ProviderFor(myMatches)
final myMatchesProvider = MyMatchesProvider._();

final class MyMatchesProvider
    extends $FunctionalProvider<AsyncValue<List<ActiveMatch>>, List<ActiveMatch>, FutureOr<List<ActiveMatch>>>
    with $FutureModifier<List<ActiveMatch>>, $FutureProvider<List<ActiveMatch>> {
  MyMatchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myMatchesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myMatchesHash();

  @$internal
  @override
  $FutureProviderElement<List<ActiveMatch>> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ActiveMatch>> create(Ref ref) {
    return myMatches(ref);
  }
}

String _$myMatchesHash() => r'a0d7c5857bfa2c13ca3e7b650fc36ea7d276c13e';

@ProviderFor(waitingLine)
final waitingLineProvider = WaitingLineProvider._();

final class WaitingLineProvider extends $FunctionalProvider<AsyncValue<WaitingLine>, WaitingLine, FutureOr<WaitingLine>>
    with $FutureModifier<WaitingLine>, $FutureProvider<WaitingLine> {
  WaitingLineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'waitingLineProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$waitingLineHash();

  @$internal
  @override
  $FutureProviderElement<WaitingLine> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<WaitingLine> create(Ref ref) {
    return waitingLine(ref);
  }
}

String _$waitingLineHash() => r'37b096ac738a6f3f1efe00b82020a5b0f1014b28';

@ProviderFor(myVideos)
final myVideosProvider = MyVideosProvider._();

final class MyVideosProvider
    extends $FunctionalProvider<AsyncValue<List<MyVideo>>, List<MyVideo>, FutureOr<List<MyVideo>>>
    with $FutureModifier<List<MyVideo>>, $FutureProvider<List<MyVideo>> {
  MyVideosProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myVideosProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myVideosHash();

  @$internal
  @override
  $FutureProviderElement<List<MyVideo>> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MyVideo>> create(Ref ref) {
    return myVideos(ref);
  }
}

String _$myVideosHash() => r'5342405cfb2a53bf7ddf4b699fe6902af69c320d';

@ProviderFor(myProfile)
final myProfileProvider = MyProfileProvider._();

final class MyProfileProvider extends $FunctionalProvider<AsyncValue<MyProfile>, MyProfile, FutureOr<MyProfile>>
    with $FutureModifier<MyProfile>, $FutureProvider<MyProfile> {
  MyProfileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myProfileProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myProfileHash();

  @$internal
  @override
  $FutureProviderElement<MyProfile> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<MyProfile> create(Ref ref) {
    return myProfile(ref);
  }
}

String _$myProfileHash() => r'3b7f0721d7e89d8c4b1fb87bed8bfc6210f14848';

@ProviderFor(Feed)
final feedProvider = FeedProvider._();

final class FeedProvider extends $AsyncNotifierProvider<Feed, List<VideoCard>> {
  FeedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedHash();

  @$internal
  @override
  Feed create() => Feed();
}

String _$feedHash() => r'43e33d39118d80fd1dd115fb08642fa1de95e53a';

abstract class _$Feed extends $AsyncNotifier<List<VideoCard>> {
  FutureOr<List<VideoCard>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<VideoCard>>, List<VideoCard>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<VideoCard>>, List<VideoCard>>,
              AsyncValue<List<VideoCard>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Likes given or taken back in this session, by video id. Wins over [VideoCard.likedByMe], so the
/// feed and the Likes tab always agree.

@ProviderFor(LikeChanges)
final likeChangesProvider = LikeChangesProvider._();

/// Likes given or taken back in this session, by video id. Wins over [VideoCard.likedByMe], so the
/// feed and the Likes tab always agree.
final class LikeChangesProvider extends $NotifierProvider<LikeChanges, Map<String, bool>> {
  /// Likes given or taken back in this session, by video id. Wins over [VideoCard.likedByMe], so the
  /// feed and the Likes tab always agree.
  LikeChangesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'likeChangesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$likeChangesHash();

  @$internal
  @override
  LikeChanges create() => LikeChanges();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, bool> value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<Map<String, bool>>(value));
  }
}

String _$likeChangesHash() => r'75580037d10c580415a6a6bd830c2491e2191e21';

/// Likes given or taken back in this session, by video id. Wins over [VideoCard.likedByMe], so the
/// feed and the Likes tab always agree.

abstract class _$LikeChanges extends $Notifier<Map<String, bool>> {
  Map<String, bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<String, bool>, Map<String, bool>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, bool>, Map<String, bool>>,
              Map<String, bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(isLiked)
final isLikedProvider = IsLikedFamily._();

final class IsLikedProvider extends $FunctionalProvider<bool, bool, bool> with $Provider<bool> {
  IsLikedProvider._({required IsLikedFamily super.from, required VideoCard super.argument})
    : super(
        retry: null,
        name: r'isLikedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isLikedHash();

  @override
  String toString() {
    return r'isLikedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as VideoCard;
    return isLiked(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<bool>(value));
  }

  @override
  bool operator ==(Object other) {
    return other is IsLikedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isLikedHash() => r'8798ab2d46588808b247b7b6d12810f8988a321d';

final class IsLikedFamily extends $Family with $FunctionalFamilyOverride<bool, VideoCard> {
  IsLikedFamily._()
    : super(
        retry: null,
        name: r'isLikedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  IsLikedProvider call(VideoCard card) => IsLikedProvider._(argument: card, from: this);

  @override
  String toString() => r'isLikedProvider';
}
