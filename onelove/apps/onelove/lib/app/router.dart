import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:onelove/app/shell.dart';
import 'package:onelove/features/auth/sign_in_screen.dart';
import 'package:onelove/features/feed/feed_screen.dart';
import 'package:onelove/features/landing/landing_screen.dart';
import 'package:onelove/features/legal/legal_screen.dart';
import 'package:onelove/features/likes/likes_screen.dart';
import 'package:onelove/features/matches/match_screen.dart';
import 'package:onelove/features/matches/matched_screen.dart';
import 'package:onelove/features/onboarding/join_screen.dart';
import 'package:onelove/features/profile/profile_screen.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove/shared/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

/// Extra routes under /dev. Empty in prod; main_dev.dart fills it.
@Riverpod(keepAlive: true)
List<RouteBase> devRoutes(Ref ref) => const [];

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final changes = ValueNotifier(0);
  ref
    ..listen(userIdProvider, (_, _) => changes.value++)
    ..listen(onboardingProvider, (_, _) => changes.value++)
    ..onDispose(changes.dispose);

  final router = GoRouter(
    initialLocation: '/feed',
    refreshListenable: changes,
    redirect: (context, state) {
      final path = state.uri.path;
      if (path == '/dev/gallery' || path.startsWith('/legal/')) return null;
      final signedOutPage = const {'/welcome', '/sign-in', '/dev/sign-in'}.contains(path);
      if (ref.read(userIdProvider) == null) return signedOutPage ? null : '/welcome';

      // Also while the step is loading, so remember where a reload or a link wanted to go.
      if (ref.read(onboardingProvider).unwrapPrevious().value != OnboardingStep.done) {
        if (path == '/join') return null;
        return signedOutPage ? '/join' : Uri(path: '/join', queryParameters: {'from': path}).toString();
      }
      if (path == '/join') return state.uri.queryParameters['from'] ?? '/feed';
      return signedOutPage || path == '/' ? '/feed' : null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const LandingScreen()),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/join', builder: (_, _) => const JoinScreen()),
      GoRoute(path: '/legal/:kind', builder: (_, state) => LegalScreen(state.pathParameters['kind']!)),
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
