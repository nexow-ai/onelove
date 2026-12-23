import 'dart:async';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:onelove/app/app.dart';
import 'package:onelove/app/router.dart';
import 'package:onelove/dev/gallery_screen.dart';
import 'package:onelove/dev/sign_in_screen.dart';
import 'package:onelove/shared/api.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove/shared/providers.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

VideoCard card(int n, {bool liked = false}) => VideoCard(
  videoId: 'video$n',
  userId: 'person$n',
  displayName: 'Person$n',
  age: 20 + n,
  videoUrl: 'https://videos.test/$n.mp4',
  posterUrl: 'https://videos.test/$n.jpg',
  likedByMe: liked,
);

/// The server, as far as the app can see it.
class FakeApi implements Api {
  new({this.signedInAs, this.people = 6, this.step = OnboardingStep.done});

  /// Where the signed-in person is in signing up.
  OnboardingStep step;
  bool failStep = false;

  /// What they answered, as "kind version yes" or "kind version no".
  final consents = <String>[];
  String textVersion = 'v1';

  String? signedInAs;

  /// How many people the feed has in total. It serves three at a time.
  int people;

  /// The next like starts this match.
  ActiveMatch? nextMatch;
  bool failLikes = false;
  bool failProfile = false;

  List<ActiveMatch> matches = [];
  WaitingLine waiting = const WaitingLine(total: 0);
  final calls = <String>[];
  final _users = StreamController<String?>.broadcast();

  @override
  String? get userId => signedInAs;
  @override
  Stream<String?> get userIds => _users.stream;

  @override
  Future<void> signIn(String email, String password) async => _users.add(signedInAs = email);
  @override
  Future<void> signOut() async => _users.add(signedInAs = null);

  @override
  Future<bool> sendCode(String email) async {
    calls.add('code to $email');
    return email != 'again@onelove.test';
  }

  @override
  Future<bool> verifyCode(String email, String code) async {
    if (code != '123456') return false;
    _users.add(signedInAs = email);
    return true;
  }

  @override
  Future<OnboardingStep> onboardingStep() async => failStep ? throw Exception('offline') : step;

  @override
  Future<OnboardingStep> setBirthdate(DateTime date) async {
    calls.add('born ${date.year}-${date.month}-${date.day}');
    return step = ageToday(date) < 18 ? OnboardingStep.tooYoung : OnboardingStep.terms;
  }

  @override
  Future<OnboardingStep> setConsent(LegalText text, {required bool granted}) async {
    if (text.version != textVersion) throw Exception('not the current version');
    consents.add('${text.kind} ${text.version} ${granted ? 'yes' : 'no'}');
    if (step == OnboardingStep.done) return step;
    return step = switch (text.kind) {
      LegalText.privacy => OnboardingStep.biometricMatching,
      LegalText.biometricMatching => OnboardingStep.recording,
      _ => step,
    };
  }

  @override
  Future<LegalText> legalText(String kind) async =>
      LegalText(kind: kind, version: textVersion, language: 'en', body: '# About $kind\nText of $kind.');

  @override
  Future<bool> biometricMatching() async => consents
      .lastWhere((answer) => answer.startsWith(LegalText.biometricMatching), orElse: () => 'no')
      .endsWith('yes');

  @override
  Future<List<VideoCard>> feed({Iterable<String> exclude = const []}) async => [
    for (var n = 1; n <= people; n++)
      if (!exclude.contains('person$n')) card(n),
  ].take(3).toList();

  @override
  Future<String?> like(String videoId) async {
    calls.add('like $videoId');
    if (failLikes) throw Exception('offline');
    final match = nextMatch;
    if (match == null) return null;
    matches = [...matches, match];
    return match.matchId;
  }

  @override
  Future<void> unlike(String videoId) async => calls.add('unlike $videoId');
  @override
  Future<void> recordView(String videoId, Duration watched) async => calls.add('view $videoId');
  @override
  Future<void> endMatch(String matchId) async {
    calls.add('end $matchId');
    matches = [];
  }

  @override
  Future<List<VideoCard>> likedVideos() async => [card(1, liked: true)];
  @override
  Future<List<ActiveMatch>> myMatches() async => matches;
  @override
  Future<WaitingLine> waitingLine() async => waiting;

  /// Newest first, as the server sends them.
  List<MyVideo> videos = [const MyVideo(videoId: 'mine', status: 'ready', views: 60, likes: 30, score: 5)];
  @override
  Future<List<MyVideo>> myVideos() async => videos;

  bool failUpload = false;
  @override
  Future<({String videoId, List<String> words})> startRecording() async {
    calls.add('start recording');
    return (videoId: 'take${calls.length}', words: ['piano', 'cactus']);
  }

  @override
  Future<void> uploadRecording(String videoId, XFile file, {void Function(double done)? onProgress}) async {
    calls.add('upload $videoId');
    if (failUpload) throw Exception('offline');
    onProgress?.call(1);
  }

  @override
  Future<OnboardingStep> finishRecording(String videoId) async {
    calls.add('finish $videoId');
    return step = OnboardingStep.processing;
  }

  @override
  Future<MyProfile> myProfile() async => failProfile
      ? throw Exception('no profile')
      : MyProfile(displayName: 'Marc', birthdate: DateTime(1995), isPremium: false, city: 'Barcelona');
}

/// Every video loads at once and lasts four seconds. Remembers which ones play.
class FakeVideoPlayer extends VideoPlayerPlatform {
  final urls = <int, String>{};
  final playing = <int>{};
  int _nextId = 0;

  List<String> get playingUrls => [for (final id in playing) urls[id]!];

  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    urls[_nextId] = options.dataSource.uri!;
    return _nextId++;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(
    VideoEvent(eventType: VideoEventType.initialized, duration: const Duration(seconds: 4), size: const Size(540, 960)),
  );
  @override
  Future<void> play(int playerId) async => playing.add(playerId);
  @override
  Future<void> pause(int playerId) async => playing.remove(playerId);
  @override
  Future<void> dispose(int playerId) async {
    playing.remove(playerId);
    urls.remove(playerId);
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Widget buildViewWithOptions(VideoViewOptions options) => const SizedBox.expand();
}

/// A front camera. Recording takes no time; the file it hands back doesn't exist.
class FakeCamera extends CameraPlatform {
  new({this.denied = false});

  final bool denied;
  bool recording = false;

  @override
  Future<List<CameraDescription>> availableCameras() async => const [
    CameraDescription(name: 'front', lensDirection: CameraLensDirection.front, sensorOrientation: 270),
  ];
  @override
  Future<int> createCameraWithSettings(CameraDescription cameraDescription, MediaSettings mediaSettings) async => 1;
  @override
  Future<void> initializeCamera(int cameraId, {ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown}) async {
    if (denied) throw PlatformException(code: 'CameraAccessDenied');
  }

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) =>
      Stream.value(const CameraInitializedEvent(1, 720, 1280, ExposureMode.auto, false, FocusMode.auto, false));
  @override
  Stream<CameraErrorEvent> onCameraError(int cameraId) => Completer<CameraErrorEvent>().future.asStream(); // never fails
  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() => const Stream.empty();
  @override
  Future<void> startVideoCapturing(VideoCaptureOptions options) async => recording = true;
  @override
  Future<XFile> stopVideoRecording(int cameraId) async {
    recording = false;
    return XFile('/nonexistent/take.mp4');
  }

  @override
  Widget buildPreview(int cameraId) => const SizedBox.expand();
  @override
  Future<void> dispose(int cameraId) async {}
}

extension PumpApp on WidgetTester {
  /// Starts the dev app on a phone-sized screen.
  Future<FakeVideoPlayer> pumpOneLove(
    FakeApi api, {
    bool dev = true,
    FakeCamera? camera,
    bool recordsHere = true,
  }) async {
    view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
    final player = FakeVideoPlayer();
    VideoPlayerPlatform.instance = player;
    CameraPlatform.instance = camera ?? FakeCamera();
    await pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          apiProvider.overrideWithValue(api),
          recordsHereProvider.overrideWithValue(recordsHere),
          if (dev)
            devRoutesProvider.overrideWithValue([
              GoRoute(path: '/dev/sign-in', builder: (_, _) => const DevSignInScreen()),
              GoRoute(path: '/dev/gallery', builder: (_, _) => const GalleryScreen()),
            ]),
        ],
        child: const OneLoveApp(),
      ),
    );
    await settle();
    return player;
  }

  Future<void> tapText(String label) async {
    await ensureVisible(find.text(label));
    await tap(find.text(label));
    await settle();
  }

  /// pumpAndSettle never returns while a video plays: its position is polled on a timer.
  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await pump(const Duration(milliseconds: 50));
    }
  }
}
