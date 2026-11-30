import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/features/auth/domain/app_user.dart';
import 'package:final_proyect/features/auth/presentation/auth_redirect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';

const _protected = [
  Routes.learn,
  Routes.noteReading,
  Routes.intervals,
  Routes.intervalRound,
  Routes.chords,
  Routes.chordRound,
  Routes.results,
  Routes.ranking,
  Routes.profile,
  Routes.componentGallery,
  '/missing',
];
const _public = [Routes.login, Routes.register, Routes.resetPassword];

String? redirect(
  AsyncValue<AppUser?> session,
  String path, {
  bool registering = false,
}) => authRedirect(session: session, registering: registering, path: path);

void main() {
  test('everything waits on the splash screen while loading or failed', () {
    for (final session in <AsyncValue<AppUser?>>[
      const AsyncLoading(),
      AsyncError(Exception(), StackTrace.empty),
    ]) {
      for (final path in [..._public, ..._protected]) {
        expect(redirect(session, path), Routes.splash, reason: path);
      }
      expect(redirect(session, Routes.splash), isNull);
    }
  });

  test('signed out: only the account screens are reachable', () {
    const session = AsyncData<AppUser?>(null);
    for (final path in _public) {
      expect(redirect(session, path), isNull, reason: path);
    }
    for (final path in [..._protected, Routes.splash]) {
      expect(redirect(session, path), Routes.login, reason: path);
    }
  });

  test('signed in: the account screens lead to Learn', () {
    const session = AsyncData<AppUser?>(testUser);
    for (final path in [..._public, Routes.splash]) {
      expect(redirect(session, path), Routes.learn, reason: path);
    }
    for (final path in _protected) {
      expect(redirect(session, path), isNull, reason: path);
    }
  });

  test('nothing moves while an account is being created', () {
    const session = AsyncData<AppUser?>(testUser);
    expect(redirect(session, Routes.register, registering: true), isNull);
  });
}
