import 'dart:math';

import 'package:final_proyect/app/app.dart';
import 'package:final_proyect/app/router.dart';
import 'package:final_proyect/core/audio/audio_providers.dart';
import 'package:final_proyect/core/settings/language_store.dart';
import 'package:final_proyect/core/settings/locale_controller.dart';
import 'package:final_proyect/features/chords/presentation/chord_providers.dart';
import 'package:final_proyect/features/intervals/presentation/interval_providers.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/friends/presentation/friends_providers.dart';
import 'package:final_proyect/features/profile/presentation/delete_account_controller.dart';
import 'package:final_proyect/features/profile/presentation/stats_providers.dart';
import 'package:final_proyect/features/note_reading/presentation/note_round_controller.dart';
import 'package:final_proyect/features/profile/presentation/profile_providers.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fake_account_data_store.dart';
import 'fake_audio_engine.dart';
import 'fake_auth_repository.dart';
import 'fake_friends_repository.dart';
import 'fake_profile_repository.dart';
import 'fake_progress_repository.dart';
import 'fake_skill_stats_repository.dart';

/// Gives the test empty device storage.
void useEmptyPreferences() {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
}

/// Starts the app the way main() does, with a fake in place of Firebase.
/// Signed out unless [auth] says otherwise.
Future<void> pumpApp(
  WidgetTester tester, {
  LanguageStore? store,
  FakeAuthRepository? auth,
  FakeProfileRepository? profiles,
  FakeAudioEngine? audio,
  FakeProgressRepository? progress,
  FakeFriendsRepository? friends,
  FakeSkillStatsRepository? stats,
  FakeAccountDataStore? accountData,
  DateTime? now,
  DateTime Function()? clock,
  bool settle = true,
}) async {
  final languageStore = store ?? await PreferencesLanguageStore.load();
  await tester.pumpWidget(
    ProviderScope(
      // A new key discards all state, like restarting the app.
      key: UniqueKey(),
      overrides: [
        languageStoreProvider.overrideWithValue(languageStore),
        authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
        audioEngineProvider.overrideWithValue(audio ?? FakeAudioEngine()),
        friendsRepositoryProvider.overrideWithValue(
          friends ?? FakeFriendsRepository(),
        ),
        skillStatsRepositoryProvider.overrideWithValue(
          stats ?? FakeSkillStatsRepository(),
        ),
        accountDataStoreProvider.overrideWithValue(
          accountData ?? FakeAccountDataStore(),
        ),
        progressRepositoryProvider.overrideWithValue(
          progress ?? FakeProgressRepository(),
        ),
        clockProvider.overrideWithValue(
          clock ?? () => now ?? DateTime(2026, 11, 28, 12),
        ),
        roundRandomProvider.overrideWithValue(Random(1)),
        intervalRandomProvider.overrideWithValue(Random(1)),
        chordRandomProvider.overrideWithValue(Random(1)),
        profileRepositoryProvider.overrideWithValue(
          profiles ?? FakeProfileRepository(),
        ),
      ],
      child: const App(),
    ),
  );
  // Screens with a spinner never settle.
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

GoRouter routerOf(WidgetTester tester) =>
    containerOf(tester).read(routerProvider);

void useDeviceLocale(WidgetTester tester, String languageCode) {
  tester.platformDispatcher.localesTestValue = [Locale(languageCode)];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

/// For screens that may contain an endless spinner.
Future<void> pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tapFinder(tester, find.text(text));
}

Future<void> tapFinder(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
