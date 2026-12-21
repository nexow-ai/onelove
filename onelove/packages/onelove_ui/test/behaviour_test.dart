import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove_ui/onelove_ui.dart';

double _scaleOf(WidgetTester tester) => tester
    .widget<ScaleTransition>(find.descendant(of: find.byType(HeartLikeButton), matching: find.byType(ScaleTransition)))
    .scale
    .value;

Widget _app({required bool liked, required bool reducedMotion}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reducedMotion),
    child: HeartLikeButton(liked: liked, onPressed: () {}),
  ),
);

void main() {
  for (final reducedMotion in [false, true]) {
    testWidgets('the heart ${reducedMotion ? 'stays still with reduced motion' : 'pops when liked'}', (tester) async {
      await tester.pumpWidget(_app(liked: false, reducedMotion: reducedMotion));
      await tester.pumpWidget(_app(liked: true, reducedMotion: reducedMotion));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      expect(_scaleOf(tester), reducedMotion ? 1 : greaterThan(1.1));
      await tester.pumpAndSettle();
      expect(_scaleOf(tester), 1);
    });
  }

  testWidgets('a sticker button works with tap and keyboard, and not when disabled', (tester) async {
    var presses = 0;
    Widget app({required bool enabled}) => MaterialApp(
      home: Center(
        child: StickerButton(label: 'Go', onPressed: enabled ? () => presses++ : null),
      ),
    );
    await tester.pumpWidget(app(enabled: true));
    await tester.tap(find.text('Go'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 2);
    await tester.pumpWidget(app(enabled: false));
    await tester.tap(find.text('Go'));
    expect(presses, 2);
  });
}
