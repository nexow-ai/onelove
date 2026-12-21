import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:onelove/app/shell.dart';
import 'package:onelove/features/feed/feed_screen.dart';
import 'package:onelove/features/landing/landing_screen.dart';
import 'package:onelove/features/likes/likes_screen.dart';
import 'package:onelove/features/matches/match_screen.dart';
import 'package:onelove/features/matches/matched_screen.dart';
import 'package:onelove/features/profile/profile_screen.dart';
import 'package:onelove/shared/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

/// Extra routes under /dev. Empty in prod; main_dev.dart fills it.
@Riverpod(keepAlive: true)
List<RouteBase> devRoutes(Ref ref) => const [];

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final signInChanges = ValueNotifier(0);
  ref
    ..listen(userIdProvider, (_, _) => signInChanges.value++)
    ..onDispose(signInChanges.dispose);

  final router = GoRouter(
    initialLocation: '/feed',
    refreshListenable: signInChanges,
    redirect: (context, state) {
      final path = state.uri.path;
      if (path == '/dev/gallery') return null;
      final signedOutPage = path == '/welcome' || path == '/dev/sign-in';
      if (ref.read(userIdProvider) == null) return signedOutPage ? null : '/welcome';
      return signedOutPage || path == '/' ? '/feed' : null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const LandingScreen()),
      GoRoute(
        path: '/matched/:id',
        builder: (_, state) => MatchedScreen(matchId: state.pathParameters['id']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => Shell(shell),
        branches: [
          for (final (path, screen) in const [
            ('/feed', FeedScreen()),
            ('/likes', LikesScreen()),
            ('/match', MatchScreen()),
            ('/profile', ProfileScreen()),
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (_, _) => screen)],
            ),
        ],
      ),
      ...ref.watch(devRoutesProvider),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
