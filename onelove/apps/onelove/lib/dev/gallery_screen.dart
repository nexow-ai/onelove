import 'package:material_ui/material_ui.dart';
import 'package:onelove_ui/onelove_ui.dart';

/// Every design-system widget, in light and dark.
class GalleryScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  bool _dark = false;
  bool _liked = false;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _dark ? OLTheme.dark : OLTheme.light,
      child: Builder(
        builder: (context) {
          final text = Theme.of(context).textTheme;
          return Scaffold(
            appBar: AppBar(
              title: const Text('Gallery'),
              actions: [
                const Text('Dark'),
                Switch(value: _dark, onChanged: (value) => setState(() => _dark = value)),
                const SizedBox(width: 12),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                for (final (name, style) in [
                  ('displayLarge', text.displayLarge),
                  ('displayMedium', text.displayMedium),
                  ('displaySmall', text.displaySmall),
                  ('titleMedium', text.titleMedium),
                  ('bodyLarge', text.bodyLarge),
                  ('bodyMedium', text.bodyMedium),
                  ('bodySmall', text.bodySmall),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(name, style: style),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 20,
                  runSpacing: 24,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final color in [OLColors.white, OLColors.lime, OLColors.pink, OLColors.blue])
                      StickerBox(color: color, child: const Text('StickerBox')),
                    const StickerBox(color: OLColors.lime, tilt: -4, child: Text('Tilted -4°')),
                    const StickerTag('Laia, 29'),
                    const StickerChip('3 km · designer'),
                    const FairQueueChip(),
                    const RecordedLiveBadge(),
                    const MatchBadge(active: 1, slots: 1),
                    const MatchBadge(active: 3),
                    StickerButton(label: 'Press me', onPressed: () {}),
                    const StickerButton(label: 'Disabled', onPressed: null),
                    HeartLikeButton(liked: _liked, onPressed: () => setState(() => _liked = !_liked)),
                    const OLLogo(OLLogoKind.mark, height: 80),
                    const OLLogo(OLLogoKind.match, height: 80),
                    OLLogo(_dark ? OLLogoKind.wordmarkWhite : OLLogoKind.wordmarkInk, height: 48),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
