import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  // go_router loses this gesture when its Material library isn't the app's.
  // In its own file because OLTheme remembers the platform of the first test that uses it.
  testWidgets('swiping from the left edge goes back on iOS', (tester) async {
    await tester.pumpOneLove(FakeApi());
    await tester.tap(find.text('Widget gallery'));
    await tester.settle();
    expect(find.text('Gallery'), findsOneWidget);
    await tester.flingFrom(const Offset(5, 400), const Offset(300, 0), 1000);
    await tester.settle();
    expect(find.text('Gallery'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
