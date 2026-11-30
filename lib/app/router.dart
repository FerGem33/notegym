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
import 'package:final_proyect/features/home/presentation/daily_challenge_screen.dart';
import 'package:final_proyect/features/home/presentation/home_screen.dart';
import 'package:final_proyect/features/intervals/presentation/interval_round_screen.dart';
import 'package:final_proyect/features/intervals/presentation/intervals_screen.dart';
import 'package:final_proyect/features/melody/domain/melody_catalog.dart';
import 'package:final_proyect/features/melody/presentation/melody_list_screen.dart';
import 'package:final_proyect/features/melody/presentation/melody_screen.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/note_reading/presentation/note_reading_screen.dart';
import 'package:final_proyect/features/note_reading/presentation/note_round_screen.dart';
import 'package:final_proyect/features/profile/presentation/delete_account_screen.dart';
import 'package:final_proyect/features/profile/presentation/profile_screen.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/results_screen.dart';
import 'package:final_proyect/features/progress/presentation/unit_gate.dart';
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

Widget _readingRoute(
  GoRouterState state,
  Widget Function(ReadingContent content) screen,
) {
  final content = ReadingContent.values
      .asNameMap()[state.pathParameters['content']];
  return content == null
      ? const NotFoundScreen()
      : UnitGate(
          key: state.pageKey,
          unit: content.unit,
          child: screen(content),
        );
}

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
                  // Every route of a unit is gated, so a locked one can't
                  // be opened however it's reached.
                  GoRoute(
                    path: '${_child(Routes.noteReading)}/:content',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => _readingRoute(
                      state,
                      (content) => NoteReadingScreen(content: content),
                    ),
                    routes: [
                      GoRoute(
                        path: 'round',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => _readingRoute(
                          state,
                          (content) => NoteRoundScreen(
                            // A new round for each visit.
                            key: state.pageKey,
                            content: content,
                          ),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: _child(Routes.intervals),
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const UnitGate(
                      unit: UnitId.intervals,
                      child: IntervalsScreen(),
                    ),
                    routes: [
                      GoRoute(
                        path: _child(Routes.intervalRound),
                        parentNavigatorKey: rootKey,
                        // A new round for each visit.
                        builder: (context, state) => UnitGate(
                          key: state.pageKey,
                          unit: UnitId.intervals,
                          child: IntervalRoundScreen(key: state.pageKey),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: _child(Routes.chords),
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const UnitGate(
                      unit: UnitId.chords,
                      child: ChordsScreen(),
                    ),
                    routes: [
                      GoRoute(
                        path: _child(Routes.chordRound),
                        parentNavigatorKey: rootKey,
                        // A new round for each visit.
                        builder: (context, state) => UnitGate(
                          key: state.pageKey,
                          unit: UnitId.chords,
                          child: ChordRoundScreen(key: state.pageKey),
                        ),
                      ),
                    ],
                  ),
                  // Not a unit, so it has no gate.
                  fullScreen(
                    Routes.melody,
                    const MelodyListScreen(),
                    routes: [
                      GoRoute(
                        path: ':piece',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) {
                          final melody = MelodyCatalog.byId(
                            state.pathParameters['piece']!,
                          );
                          return melody == null
                              ? const NotFoundScreen()
                              // Starts over for each visit and piece:
                              // going from one to another keeps the page key.
                              : MelodyScreen(
                                  key: ValueKey((state.pageKey, melody.id)),
                                  melody: melody,
                                );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: _child(Routes.dailyChallenge),
                    parentNavigatorKey: rootKey,
                    // A new round for each visit.
                    builder: (context, state) =>
                        DailyChallengeScreen(key: state.pageKey),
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
                  fullScreen(Routes.deleteAccount, const DeleteAccountScreen()),
                  if (kDebugMode)
                    fullScreen(Routes.musicDemo, const MusicDemoScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
