import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:onelove/shared/models.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// From env/*.json. Client IDs are public. Empty hides the button.
const _googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
const _googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

/// Apple returns to a public https address only, so it can't work against the local server.
const _appleSignIn = bool.fromEnvironment('APPLE_SIGN_IN');

enum SignInProvider { apple, google }

bool get _iOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

/// Everything the app asks the server. Who is shown, matched or made to wait is decided there.
class Api {
  new(this._client);

  final SupabaseClient _client;

  String? get userId => _client.auth.currentUser?.id;
  Stream<String?> get userIds => _client.auth.onAuthStateChange.map((state) => state.session?.user.id);

  /// The buttons to show, as configured for this build.
  Set<SignInProvider> get signInProviders => {
    if (_appleSignIn) SignInProvider.apple,
    if (_googleWebClientId.isNotEmpty && (!_iOS || _googleIosClientId.isNotEmpty)) SignInProvider.google,
  };

  /// Signs in or up. Does nothing if the person cancels.
  /// The phone's own sheet where there is one, otherwise the provider's page in the browser.
  Future<void> signInWith(SignInProvider provider) async {
    try {
      await switch (provider) {
        SignInProvider.google when !kIsWeb => _signInWithGoogle(),
        SignInProvider.apple when _iOS => _signInWithApple(),
        _ => _client.auth.signInWithOAuth(
          provider == SignInProvider.apple ? OAuthProvider.apple : OAuthProvider.google,
          // Comes back to the app through the intent filter in AndroidManifest.xml.
          redirectTo: kIsWeb ? Uri.base.origin : 'ai.nexow.onelove${appFlavor == 'dev' ? '.dev' : ''}://sign-in',
          authScreenLaunchMode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
        ),
      };
    } on GoogleSignInException catch (error) {
      if (error.code != GoogleSignInExceptionCode.canceled) rethrow;
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code != AuthorizationErrorCode.canceled) rethrow;
    }
  }

  /// The nonce makes a stolen ID token useless to anyone else. Supabase gets it raw, the provider hashed.
  /// ponytail: one nonce per app run for Google, because its package can only be set up once.
  String? _googleNonce;

  Future<void> _signInWithGoogle() async {
    final google = GoogleSignIn.instance;
    if (_googleNonce == null) {
      final nonce = _client.auth.generateRawNonce();
      await google.initialize(
        clientId: _iOS ? _googleIosClientId : null,
        serverClientId: _googleWebClientId,
        nonce: _sha256(nonce),
      );
      _googleNonce = nonce;
    }
    final account = await google.authenticate();
    await _client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: account.authentication.idToken ?? (throw StateError('Google sent no ID token')),
      nonce: _googleNonce,
    );
  }

  Future<void> _signInWithApple() async {
    final nonce = _client.auth.generateRawNonce();
    // Only the email address: the name comes from the person's video.
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [AppleIDAuthorizationScopes.email],
      nonce: _sha256(nonce),
    );
    await _client.auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: credential.identityToken ?? (throw StateError('Apple sent no ID token')),
      nonce: nonce,
    );
  }

  static String _sha256(String text) => sha256.convert(utf8.encode(text)).toString();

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
