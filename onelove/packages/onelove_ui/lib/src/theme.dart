import 'package:material_ui/material_ui.dart';
import 'package:onelove_ui/src/tokens.dart';

abstract final class OLTheme {
  static final ThemeData light = _theme(Brightness.light, OLColors.white, OLColors.ink);
  static final ThemeData dark = _theme(Brightness.dark, OLColors.night, OLColors.white);

  static ThemeData _theme(Brightness brightness, Color surface, Color text) {
    final pink = brightness == Brightness.light ? OLColors.pinkText : OLColors.pink; // readable as text
    return ThemeData(
      brightness: brightness,
      fontFamily: OLText.ui(16).fontFamily, // for the styles not listed below
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: OLColors.pink,
        onPrimary: OLColors.ink,
        secondary: OLColors.lime,
        onSecondary: OLColors.ink,
        tertiary: OLColors.blue,
        onTertiary: OLColors.white,
        error: pink,
        onError: brightness == Brightness.light ? OLColors.white : OLColors.ink,
        surface: surface,
        onSurface: text,
      ),
      scaffoldBackgroundColor: surface,
      splashFactory: NoSplash.splashFactory,
      inputDecorationTheme: InputDecorationTheme(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        errorMaxLines: 3,
        floatingLabelStyle: TextStyle(color: text),
        enabledBorder: _outline(text),
        focusedBorder: _outline(OLColors.blue),
        errorBorder: _outline(pink),
        focusedErrorBorder: _outline(pink),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: pink)),
      textTheme: TextTheme(
        displayLarge: OLText.display(44, color: text),
        displayMedium: OLText.display(32, color: text),
        displaySmall: OLText.display(24, color: text),
        headlineSmall: OLText.display(22, color: text), // dialog titles
        titleLarge: OLText.display(20, color: text),
        titleMedium: OLText.ui(18, weight: 800, color: text),
        bodyLarge: OLText.ui(18, color: text),
        bodyMedium: OLText.ui(16, color: text),
        bodySmall: OLText.ui(14, color: text),
        labelLarge: OLText.ui(16, weight: 800, color: text),
      ),
    );
  }

  static OutlineInputBorder _outline(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(OLRadius.input),
    borderSide: BorderSide(color: color, width: OLSticker.border),
  );
}
