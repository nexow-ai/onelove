// Goldens are drawn on Linux with the Flutter version pinned in CI. Update them with `make goldens`.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove_ui/onelove_ui.dart';

const _sample = Text('Date the real person.');

final Map<String, Widget> _widgets = {
  'type': Builder(
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('One love.', style: Theme.of(context).textTheme.displayMedium),
        Text('Literally. 1/1 €50', style: Theme.of(context).textTheme.titleMedium),
        Text('Free users hold one match.', style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  ),
  'sticker_box': const StickerBox(color: OLColors.lime, tilt: -3, child: _sample),
  'sticker_box_blue': const StickerBox(color: OLColors.blue, tilt: 2, child: _sample),
  'sticker_tag': const StickerTag('Laia, 29'),
  'sticker_chip': const StickerChip('sourdough disasters', tilt: 3),
  'sticker_button': StickerButton(label: 'Looks right', onPressed: () {}),
  'sticker_button_disabled': const StickerButton(label: 'Looks right', onPressed: null),
  'fair_queue_chip': const FairQueueChip(),
  'recorded_live_badge': const RecordedLiveBadge(),
  'match_badge': const MatchBadge(active: 1, slots: 1),
  'match_badge_premium': const MatchBadge(active: 3),
  'heart': HeartLikeButton(liked: false, onPressed: () {}),
  'heart_liked': HeartLikeButton(liked: true, onPressed: () {}),
  for (final kind in OLLogoKind.values) 'logo_${kind.file}': OLLogo(kind, height: 60),
};

void main() {
  setUpAll(() async {
    for (final (family, file) in [('Unbounded', 'Unbounded'), ('BricolageGrotesque', 'BricolageGrotesque')]) {
      final font = FontLoader('packages/onelove_ui/$family')
        ..addFont(rootBundle.load('packages/onelove_ui/fonts/$file.ttf'));
      await font.load();
    }
  });

  for (final MapEntry(key: name, value: widget) in _widgets.entries) {
    // Each wordmark only on the background it is made for.
    final onlyMode = name.endsWith('wordmark-ink')
        ? 'light'
        : name.endsWith('wordmark-white')
        ? 'dark'
        : null;
    for (final (mode, theme) in [('light', OLTheme.light), ('dark', OLTheme.dark)]) {
      if (onlyMode != null && mode != onlyMode) continue;
      testWidgets('$name $mode', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            home: Scaffold(
              body: Center(
                child: RepaintBoundary(
                  key: const Key('golden'),
                  child: ColoredBox(
                    color: theme.colorScheme.surface,
                    child: Padding(padding: const EdgeInsets.all(24), child: widget),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        ); // SVGs decode off the fake clock
        await tester.pumpAndSettle();
        await expectLater(find.byKey(const Key('golden')), matchesGoldenFile('goldens/${name}_$mode.png'));
      });
    }
  }
}
