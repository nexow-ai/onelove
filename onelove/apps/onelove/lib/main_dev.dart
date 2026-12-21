import 'package:go_router/go_router.dart';
import 'package:onelove/app/bootstrap.dart';
import 'package:onelove/dev/gallery_screen.dart';
import 'package:onelove/dev/sign_in_screen.dart';

/// The dev build adds test-user sign-in and the widget gallery. The prod build never imports them.
Future<void> main() => bootstrap(
  devRoutes: [
    GoRoute(path: '/dev/sign-in', builder: (_, _) => const DevSignInScreen()),
    GoRoute(path: '/dev/gallery', builder: (_, _) => const GalleryScreen()),
  ],
);
