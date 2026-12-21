import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum OLLogoKind {
  /// The tilted lime heart with the "1".
  mark('onelove-mark'),

  /// "onel♥ve" for light and coloured backgrounds.
  wordmarkInk('onelove-wordmark-ink'),

  /// "onel♥ve" for dark backgrounds.
  wordmarkWhite('onelove-wordmark-white'),

  /// Two hearts: "it's a match", Premium and multi-match.
  match('onelove-match-mark');

  new(this.file);

  final String file;
}

class OLLogo extends StatelessWidget {
  const new(this.kind, {required this.height, super.key});

  final OLLogoKind kind;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/${kind.file}.svg',
      package: 'onelove_ui',
      height: height,
      semanticsLabel: 'OneLove',
    );
  }
}
