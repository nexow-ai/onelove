{{flutter_js}}
{{flutter_build_config}}

// Flutter loads its engine and any missing font from Google by default. Without consent that is a
// GDPR problem, so everything comes from our own server.
// ponytail: fonts/ is empty, so emoji and non-Latin names show as boxes. Host Noto there before launch.
_flutter.loader.load({
  config: { canvasKitBaseUrl: 'canvaskit/', fontFallbackBaseUrl: 'fonts/' },
});
