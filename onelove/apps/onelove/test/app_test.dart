import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/features/feed/feed_screen.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove_ui/onelove_ui.dart';

import 'fakes.dart';

const _match = ActiveMatch(matchId: 'm1', displayName: 'Laia', age: 29, matchedVideos: 1);

bool _liked(WidgetTester tester, String name) => tester
    .widget<HeartLikeButton>(
      find.descendant(
        of: find.ancestor(of: find.text(name), matching: find.byType(SafeArea)).first,
        matching: find.byType(HeartLikeButton),
      ),
    )
    .liked;

Finder get _heart => find.byType(HeartLikeButton).hitTestable();

Future<void> _swipeUp(WidgetTester tester) async {
  await tester.fling(find.byType(PageView), const Offset(0, -500), 1500);
  await tester.settle();
}

void main() {
  group('signed out', () {
    testWidgets('prod shows the landing page and no way into dev tools', (tester) async {
      await tester.pumpOneLove(FakeApi(), dev: false);
      expect(find.text('Date the real person.'), findsOneWidget);
      expect(find.text('Pick a test user'), findsNothing);
      expect(find.text('Continue with Apple'), findsNothing, reason: 'not set up');
      expect(find.text('Continue with Google'), findsNothing, reason: 'not set up');
    });

    testWidgets('can be reached even when the profile does not load', (tester) async {
      await tester.pumpOneLove(FakeApi(signedInAs: 'marc')..failProfile = true);
      await tester.tap(find.text('Profile'));
      await tester.settle();
      expect(find.text('That didn’t load.'), findsOneWidget);
      await tester.tap(find.text('Sign out'));
      await tester.settle();
      expect(find.text('Date the real person.'), findsOneWidget);
    });

    testWidgets('dev can sign in as a test user, and sign out again', (tester) async {
      final api = FakeApi();
      await tester.pumpOneLove(api);
      await tester.tapText('Pick a test user');
      await tester.tap(find.text('Marc'));
      await tester.settle();
      expect(api.signedInAs, 'user1@onelove.test');
      expect(find.text('Person1, 21'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.settle();
      await tester.tap(find.text('Sign out'));
      await tester.settle();
      expect(find.text('Date the real person.'), findsOneWidget);
    });
  });

  group('feed', () {
    testWidgets('plays only the current video and keeps the next two ready', (tester) async {
      final player = await tester.pumpOneLove(FakeApi(signedInAs: 'marc'));
      expect(player.playingUrls, ['https://videos.test/1.mp4']);
      expect(player.urls.values, hasLength(3));

      await _swipeUp(tester);
      expect(player.playingUrls, ['https://videos.test/2.mp4']);
      await tester.fling(find.byType(PageView), const Offset(0, 500), 1500);
      await tester.settle();
      expect(player.playingUrls, ['https://videos.test/1.mp4'], reason: 'swiping down goes back');
    });

    testWidgets('loads more people without repeating anyone, up to the end', (tester) async {
      await tester.pumpOneLove(FakeApi(signedInAs: 'marc', people: 5));
      for (var n = 1; n <= 5; n++) {
        expect(find.text('Person$n, ${20 + n}'), findsOneWidget);
        await _swipeUp(tester);
      }
      expect(find.text('That’s everyone for now.'), findsOneWidget);
      await tester.tap(find.text('Look again'));
      await tester.settle();
      expect(find.text('Person1, 21'), findsOneWidget);
    });

    testWidgets('stops playing behind another tab', (tester) async {
      final player = await tester.pumpOneLove(FakeApi(signedInAs: 'marc'));
      await tester.tap(find.text('Match'));
      await tester.settle();
      expect(player.playingUrls, isEmpty);
      await tester.tap(find.text('Feed'));
      await tester.settle();
      expect(player.playingUrls, ['https://videos.test/1.mp4']);
    });

    testWidgets('starts over when the app was away longer than video links last', (tester) async {
      final api = FakeApi(signedInAs: 'marc');
      final player = await tester.pumpOneLove(api);
      await _swipeUp(tester);

      Future<void> leaveAndReturn() async {
        for (final state in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(state);
          await tester.pump();
          if (state == AppLifecycleState.hidden) expect(player.playingUrls, isEmpty);
        }
        await tester.settle();
      }

      await leaveAndReturn();
      expect(find.text('Person2, 22'), findsOneWidget, reason: 'a short break changes nothing');

      final linksLast = FeedScreen.linksLast;
      addTearDown(() => FeedScreen.linksLast = linksLast);
      FeedScreen.linksLast = Duration.zero;
      api.calls.clear();
      await leaveAndReturn();
      expect(find.text('Person1, 21'), findsOneWidget);
      expect(player.playingUrls, ['https://videos.test/1.mp4']);
      expect(api.calls.toSet().difference({'view video2'}), isEmpty, reason: 'nobody else was watched');
    });

    testWidgets('reports a view when leaving a video', (tester) async {
      final api = FakeApi(signedInAs: 'marc');
      await tester.pumpOneLove(api);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await _swipeUp(tester);
      expect(api.calls, contains('view video1'));
    });
  });

  group('likes', () {
    testWidgets('can be given and taken back', (tester) async {
      final api = FakeApi(signedInAs: 'marc');
      await tester.pumpOneLove(api);
      await tester.tap(_heart);
      await tester.settle();
      expect(_liked(tester, 'Person1, 21'), isTrue);
      await tester.tap(_heart);
      await tester.settle();
      expect(_liked(tester, 'Person1, 21'), isFalse);
      expect(api.calls.where((call) => call.contains('like')), ['like video1', 'unlike video1']);
    });

    testWidgets('are undone on screen when the server cannot be reached', (tester) async {
      final api = FakeApi(signedInAs: 'marc')..failLikes = true;
      await tester.pumpOneLove(api);
      final report = FlutterError.onError;
      FlutterError.onError = (_) {};
      await tester.tap(_heart);
      await tester.settle();
      FlutterError.onError = report;
      expect(_liked(tester, 'Person1, 21'), isFalse);
      expect(find.text('That didn’t work. Try again.'), findsOneWidget);
    });

    testWidgets('undone in the Likes tab show in the feed too', (tester) async {
      await tester.pumpOneLove(FakeApi(signedInAs: 'marc'));
      await tester.tap(_heart);
      await tester.settle();
      await tester.tap(find.text('Likes'));
      await tester.settle();
      await tester.tap(_heart);
      await tester.settle();
      await tester.tap(find.text('Feed'));
      await tester.settle();
      expect(_liked(tester, 'Person1, 21'), isFalse);
    });
  });

  group('matches', () {
    testWidgets('are celebrated, listed, and can be ended', (tester) async {
      final api = FakeApi(signedInAs: 'marc')..nextMatch = _match;
      final player = await tester.pumpOneLove(api);
      await tester.tap(_heart);
      await tester.settle();
      expect(find.text('It’s a match.'), findsOneWidget);
      expect(find.text('Laia, 29'), findsOneWidget);
      expect(player.playingUrls, isEmpty, reason: 'the feed is covered');

      await tester.tap(find.text('See your match'));
      await tester.settle();
      expect(find.text('Laia, 29'), findsOneWidget);
      expect(find.text('1/1'), findsOneWidget);

      await tester.tap(find.text('End this match'));
      await tester.settle();
      await tester.tap(find.text('Keep it'));
      await tester.settle();
      expect(api.calls, isNot(contains('end m1')));
      await tester.tap(find.text('End this match'));
      await tester.settle();
      await tester.tap(find.text('End match'));
      await tester.settle();
      expect(api.calls, contains('end m1'));
      expect(find.text('Laia, 29'), findsNothing);
    });

    testWidgets('that wait are a number and blurs', (tester) async {
      final api = FakeApi(signedInAs: 'marc')
        ..matches = [_match]
        ..waiting = const WaitingLine(total: 5, blurs: [null, null, null]);
      await tester.pumpOneLove(api);
      await tester.tap(find.text('Match'));
      await tester.settle();
      expect(find.textContaining('5 people liked you back.'), findsOneWidget);
      expect(find.text('+2'), findsOneWidget);
    });
  });

  test('ages change on the birthday', () {
    final now = DateTime.now();
    MyProfile born(DateTime date) => MyProfile(displayName: 'x', birthdate: date, isPremium: false);
    expect(born(DateTime(now.year - 30, now.month, now.day)).age, 30);
    expect(born(DateTime(now.year - 30, now.month, now.day + 1)).age, 29);
  });
}
