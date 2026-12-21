import 'package:flutter/widgets.dart';

/// Brand colours. Text on lime and pink is ink; text on blue is white.
abstract final class OLColors {
  static const lime = Color(0xFFC8FF3D);
  static const pink = Color(0xFFFF3EA5);
  static const blue = Color(0xFF3D5AFE);
  static const ink = Color(0xFF111111);
  static const white = Color(0xFFFFFFFF);

  /// Pink text on white. The brand pink is too light to read there.
  static const pinkText = Color(0xFFB8006E);

  /// Dark mode background: light enough for ink outlines and shadows to stay visible.
  static const night = Color(0xFF2A2A2E);

  /// The brand's text colour for a sticker of colour [fill].
  static Color on(Color fill) => fill == blue || fill == ink || fill == night ? white : ink;
}

abstract final class OLRadius {
  static const chip = 10.0;
  static const input = 16.0;
  static const card = 28.0;
}

/// Outline and hard shadow of every sticker.
abstract final class OLSticker {
  static const border = 3.0;
  static const shadow = Offset(4, 4);
}

abstract final class OLText {
  static const _package = 'onelove_ui';

  /// Unbounded Black: titles and big numbers.
  static TextStyle display(double size, {Color? color}) => TextStyle(
    package: _package,
    fontFamily: 'Unbounded',
    fontSize: size,
    height: 1.05,
    letterSpacing: -size * 0.04,
    color: color,
    fontWeight: FontWeight.w900,
    fontVariations: const [FontVariation.weight(900)],
  );

  /// Bricolage Grotesque: everything else. ExtraBold (800) for tags and buttons.
  static TextStyle ui(double size, {double weight = 500, Color? color}) => TextStyle(
    package: _package,
    fontFamily: 'BricolageGrotesque',
    fontSize: size,
    height: 1.3,
    color: color,
    fontWeight: weight >= 700 ? FontWeight.w800 : FontWeight.w500,
    fontVariations: [FontVariation.weight(weight)],
  );
}
