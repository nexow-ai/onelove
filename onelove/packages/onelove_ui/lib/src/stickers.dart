import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:onelove_ui/src/tokens.dart';

/// The sticker look: ink outline, hard shadow without blur, optional tilt.
/// Every other sticker is one of these.
class StickerBox extends StatelessWidget {
  const new({
    required this.child,
    this.color = OLColors.white,
    this.radius = OLRadius.card,
    this.padding = const EdgeInsets.all(16),
    this.tilt = 0,
    this.shadow = OLSticker.shadow,
    super.key,
  }) : assert(tilt >= -4 && tilt <= 3, 'The brand tilts stickers from -4 to +3 degrees');

  final Widget child;
  final Color color;
  final double radius;
  final EdgeInsets padding;

  /// Degrees.
  final double tilt;

  /// [Offset.zero] for flat stickers such as chips.
  final Offset shadow;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      // An inner clip keeps images and videos inside the rounded outline.
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [if (shadow != Offset.zero) BoxShadow(color: OLColors.ink, offset: shadow)],
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: OLColors.ink, width: OLSticker.border),
        borderRadius: BorderRadius.circular(radius),
      ),
      padding: padding,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: OLColors.on(color)),
        child: child,
      ),
    );
    return tilt == 0 ? box : Transform.rotate(angle: tilt * math.pi / 180, child: box);
  }
}

/// A tilted label with a shadow, for names ("Laia, 29") and section tags.
class StickerTag extends StatelessWidget {
  const new(this.text, {this.color = OLColors.white, this.tilt = -2, this.size = 20, super.key});

  final String text;
  final Color color;
  final double tilt;
  final double size;

  @override
  Widget build(BuildContext context) {
    return StickerBox(
      color: color,
      radius: OLRadius.chip,
      tilt: tilt,
      padding: EdgeInsets.symmetric(horizontal: size * 0.7, vertical: size * 0.35),
      child: Text(text, style: OLText.ui(size, weight: 800, color: OLColors.on(color))),
    );
  }
}

/// A small flat pill, for interests and states.
class StickerChip extends StatelessWidget {
  const new(this.text, {this.color = OLColors.white, this.tilt = 0, this.dot, super.key});

  final String text;
  final Color color;
  final double tilt;

  /// Colour of an optional dot before the text.
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    return StickerBox(
      color: color,
      radius: 100,
      tilt: tilt,
      shadow: Offset.zero,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (dot case final color?)
            SizedBox.square(
              dimension: 9,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: OLText.ui(13, weight: 800, color: OLColors.on(color)),
            ),
          ),
        ],
      ),
    );
  }
}

/// "FAIR QUEUE", on the feed.
class FairQueueChip extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const StickerChip('FAIR QUEUE', color: OLColors.lime);
}

/// "RECORDED LIVE" with a red-light dot, on every video.
class RecordedLiveBadge extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const StickerChip('RECORDED LIVE', dot: OLColors.pink);
}

/// How many matches are active out of how many are possible: "1/1". Without [slots] (Premium has no
/// limit) only the number.
class MatchBadge extends StatelessWidget {
  const new({required this.active, this.slots, super.key});

  final int active;
  final int? slots;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: slots == null ? '$active active matches' : '$active of $slots active matches',
      excludeSemantics: true,
      child: StickerChip(slots == null ? '$active' : '$active/$slots', color: OLColors.pink),
    );
  }
}

/// A button that drops onto its shadow while pressed.
class StickerButton extends StatefulWidget {
  const new({required this.label, required this.onPressed, this.color = OLColors.pink, super.key});

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final Color color;

  @override
  State<StickerButton> createState() => _StickerButtonState();
}

class _StickerButtonState extends State<StickerButton> {
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final down = _pressed || !enabled;
    return Semantics(
      button: true,
      enabled: enabled,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed?.call())},
        child: GestureDetector(
          onTap: widget.onPressed,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: Opacity(
            opacity: enabled ? 1 : 0.5,
            child: Transform.translate(
              offset: down ? OLSticker.shadow : Offset.zero,
              child: StickerBox(
                color: widget.color,
                radius: 100,
                shadow: down ? Offset.zero : OLSticker.shadow,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: OLText.ui(17, weight: 800, color: OLColors.on(widget.color)).copyWith(
                    decoration: _focused ? TextDecoration.underline : null,
                    decorationThickness: _focused ? 2 : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
