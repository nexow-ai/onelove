import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The like button: a lime heart that pops and turns pink when liked.
class HeartLikeButton extends StatefulWidget {
  const new({required this.liked, required this.onPressed, this.size = 84, super.key});

  final bool liked;
  final VoidCallback onPressed;
  final double size;

  @override
  State<HeartLikeButton> createState() => _HeartLikeButtonState();
}

class _HeartLikeButtonState extends State<HeartLikeButton> with SingleTickerProviderStateMixin {
  bool _focused = false;
  late final _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(tween: Tween<double>(begin: 1, end: 1.2), weight: 40),
    TweenSequenceItem(tween: Tween<double>(begin: 1.2, end: 1), weight: 60),
  ]).animate(CurvedAnimation(parent: _pop, curve: Curves.easeOut));

  @override
  void didUpdateWidget(HeartLikeButton old) {
    super.didUpdateWidget(old);
    if (widget.liked && !old.liked && !MediaQuery.disableAnimationsOf(context)) {
      _pop.forward(from: 0).ignore();
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: widget.liked,
      label: 'Like',
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed())},
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _focused ? const Color(0xFFFFFFFF) : const Color(0x00000000), width: 3),
            ),
            child: ScaleTransition(
              scale: _scale,
              child: SvgPicture.string(_heart(widget.liked ? '#FF3EA5' : '#C8FF3D'), height: widget.size),
            ),
          ),
        ),
      ),
    );
  }
}

/// The heart of `onelove-mark.svg` without the "1", with the sticker shadow.
String _heart(String fill) {
  const path =
      'M60 100 C 30 82, 6 64, 6 38 C 6 18, 20 6, 37 6 C 48 6, 56 12, 60 20 '
      'C 64 12, 72 6, 83 6 C 100 6, 114 18, 114 38 C 114 64, 90 82, 60 100 Z';
  return '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="-6 -6 138 126">
  <g stroke="#111111" stroke-width="7" stroke-linejoin="round">
    <path transform="translate(5 5) rotate(-8 60 53)" d="$path" fill="#111111"/>
    <path transform="rotate(-8 60 53)" d="$path" fill="$fill"/>
  </g>
</svg>''';
}
