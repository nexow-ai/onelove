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
