import 'package:onelove/shared/models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Everything the app asks the server. Who is shown, matched or made to wait is decided there.
class Api {
  new(this._client);

  final SupabaseClient _client;

  String? get userId => _client.auth.currentUser?.id;
  Stream<String?> get userIds => _client.auth.onAuthStateChange.map((state) => state.session?.user.id);

  Future<void> signIn(String email, String password) =>
      _client.auth.signInWithPassword(email: email, password: password);
  Future<void> signOut() => _client.auth.signOut();

  /// The next people in the fair queue. [exclude]: people already loaded.
  Future<List<VideoCard>> feed({Iterable<String> exclude = const []}) async =>
      (await _rows('get_feed', {'exclude': exclude.toList()})).map(VideoCard.fromJson).toList();

  Future<List<VideoCard>> likedVideos() async => (await _rows('get_liked_videos')).map(VideoCard.fromJson).toList();

  Future<List<ActiveMatch>> myMatches() async => (await _rows('get_my_matches')).map(ActiveMatch.fromJson).toList();

  Future<WaitingLine> waitingLine() async => WaitingLine.fromJson((await _rows('get_waiting_line')).single);

  Future<List<MyVideo>> myVideos() async => (await _rows('get_my_videos')).map(MyVideo.fromJson).toList();

  Future<MyProfile> myProfile() async =>
      MyProfile.fromJson(await _client.from('profiles').select().eq('id', userId!).single());

  /// The server ignores views that are too short.
  Future<void> recordView(String videoId, Duration watched) =>
      _client.rpc<void>('record_view', params: {'video_id': videoId, 'watched_ms': watched.inMilliseconds});

  /// Returns the id of the match if this like started one.
  Future<String?> like(String videoId) => _client.rpc<String?>('like_video', params: {'video_id': videoId});

  Future<void> unlike(String videoId) => _client.rpc<void>('unlike_video', params: {'video_id': videoId});

  Future<void> endMatch(String matchId) => _client.rpc<void>('end_match', params: {'match_id': matchId});

  /// Calls a function and adds a signed `video_url` and `poster_url` next to the storage paths.
  Future<List<Map<String, dynamic>>> _rows(String function, [Map<String, dynamic>? params]) async {
    final rows = (await _client.rpc<List<dynamic>>(function, params: params)).cast<Map<String, dynamic>>();
    const media = {'video_path': 'video_url', 'poster_path': 'poster_url'};
    final paths = {
      for (final row in rows)
        for (final key in media.keys) ?row[key] as String?,
    };
    if (paths.isEmpty) return rows;

    final signed = await _client.storage.from('videos').createSignedUrlsResult(paths.toList(), 3600);
    final urls = {for (final file in signed.whereType<SignedUrlSuccess>()) file.path: file.signedUrl};
    return [
      for (final row in rows) {...row, for (final MapEntry(:key, :value) in media.entries) value: urls[row[key]]},
    ];
  }
}
