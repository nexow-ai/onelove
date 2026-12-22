import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/shared/api.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove_ui/onelove_ui.dart';

import 'fakes.dart';

const _nextVideo = 'Next: your video';

extension on WidgetTester {
  bool enabled(String label) => widget<StickerButton>(find.widgetWithText(StickerButton, label)).onPressed != null;

  /// Picks the 15th of the month the calendar opens on, in [year].
  Future<void> pickBirthdate(int year) async {
    await tapText('Pick your birthdate');
    await scrollUntilVisible(find.text('$year'), -100, scrollable: find.byType(Scrollable).last);
    await tapText('$year');
    await tapText('15');
    await tapText('OK');
  }
}

void main() {
  testWidgets('a new person gets from the landing page to the recording screen', (tester) async {
    final api = FakeApi(step: OnboardingStep.birthdate);
    await tester.pumpOneLove(api, dev: false);
    await tester.tapText('Continue with email');

    await tester.enterText(find.byType(TextField), 'not an email');
    await tester.tapText('Send me a code');
    expect(find.text('That doesn’t look like an email address.'), findsOneWidget);
    expect(api.calls, isEmpty);

    await tester.enterText(find.byType(TextField), ' ona@onelove.test ');
    await tester.tapText('Send me a code');
    expect(api.calls, ['code to ona@onelove.test']);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.settle();

    final year = DateTime.now().year - 25;
    await tester.pickBirthdate(year);
    expect(find.textContaining('15, $year'), findsOneWidget);
    await tester.tapText('Go back');
    expect(api.calls, hasLength(1), reason: 'nothing is sent before they confirm');
    await tester.pickBirthdate(year);
    await tester.tapText('That’s right');
    expect(api.calls.last, 'born $year-${DateTime.now().month}-15');

    expect(tester.enabled('Continue'), isFalse, reason: 'the box starts empty');
    await tester.tapText('Privacy policy');
    expect(find.text('Text of privacy.'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.settle();
    await tester.tap(find.byType(Checkbox));
    await tester.settle();
    await tester.tapText('Continue');
    expect(api.consents, ['terms v1 yes', 'privacy v1 yes']);

    expect(find.text('Text of biometric_matching.'), findsOneWidget);
    await tester.tapText('Not now');
    expect(api.consents.last, 'biometric_matching v1 no');
    expect(find.text(_nextVideo), findsOneWidget);
  });

  testWidgets('Apple and Google show only where they are set up, and sign in', (tester) async {
    final api = FakeApi(step: OnboardingStep.birthdate)..signInProviders = SignInProvider.values.toSet();
    await tester.pumpOneLove(api, dev: false);
    expect(find.text('Continue with Apple'), findsOneWidget);
    await tester.tapText('Continue with Google');
    expect(api.calls, ['sign in with google']);
    expect(find.text('When were you born?'), findsOneWidget);
  });

  testWidgets('a wrong code can be tried again, and another one asked for after a minute', (tester) async {
    final api = FakeApi();
    await tester.pumpOneLove(api);
    await tester.tapText('Continue with email');
    await tester.enterText(find.byType(TextField), 'marc@onelove.test');
    await tester.tapText('Send me a code');
    await tester.enterText(find.byType(TextField), '000000');
    await tester.settle();
    expect(find.textContaining('That code didn’t work.'), findsOneWidget);

    expect(tester.enabled('Send another code'), isFalse);
    await tester.pump(const Duration(minutes: 1));
    await tester.tapText('Send another code');
    expect(api.calls, hasLength(2));
    expect(find.textContaining('That code didn’t work.'), findsNothing);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.settle();
    expect(find.text('Person1, 21'), findsOneWidget);
  });

  testWidgets('asking again too soon says so', (tester) async {
    await tester.pumpOneLove(FakeApi());
    await tester.tapText('Continue with email');
    await tester.enterText(find.byType(TextField), 'again@onelove.test');
    await tester.tapText('Send me a code');
    expect(find.textContaining('Wait a minute'), findsOneWidget);
  });

  testWidgets('a minor is told so and can only sign out', (tester) async {
    await tester.pumpOneLove(FakeApi(signedInAs: 'jan', step: OnboardingStep.birthdate));
    await tester.pickBirthdate(DateTime.now().year - 10);
    await tester.tapText('That’s right');
    expect(find.text('OneLove is for adults'), findsOneWidget);
    await tester.tapText('Sign out');
    expect(find.text('Date the real person.'), findsOneWidget);
  });

  testWidgets('continues where it stopped, and says when it cannot find out', (tester) async {
    final api = FakeApi(signedInAs: 'ona', step: OnboardingStep.recording)..failStep = true;
    await tester.pumpOneLove(api);
    expect(find.text('That didn’t load.'), findsOneWidget);
    api.failStep = false;
    await tester.tapText('Try again');
    expect(find.text(_nextVideo), findsOneWidget);
  });

  testWidgets('a text that changed meanwhile is shown again before it counts', (tester) async {
    final api = FakeApi(signedInAs: 'ona', step: OnboardingStep.biometricMatching);
    await tester.pumpOneLove(api);
    api.textVersion = 'v2';
    await tester.tapText('Turn on');
    expect(tester.takeException(), isNotNull);
    expect(api.consents, isEmpty);
    await tester.tapText('Turn on');
    expect(api.consents, ['biometric_matching v2 yes']);
  });

  testWidgets('face and voice matching turns off with one tap, and on after reading', (tester) async {
    final api = FakeApi(signedInAs: 'marc')..consents.add('biometric_matching v1 yes');
    await tester.pumpOneLove(api);
    await tester.tapText('Profile');
    await tester.scrollUntilVisible(find.byType(Switch), 100, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.byType(Switch));
    await tester.settle();
    expect(api.consents.last, 'biometric_matching v1 no');
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

    await tester.tap(find.byType(Switch));
    await tester.settle();
    expect(find.text('Text of biometric_matching.'), findsOneWidget);
    expect(api.consents, hasLength(2), reason: 'nothing counts before they say yes');
    await tester.tapText('Turn on');
    expect(api.consents.last, 'biometric_matching v1 yes');
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });
}
