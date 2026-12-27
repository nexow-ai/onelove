import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove_ui/onelove_ui.dart';

import 'fakes.dart';

extension on WidgetTester {
  bool enabled(String label) => widget<StickerButton>(find.widgetWithText(StickerButton, label)).onPressed != null;

  /// Starts recording without letting time pass, so the clock reads exactly what each test waits.
  Future<void> startRecording() async {
    await tap(find.text('Record'));
    await pump();
  }
}

void main() {
  testWidgets('a video is recorded with both words on screen, looked at, and sent', (tester) async {
    final api = FakeApi(signedInAs: 'ona', step: OnboardingStep.recording);
    final camera = FakeCamera();
    await tester.pumpOneLove(api, camera: camera);
    await tester.tapText('Record');
    expect(find.text('Press Record to get your two words. Say both of them in your video.'), findsOneWidget);

    await tester.startRecording();
    expect(camera.recording, isTrue);
    expect(find.text('piano'), findsOneWidget);
    expect(find.text('cactus'), findsOneWidget);

    await tester.pump(const Duration(seconds: 19));
    expect(tester.enabled('Stop in 1 s'), isFalse);
    await tester.pump(const Duration(seconds: 1));
    await tester.tapText('Stop');
    expect(camera.recording, isFalse);
    expect(find.text('piano'), findsOneWidget, reason: 'the words stay while looking back');

    // Same words and the same place on the server: no second recording counted today.
    await tester.tapText('Record again');
    await tester.startRecording();
    await tester.pump(const Duration(seconds: 20));
    await tester.tapText('Stop');
    await tester.tapText('Send');

    expect(api.calls, ['start recording', 'upload take1', 'finish take1']);
    expect(find.text('We’re checking your video'), findsOneWidget);
  });

  testWidgets('stops by itself at two minutes', (tester) async {
    final camera = FakeCamera();
    await tester.pumpOneLove(
      FakeApi(signedInAs: 'ona', step: OnboardingStep.recording),
      camera: camera,
    );
    await tester.tapText('Record');
    await tester.startRecording();
    await tester.pump(const Duration(seconds: 120));
    await tester.settle();
    expect(camera.recording, isFalse);
    expect(find.text('Send'), findsOneWidget);
  });

  testWidgets('a failed send can be tried again, and a new take gets new words', (tester) async {
    final api = FakeApi(signedInAs: 'ona', step: OnboardingStep.recording)..failUpload = true;
    await tester.pumpOneLove(api);
    await tester.tapText('Record');
    await tester.startRecording();
    await tester.pump(const Duration(seconds: 20));
    await tester.tapText('Stop');
    final report = FlutterError.onError;
    FlutterError.onError = (_) {};
    await tester.tapText('Send');
    FlutterError.onError = report;
    expect(find.text('That didn’t work. Try again.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // the message covers the buttons meanwhile
    await tester.settle();

    await tester.tapText('Record again');
    await tester.startRecording();
    expect(api.calls, ['start recording', 'upload take1', 'start recording']);
  });

  testWidgets('says how to allow the camera when it was refused', (tester) async {
    await tester.pumpOneLove(
      FakeApi(signedInAs: 'ona', step: OnboardingStep.recording),
      camera: FakeCamera(denied: true),
    );
    await tester.tapText('Record');
    expect(find.textContaining('allow them in your phone’s settings'), findsOneWidget);
  });

  testWidgets('a turned-down video says why and offers a new one', (tester) async {
    final api = FakeApi(signedInAs: 'ona', step: OnboardingStep.recording)
      ..videos = [const MyVideo(videoId: 'v', status: 'rejected', rejectReason: 'liveness', views: 0, likes: 0)];
    await tester.pumpOneLove(api);
    expect(find.text('We didn’t hear both words. Record again and say them clearly.'), findsOneWidget);
    expect(find.text('Record again'), findsOneWidget);
  });

  testWidgets('the web asks for the app', (tester) async {
    await tester.pumpOneLove(FakeApi(signedInAs: 'ona', step: OnboardingStep.recording), recordsHere: false);
    expect(find.text('Record your video in the app'), findsOneWidget);
    expect(find.text('Record'), findsNothing);
  });

  testWidgets('while it is checked, the video plays and the app asks again every 15 s', (tester) async {
    final api = FakeApi(signedInAs: 'ona', step: OnboardingStep.processing)
      ..videos = [
        const MyVideo(videoId: 'v', status: 'review', videoUrl: 'https://media.test/v/master.m3u8', views: 0, likes: 0),
      ];
    final player = await tester.pumpOneLove(api);
    expect(find.text('We’re checking your video'), findsOneWidget);
    expect(player.urls.values, ['https://media.test/v/master.m3u8']);

    api.step = OnboardingStep.profile;
    await tester.pump(const Duration(seconds: 15));
    await tester.settle();
    expect(find.text('Your video is approved'), findsOneWidget);
  });
}
