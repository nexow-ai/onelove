import 'dart:async';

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
  new({this.signedInAs, this.people = 6});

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
  @override
  Future<List<MyVideo>> myVideos() async => [
    const MyVideo(videoId: 'mine', status: 'ready', views: 60, likes: 30, score: 5),
  ];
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

extension PumpApp on WidgetTester {
  /// Starts the dev app on a phone-sized screen.
  Future<FakeVideoPlayer> pumpOneLove(FakeApi api, {bool dev = true}) async {
    view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
    final player = FakeVideoPlayer();
    VideoPlayerPlatform.instance = player;
    await pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          apiProvider.overrideWithValue(api),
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

  /// pumpAndSettle never returns while a video plays: its position is polled on a timer.
  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await pump(const Duration(milliseconds: 50));
    }
  }
}
