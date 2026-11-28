import 'package:final_proyect/app/main_shell.dart';
import 'package:final_proyect/app/not_found_screen.dart';
import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/features/auth/presentation/login_screen.dart';
import 'package:final_proyect/features/auth/presentation/register_screen.dart';
import 'package:final_proyect/features/chords/presentation/chords_screen.dart';
import 'package:final_proyect/features/friends/presentation/ranking_screen.dart';
import 'package:final_proyect/features/home/presentation/home_screen.dart';
import 'package:final_proyect/features/intervals/presentation/intervals_screen.dart';
import 'package:final_proyect/features/note_reading/presentation/note_reading_screen.dart';
import 'package:final_proyect/features/profile/presentation/component_gallery_screen.dart';
import 'package:final_proyect/features/profile/presentation/profile_screen.dart';
import 'package:final_proyect/features/progress/presentation/results_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = createRouter();
  ref.onDispose(router.dispose);
  return router;
});

/// Child paths are the part of each [Routes] value after its parent.
String _child(String path) => path.substring(path.lastIndexOf('/') + 1);

GoRouter createRouter({String initialLocation = Routes.login}) {
  final rootKey = GlobalKey<NavigatorState>();

  // Full screen, above the bottom navigation.
  GoRoute fullScreen(String path, Widget screen) => GoRoute(
    path: _child(path),
    parentNavigatorKey: rootKey,
    builder: (context, state) => screen,
  );

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
        routes: [
          GoRoute(
            path: _child(Routes.register),
            builder: (context, state) => const RegisterScreen(),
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
                  fullScreen(Routes.noteReading, const NoteReadingScreen()),
                  fullScreen(Routes.intervals, const IntervalsScreen()),
                  fullScreen(Routes.chords, const ChordsScreen()),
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
                  if (kDebugMode)
                    fullScreen(
                      Routes.componentGallery,
                      const ComponentGalleryScreen(),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
