# OneLove brand kit

## Logo family
| File | Use |
| --- | --- |
| `onelove-mark.svg` | Primary mark: tilted lime sticker heart with the "1". App icon, avatars, splash. |
| `onelove-wordmark-ink.svg` / `-white.svg` | Wordmark "onel♥ve": the heart replaces the "o" of love. Website header, deck, merch. |
| `onelove-lockup-ink.svg` / `-white.svg` | Mark + "onelove" side by side, where the mark and name must both be clear. |
| `onelove-stacked-ink.svg` | Mark above name, for square spaces. |
| `onelove-match-mark.svg` | Two hearts (pink + lime): "it's a match", Premium and multi-match moments. |
| `onelove-mark-pink.svg` | Pink heart with lime "1", for use on lime backgrounds. |

All text in the SVGs is outlined (no font needed).

## Colours
Hot pink `#FF3EA5` · Lime `#C8FF3D` · Blue `#3D5AFE` · Ink `#111111` · White `#FFFFFF`
Outlines are always Ink. Hard shadows: 4–6px offset, Ink, no blur.

## Type
Unbounded Black (display, wordmark) · Bricolage Grotesque (UI, ExtraBold for tags) — both on Google Fonts (`google_fonts` package in Flutter).

## Flutter setup
1. Copy `flutter/assets/branding/` into your project's `assets/branding/` and declare it in `pubspec.yaml`.
2. Add dev dependencies `flutter_launcher_icons` and `flutter_native_splash`, copy the two `.yaml` files to the project root, then run:
   - `dart run flutter_launcher_icons -f flutter_launcher_icons.yaml`
   - `dart run flutter_native_splash:create --path=flutter_native_splash.yaml`
3. Web: copy `flutter/web/*` into your project's `web/` folder (overwriting favicon and icons), and paste `head-snippet.html` into `web/index.html`.
4. Use SVG logos in-app with the `flutter_svg` package.

## Store files
- iOS: `logos/png/app-icon-ios-1024.png` (no transparency, square; iOS rounds the corners).
- Google Play: `logos/png/app-icon-playstore-512.png`.
