import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/features/likes/like_button.dart';
import 'package:onelove/shared/api.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove/shared/widgets.dart';
import 'package:onelove_ui/onelove_ui.dart';
import 'package:video_player/video_player.dart';

/// Full-screen videos, one per page. Swipe up for the next person, down to go back.
class FeedScreen extends ConsumerStatefulWidget {
  const new({super.key});

  /// Video links stop working after an hour. Coming back to the app later than this loads the feed again.
  @visibleForTesting
  static Duration linksLast = const Duration(minutes: 50);

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _pages = PageController();
  final _players = <String, VideoPlayerController>{}; // by video id
  final _watched = Stopwatch(); // the current video, while it plays
  late final Api _api; // ref is gone in dispose
  late final AppLifecycleListener _lifecycle;

  List<VideoCard> _cards = [];
  DateTime _loadedAt = DateTime.now();
  int _index = 0;
  bool _tabVisible = true;
  bool _appVisible = true;
  bool _paused = false;
  bool _muted = kIsWeb; // browsers only autoplay without sound

  VideoCard? get _current => _index < _cards.length ? _cards[_index] : null;

  @override
  void initState() {
    super.initState();
    _api = ref.read(apiProvider);
    _lifecycle = AppLifecycleListener(
      onHide: () => _setVisible(app: false),
      onShow: () {
        _setVisible(app: true);
        if (_cards.isNotEmpty && DateTime.now().difference(_loadedAt) >= FeedScreen.linksLast) unawaited(_startOver());
      },
    );
    ref.listenManual(feedProvider, fireImmediately: true, (_, feed) {
      if (feed.value case final cards?) _onCards(cards);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off while another tab or the "It's a match" screen covers the feed.
    _setVisible(tab: TickerMode.valuesOf(context).enabled);
  }

  @override
  void dispose() {
    _sendView();
    _lifecycle.dispose();
    _pages.dispose();
    for (final player in _players.values) {
      unawaited(player.dispose());
    }
    super.dispose();
  }

  void _onCards(List<VideoCard> cards) {
    if (identical(cards, _cards)) return; // a refetch started; these are still the old ones
    _cards = cards;
    _loadedAt = DateTime.now();
    _updatePlayers();
  }

  Future<void> _startOver() async {
    final cards = await attempt(context, () => ref.refresh(feedProvider.future));
    if (cards == null || !mounted || !_pages.hasClients) return;
    _watched.reset(); // that time belongs to someone in the old list
    _pages.jumpToPage(0);
  }

  void _onPage(int index) {
    _sendView();
    _watched.reset();
    setState(() {
      _index = index;
      _paused = false;
    });
    _updatePlayers();
    if (index >= _cards.length - 3) {
      // A failed page is tried again on the next swipe.
      unawaited(ref.read(feedProvider.notifier).loadMore().catchError((Object _) {}));
    }
  }

  void _setVisible({bool? tab, bool? app}) {
    final before = _tabVisible && _appVisible;
    _tabVisible = tab ?? _tabVisible;
    _appVisible = app ?? _appVisible;
    if (before && !(_tabVisible && _appVisible)) _sendView();
    _playCurrent();
  }

  /// Tells the server how long the current video has been watched. Losing one doesn't matter.
  void _sendView() {
    final card = _current;
    if (card == null || _watched.elapsed == Duration.zero) return;
    unawaited(_api.recordView(card.videoId, _watched.elapsed).catchError((Object _) {}));
  }

  /// Keeps players for the previous, current and next two videos.
  void _updatePlayers() {
    final wanted = {
      for (var i = _index - 1; i <= _index + 2; i++)
        if (i >= 0 && i < _cards.length) _cards[i].videoId: _cards[i].videoUrl,
    };
    _players.removeWhere((id, player) {
      if (wanted.containsKey(id)) return false;
      unawaited(player.dispose());
      return true;
    });
    for (final MapEntry(key: id, value: url) in wanted.entries) {
      if (!_players.containsKey(id)) unawaited(_load(id, url));
    }
    _playCurrent();
  }

  Future<void> _load(String id, String url) async {
    final player = _players[id] = VideoPlayerController.networkUrl(Uri.parse(url));
    try {
      await player.initialize();
      if (_players[id] != player) return; // swiped far away meanwhile
      await player.setLooping(true);
      await player.setVolume(_muted ? 0 : 1);
    } on Object catch (error) {
      debugPrint('Video $id did not load: $error'); // its poster stays on screen
      return;
    }
    if (!mounted) return;
    setState(() {});
    _playCurrent();
  }

  void _playCurrent() {
    final shouldPlay = _tabVisible && _appVisible && !_paused;
    var playing = false;
    for (final MapEntry(key: id, value: player) in _players.entries) {
      if (!player.value.isInitialized) continue;
      if (shouldPlay && id == _current?.videoId) {
        playing = true;
        unawaited(player.play());
      } else {
        unawaited(player.pause());
      }
    }
    playing ? _watched.start() : _watched.stop();
  }

  void _toggleSound() {
    setState(() => _muted = !_muted);
    for (final player in _players.values) {
      unawaited(player.setVolume(_muted ? 0 : 1));
    }
  }

  void _turnPage(int by) {
    _pages.animateToPage(
      (_index + by).clamp(0, _cards.length),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AsyncBody(
        value: ref.watch(feedProvider),
        onRetry: () => ref.invalidate(feedProvider),
        builder: (cards) => CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowDown): () => _turnPage(1),
            const SingleActivator(LogicalKeyboardKey.arrowUp): () => _turnPage(-1),
          },
          child: Focus(
            autofocus: true,
            child: PageView.builder(
              controller: _pages,
              scrollDirection: Axis.vertical,
              onPageChanged: _onPage,
              itemCount: cards.length + 1,
              itemBuilder: (_, index) => index == cards.length
                  ? Message(
                      title: 'That’s everyone for now.',
                      text: 'New people join every day.',
                      action: StickerButton(label: 'Look again', color: OLColors.lime, onPressed: _startOver),
                    )
                  : _Page(
                      card: cards[index],
                      player: _players[cards[index].videoId],
                      paused: _paused && index == _index,
                      muted: _muted,
                      onTap: () {
                        setState(() => _paused = !_paused);
                        _playCurrent();
                      },
                      onToggleSound: _toggleSound,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const new({
    required this.card,
    required this.player,
    required this.paused,
    required this.muted,
    required this.onTap,
    required this.onToggleSound,
  });

  final VideoCard card;
  final VideoPlayerController? player;
  final bool paused;
  final bool muted;
  final VoidCallback onTap;
  final VoidCallback onToggleSound;

  @override
  Widget build(BuildContext context) {
    final about = [if (card.distanceKm case final km?) '$km km', ?card.job].join(' · ');
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          label: 'Video of ${card.displayName}, ${card.age}',
          button: true,
          hint: paused ? 'Play' : 'Pause',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: _Video(posterUrl: card.posterUrl, player: player),
          ),
        ),
        if (paused) const IgnorePointer(child: Icon(Icons.play_arrow_rounded, size: 96, color: OLColors.white)),
        // Keeps the text readable on bright videos.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.2, 0.5, 1],
                colors: [Color(0x99111111), Colors.transparent, Colors.transparent, Color(0x99111111)],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Text('for you', style: OLText.ui(20, weight: 800, color: OLColors.white)),
                    ),
                    const FairQueueChip(),
                    IconButton(
                      onPressed: onToggleSound,
                      tooltip: muted ? 'Turn sound on' : 'Turn sound off',
                      color: OLColors.white,
                      icon: Icon(muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
                    ),
                  ],
                ),
                const Spacer(),
                StickerTag('${card.displayName}, ${card.age}', size: 24),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (about.isNotEmpty) StickerChip(about, tilt: 2),
                    for (final interest in card.interests.take(2)) StickerChip(interest, tilt: -1),
                    const RecordedLiveBadge(),
                  ],
                ),
                const SizedBox(height: 12),
                Center(child: LikeButton(card)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Video extends StatelessWidget {
  const new({required this.posterUrl, required this.player});

  final String posterUrl;
  final VideoPlayerController? player;

  @override
  Widget build(BuildContext context) {
    final player = this.player;
    if (player == null || !player.value.isInitialized) return Poster(posterUrl);
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox.fromSize(size: player.value.size, child: VideoPlayer(player)),
    );
  }
}
