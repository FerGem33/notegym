import 'package:final_proyect/app/main_shell.dart';
import 'package:final_proyect/app/not_found_screen.dart';
import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/core/widgets/music_demo_screen.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/auth/presentation/auth_redirect.dart';
import 'package:final_proyect/features/auth/presentation/login_screen.dart';
import 'package:final_proyect/features/auth/presentation/register_screen.dart';
import 'package:final_proyect/features/auth/presentation/reset_password_screen.dart';
import 'package:final_proyect/features/auth/presentation/splash_screen.dart';
import 'package:final_proyect/features/chords/presentation/chord_round_screen.dart';
import 'package:final_proyect/features/chords/presentation/chords_screen.dart';
import 'package:final_proyect/features/friends/presentation/ranking_screen.dart';
import 'package:final_proyect/features/home/presentation/home_screen.dart';
import 'package:final_proyect/features/intervals/presentation/interval_round_screen.dart';
import 'package:final_proyect/features/intervals/presentation/intervals_screen.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/note_reading/presentation/note_reading_screen.dart';
import 'package:final_proyect/features/note_reading/presentation/note_round_screen.dart';
import 'package:final_proyect/features/profile/presentation/component_gallery_screen.dart';
import 'package:final_proyect/features/profile/presentation/profile_screen.dart';
import 'package:final_proyect/features/progress/presentation/results_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Re-runs the redirect on session changes without rebuilding the router.
  final authChanges = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => authChanges.value++);
  ref.listen(registrationInProgressProvider, (_, _) => authChanges.value++);

  final router = createRouter(
    refreshListenable: authChanges,
    redirect: (context, state) => authRedirect(
      session: ref.read(sessionProvider),
      registering: ref.read(registrationInProgressProvider),
      path: state.uri.path,
    ),
  );
  ref.onDispose(() {
    router.dispose();
    authChanges.dispose();
  });
  return router;
});

/// Child paths are the part of each [Routes] value after its parent.
String _child(String path) => path.substring(path.lastIndexOf('/') + 1);

GoRouter createRouter({
  Listenable? refreshListenable,
  GoRouterRedirect? redirect,
}) {
  final rootKey = GlobalKey<NavigatorState>();

  // Full screen, above the bottom navigation.
  GoRoute fullScreen(
    String path,
    Widget screen, {
    List<RouteBase> routes = const [],
  }) => GoRoute(
    path: _child(path),
    parentNavigatorKey: rootKey,
    builder: (context, state) => screen,
    routes: routes,
  );

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: Routes.splash,
    refreshListenable: refreshListenable,
    redirect: redirect,
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
        routes: [
          GoRoute(
            path: _child(Routes.register),
            builder: (context, state) => const RegisterScreen(),
          ),
          GoRoute(
            path: _child(Routes.resetPassword),
            builder: (context, state) =>
                ResetPasswordScreen(initialEmail: state.extra as String? ?? ''),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.learn,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  fullScreen(
                    Routes.noteReading,
                    const NoteReadingScreen(),
                    routes: [
                      GoRoute(
                        path: ':content',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) {
                          final content = ReadingContent.values
                              .asNameMap()[state.pathParameters['content']];
                          return content == null
                              ? const NotFoundScreen()
                              : NoteRoundScreen(
                                  // A new round for each visit.
                                  key: state.pageKey,
                                  content: content,
                                );
                        },
                      ),
                    ],
                  ),
                  fullScreen(
                    Routes.intervals,
                    const IntervalsScreen(),
                    routes: [
                      GoRoute(
                        path: _child(Routes.intervalRound),
                        parentNavigatorKey: rootKey,
                        // A new round for each visit.
                        builder: (context, state) =>
                            IntervalRoundScreen(key: state.pageKey),
                      ),
                    ],
                  ),
                  fullScreen(
                    Routes.chords,
                    const ChordsScreen(),
                    routes: [
                      GoRoute(
                        path: _child(Routes.chordRound),
                        parentNavigatorKey: rootKey,
                        // A new round for each visit.
                        builder: (context, state) =>
                            ChordRoundScreen(key: state.pageKey),
                      ),
                    ],
                  ),
                  fullScreen(Routes.results, const ResultsScreen()),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.ranking,
                builder: (context, state) => const RankingScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  if (kDebugMode) ...[
                    fullScreen(
                      Routes.componentGallery,
                      const ComponentGalleryScreen(),
                    ),
                    fullScreen(Routes.musicDemo, const MusicDemoScreen()),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
