import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onelove/shared/api.dart';
import 'package:onelove/shared/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
Api api(Ref ref) => Api(Supabase.instance.client);

/// The signed-in user, or null. Everything below watches it, so switching user drops the old data.
@Riverpod(keepAlive: true)
class UserId extends _$UserId {
  @override
  String? build() {
    final api = ref.watch(apiProvider);
    final changes = api.userIds.listen((id) => state = id);
    ref.onDispose(changes.cancel);
    return api.userId;
  }
}

/// The next step of signing up. Never loads while signed out.
@Riverpod(keepAlive: true)
class Onboarding extends _$Onboarding {
  @override
  Future<OnboardingStep> build() =>
      ref.watch(userIdProvider) == null ? Completer<OnboardingStep>().future : ref.watch(apiProvider).onboardingStep();

  Future<void> setBirthdate(DateTime date) => _next((api) => api.setBirthdate(date));

  Future<void> setConsent(LegalText text, {required bool granted}) async {
    try {
      await _next((api) => api.setConsent(text, granted: granted));
      ref.invalidate(biometricMatchingProvider);
    } on Object {
      ref.invalidate(legalTextProvider(text.kind)); // a newer version may be out
      rethrow;
    }
  }

  Future<void> finishRecording(String videoId) => _next((api) => api.finishRecording(videoId));

  /// Asks again without showing a spinner, for steps that wait on the server.
  Future<void> refresh() => _next((api) => api.onboardingStep());

  Future<void> _next(Future<OnboardingStep> Function(Api api) answer) async {
    final user = ref.read(userIdProvider);
    final step = await answer(ref.read(apiProvider));
    // They may have signed out meanwhile; then this step is not theirs.
    if (ref.read(userIdProvider) == user) state = AsyncData(step);
  }
}

/// Videos are recorded in the app only (decision 003). The web says so.
@Riverpod(keepAlive: true)
bool recordsHere(Ref ref) => !kIsWeb;

@riverpod
Future<LegalText> legalText(Ref ref, String kind) => ref.watch(apiProvider).legalText(kind);

@riverpod
Future<bool> biometricMatching(Ref ref) => _userApi(ref).biometricMatching();

/// [Api] for data that belongs to the signed-in user.
Api _userApi(Ref ref) {
  ref.watch(userIdProvider);
  return ref.watch(apiProvider);
}

@riverpod
Future<List<VideoCard>> likedVideos(Ref ref) => _userApi(ref).likedVideos();

@riverpod
Future<List<ActiveMatch>> myMatches(Ref ref) => _userApi(ref).myMatches();

@riverpod
Future<WaitingLine> waitingLine(Ref ref) => _userApi(ref).waitingLine();

@riverpod
Future<List<MyVideo>> myVideos(Ref ref) => _userApi(ref).myVideos();

@riverpod
Future<MyProfile> myProfile(Ref ref) => _userApi(ref).myProfile();

@Riverpod(keepAlive: true)
class Feed extends _$Feed {
  bool _loading = false;
  bool _reachedEnd = false;

  @override
  Future<List<VideoCard>> build() {
    _loading = _reachedEnd = false;
    return _userApi(ref).feed();
  }

  Future<void> loadMore() async {
    final cards = state.value;
    if (cards == null || _loading || _reachedEnd) return;
    _loading = true;
    try {
      final next = await ref.read(apiProvider).feed(exclude: cards.map((card) => card.userId).toSet());
      // The user may have switched meanwhile; then this page is not theirs.
      if (!ref.mounted || !identical(state.value, cards)) return;
      _reachedEnd = next.isEmpty;
      state = AsyncData([...cards, ...next]);
    } finally {
      _loading = false;
    }
  }
}

/// Likes given or taken back in this session, by video id. Wins over [VideoCard.likedByMe], so the
/// feed and the Likes tab always agree.
@Riverpod(keepAlive: true)
class LikeChanges extends _$LikeChanges {
  final _pending = <String>{};

  @override
  Map<String, bool> build() {
    ref.watch(userIdProvider);
    return {};
  }

  /// Likes or unlikes, showing it right away. Returns the id of the match if one started.
  /// Taps while the previous one is on its way are ignored, so they cannot arrive out of order.
  Future<String?> toggle(VideoCard card) async {
    final id = card.videoId;
    if (!_pending.add(id)) return null;
    final wasLiked = state[id] ?? card.likedByMe;
    state = {...state, id: !wasLiked};
    try {
      final api = ref.read(apiProvider);
      if (wasLiked) {
        await api.unlike(id);
        return null;
      }
      final match = await api.like(id);
      if (match != null) ref.invalidate(myMatchesProvider);
      return match;
    } on Object {
      state = {...state, id: wasLiked};
      rethrow;
    } finally {
      _pending.remove(id);
    }
  }
}

@riverpod
bool isLiked(Ref ref, VideoCard card) =>
    ref.watch(likeChangesProvider.select((changes) => changes[card.videoId])) ?? card.likedByMe;
