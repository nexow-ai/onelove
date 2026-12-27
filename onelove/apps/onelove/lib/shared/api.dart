import 'package:camera/camera.dart' show XFile;
import 'package:http/http.dart' as http;
import 'package:onelove/shared/models.dart';
import 'package:onelove/shared/upload.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Everything the app asks the server. Who is shown, matched or made to wait is decided there.
class Api {
  new(this._client, [http.Client? httpClient]) : _http = httpClient ?? http.Client();

  final SupabaseClient _client;
  final http.Client _http;

  String? get userId => _client.auth.currentUser?.id;
  Stream<String?> get userIds => _client.auth.onAuthStateChange.map((state) => state.session?.user.id);

  /// For the seeded test users only. Everyone else has no password.
  Future<void> signIn(String email, String password) =>
      _client.auth.signInWithPassword(email: email, password: password);

  /// Emails a code, which creates the account if there is none. The answer is the same either way.
  /// False if one was sent less than a minute ago.
  Future<bool> sendCode(String email) =>
      _unless('over_email_send_rate_limit', () => _client.auth.signInWithOtp(email: email));

  /// False if the code is wrong or too old.
  Future<bool> verifyCode(String email, String code) =>
      _unless('otp_expired', () => _client.auth.verifyOTP(email: email, token: code, type: OtpType.email));

  Future<bool> _unless(String code, Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on AuthException catch (error) {
      if (error.code == code) return false;
      rethrow;
    }
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<OnboardingStep> onboardingStep() => _step('get_onboarding_step');

  /// Can be done once. Returns what comes next, like [setConsent].
  Future<OnboardingStep> setBirthdate(DateTime date) =>
      _step('set_birthdate', {'birthdate': date.toIso8601String().substring(0, 10)});

  Future<OnboardingStep> setConsent(LegalText text, {required bool granted}) =>
      _step('set_consent', {'kind': text.kind, 'version': text.version, 'language': text.language, 'granted': granted});

  Future<OnboardingStep> _step(String function, [Map<String, dynamic>? params]) async =>
      OnboardingStep.fromKey(await _client.rpc<String>(function, params: params));

  /// The version in force: `order` puts the newest first. Works signed out too.
  /// ponytail: English only, until the app is translated.
  Future<LegalText> legalText(String kind) async => LegalText.fromJson(
    await _client
        .from('legal_texts')
        .select()
        .eq('kind', kind)
        .eq('language', 'en')
        .order('published_at')
        .limit(1)
        .single(),
  );

  /// Whether this person lets us use their face and voice to suggest people.
  Future<bool> biometricMatching() async {
    final answers = await _client
        .from('consents')
        .select('granted')
        .eq('kind', LegalText.biometricMatching)
        .order('id')
        .limit(1);
    return answers.isNotEmpty && answers.single['granted'] as bool;
  }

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

  /// A new recording, and the two words to say in it.
  Future<({String videoId, List<String> words})> startRecording() async {
    final row = (await _rows('start_recording')).single;
    return (videoId: row['video_id'] as String, words: (row['words'] as List<dynamic>).cast<String>());
  }

  /// Into the private `raw` bucket, at the place start_recording reserved.
  Future<void> uploadRecording(String videoId, XFile file, {void Function(double done)? onProgress}) => uploadResumable(
    _http,
    endpoint: Uri.parse('${_client.storage.url}/upload/resumable'),
    headers: {..._client.storage.headers, 'Authorization': 'Bearer ${_client.auth.currentSession!.accessToken}'},
    bucket: 'raw',
    objectName: '${_client.auth.currentUser!.id}/$videoId.mp4',
    file: file,
    onProgress: onProgress,
  );

  Future<OnboardingStep> finishRecording(String videoId) => _step('finish_recording', {'video_id': videoId});

  Future<List<Map<String, dynamic>>> _rows(String function, [Map<String, dynamic>? params]) async =>
      (await _client.rpc<List<dynamic>>(function, params: params)).cast<Map<String, dynamic>>();
}
