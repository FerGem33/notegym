import 'dart:async';

import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/auth/domain/auth_failure.dart';
import 'package:final_proyect/features/auth/presentation/login_screen.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/profile/presentation/delete_account_screen.dart';
import 'package:final_proyect/features/profile/presentation/profile_providers.dart';
import 'package:final_proyect/features/profile/presentation/profile_screen.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_account_data_store.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_profile_repository.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/fake_skill_stats_repository.dart';
import '../../helpers/pump_app.dart';

const _stats = [
  SkillStat(skillId: 'read_treble_Fs4', attempts: 4, correct: 1),
  SkillStat(skillId: 'read_treble_C4', attempts: 6, correct: 6),
  SkillStat(
    skillId: 'interval_M3',
    attempts: 5,
    correct: 2,
    confusions: {'P4': 3},
  ),
  SkillStat(
    skillId: 'chord_dim',
    attempts: 3,
    correct: 2,
    confusions: {'min': 1},
  ),
];

Future<void> _open(
  WidgetTester tester, {
  FakeSkillStatsRepository? stats,
  FakeAuthRepository? auth,
  FakeProfileRepository? profiles,
  FakeAccountDataStore? data,
  String language = 'en',
}) async {
  useDeviceLocale(tester, language);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 2400);
  addTearDown(tester.view.reset);
  await pumpApp(
    tester,
    auth: auth ?? FakeAuthRepository(user: testUser),
    profiles:
        profiles ??
        (FakeProfileRepository()
          ..user = const UserProfile(
            displayName: 'Ana',
            language: 'en',
            totalXp: 340,
            unitProgress: {UnitId.treble: 3, UnitId.bass: 1},
          )
          ..publicProfile = emptyPublicProfile),
    stats: stats ?? (FakeSkillStatsRepository()..stats = _stats),
    accountData: data,
  );
  await tester.tap(find.byIcon(Icons.person_outline));
  await tester.pumpAndSettle();
}

Future<void> _openDeletion(WidgetTester tester) =>
    tapText(tester, 'Delete account');

/// Types the password and taps the delete button.
Future<void> _confirm(WidgetTester tester, String password) async {
  await tester.enterText(find.byType(TextField), password);
  await tester.ensureVisible(find.byType(FilledButton));
  await tester.tap(find.byType(FilledButton));
}

void main() {
  setUp(useEmptyPreferences);

  group('stats', () {
    testWidgets('shows account, progress, accuracy and weak spots', (
      tester,
    ) async {
      await _open(tester);

      expect(find.text('Ana'), findsOneWidget);
      expect(find.text('ana@example.com'), findsOneWidget);
      expect(find.text('340 XP'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Passing rounds: 1 of 3'), findsOneWidget);
      // Reading: 7 of 10.
      expect(find.text('7 of 10 correct · 70%'), findsOneWidget);
      expect(find.text('F sharp 4 · Treble clef'), findsOneWidget);
      expect(find.text('Interval: Major 3rd'), findsOneWidget);
      expect(find.text('Often answered: Perfect 4th'), findsOneWidget);
      expect(find.text('Chord: Diminished'), findsOneWidget);
      expect(find.text('Often answered: Minor'), findsOneWidget);
      // A perfect skill isn't weak.
      expect(find.text('C 4 · Treble clef'), findsNothing);
    });

    testWidgets('names are in Spanish', (tester) async {
      await _open(tester, language: 'es');

      expect(find.text('Fa sostenido 4 · clave de sol'), findsOneWidget);
      expect(find.textContaining('Sueles responder'), findsNWidgets(2));
    });

    testWidgets('without answers there is an empty state', (tester) async {
      await _open(tester, stats: FakeSkillStatsRepository());

      expect(find.text('No statistics yet'), findsOneWidget);
      expect(find.text('Weak spots'), findsNothing);
    });

    testWidgets('a failed read can be retried', (tester) async {
      final stats = FakeSkillStatsRepository()..failure = DataFailure.network;
      await _open(tester, stats: stats);
      expect(find.text("Couldn't load your statistics"), findsOneWidget);

      stats
        ..failure = null
        ..stats = _stats;
      await tapText(tester, 'Try again');
      expect(find.text('Chord: Diminished'), findsOneWidget);
    });

    testWidgets('they are read again when Profile is reopened', (tester) async {
      final stats = FakeSkillStatsRepository();
      await _open(tester, stats: stats);
      expect(stats.reads, 1);

      await tester.tap(find.byIcon(Icons.music_note_outlined));
      await tester.pumpAndSettle();
      stats.stats = _stats;
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();

      expect(stats.reads, 2);
      expect(find.text('Chord: Diminished'), findsOneWidget);
    });
  });

  group('account deletion', () {
    testWidgets('explains what is lost and can be left', (tester) async {
      final data = FakeAccountDataStore();
      await _open(tester, data: data);
      await _openDeletion(tester);

      expect(find.textContaining("can't be undone"), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(data.deleted, isEmpty);
    });

    testWidgets('needs a password', (tester) async {
      final auth = FakeAuthRepository(user: testUser);
      await _open(tester, auth: auth);
      await _openDeletion(tester);

      await _confirm(tester, '');
      await tester.pumpAndSettle();

      expect(find.text('This field is required.'), findsOneWidget);
      expect(auth.calls, isEmpty);
    });

    testWidgets('a wrong password deletes nothing', (tester) async {
      final auth = FakeAuthRepository(user: testUser);
      final data = FakeAccountDataStore();
      await _open(tester, auth: auth, data: data);
      await _openDeletion(tester);

      await _confirm(tester, 'wrong');
      await tester.pumpAndSettle();

      expect(find.text('Incorrect password.'), findsOneWidget);
      expect(data.deleted, isEmpty);
      expect(auth.calls, ['reauthenticate']);
    });

    testWidgets('deletes the data, then the account', (tester) async {
      final auth = FakeAuthRepository(user: testUser);
      final data = FakeAccountDataStore()..gate = Completer<void>();
      await _open(tester, auth: auth, data: data);
      await _openDeletion(tester);

      await _confirm(tester, auth.password);
      await tester.pump();
      // Data is still being removed, so the account must still exist.
      expect(auth.calls, ['reauthenticate']);
      expect(data.localCopyClears, 0);
      data.gate!.complete();
      await tester.pumpAndSettle();
      expect(data.localCopyClears, 1);

      expect(data.documents, isEmpty);
      expect(auth.calls, ['reauthenticate', 'deleteAccount']);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Your account was deleted.'), findsOneWidget);
    });

    testWidgets('a failure partway can be retried to the end', (tester) async {
      final auth = FakeAuthRepository(user: testUser);
      final data = FakeAccountDataStore()..failAfter = 3;
      await _open(tester, auth: auth, data: data);
      await _openDeletion(tester);

      await _confirm(tester, auth.password);
      await tester.pumpAndSettle();

      expect(find.textContaining("didn't finish"), findsOneWidget);
      expect(find.byType(DeleteAccountScreen), findsOneWidget);
      expect(auth.calls, isNot(contains('deleteAccount')));
      // The account still exists, so unsynced work must be kept.
      expect(data.localCopyClears, 0);

      data.failAfter = null;
      await _confirm(tester, auth.password);
      await tester.pumpAndSettle();

      expect(data.documents, isEmpty);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('failing to clear the offline copy still ends signed out', (
      tester,
    ) async {
      final auth = FakeAuthRepository(user: testUser);
      final data = FakeAccountDataStore()..failClear = true;
      await _open(tester, auth: auth, data: data);
      await _openDeletion(tester);

      await _confirm(tester, auth.password);
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Your account was deleted.'), findsOneWidget);
    });

    testWidgets('a retry works if only the account was left', (tester) async {
      final auth = FakeAuthRepository(user: testUser)
        ..deleteFailure = AuthFailure.network;
      final data = FakeAccountDataStore();
      await _open(tester, auth: auth, data: data);
      await _openDeletion(tester);

      await _confirm(tester, auth.password);
      await tester.pumpAndSettle();
      expect(find.textContaining("didn't finish"), findsOneWidget);
      expect(data.localCopyClears, 0);

      auth.deleteFailure = null;
      await _confirm(tester, auth.password);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('while running it cannot be left or repeated, and the profile '
        'sync waits', (tester) async {
      final auth = FakeAuthRepository(user: testUser);
      final profiles = FakeProfileRepository()
        ..user = emptyUser
        ..publicProfile = emptyPublicProfile;
      final data = FakeAccountDataStore();
      await _open(tester, auth: auth, profiles: profiles, data: data);
      await _openDeletion(tester);
      final syncs = profiles.calls.length;
      auth.gate = Completer<void>();
      data.gate = Completer<void>();

      await _confirm(tester, auth.password);
      await tester.pump();
      expect(find.textContaining("Don't close the app"), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(DeleteAccountScreen), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      // The password is confirmed and data is being removed. Even a retry of
      // the sync must not recreate documents now.
      auth.gate!.complete();
      await tester.pump();
      containerOf(tester).invalidate(profileSyncProvider);
      await tester.pump();
      await tester.pump();
      expect(profiles.calls, hasLength(syncs));

      data.gate!.complete();
      await tester.pumpAndSettle();
      expect(auth.calls, ['reauthenticate', 'deleteAccount']);
      expect(profiles.calls, hasLength(syncs));
    });
  });
}
