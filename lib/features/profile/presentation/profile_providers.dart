import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/core/settings/locale_controller.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/profile/data/firestore_profile_repository.dart';
import 'package:final_proyect/features/profile/domain/profile_repository.dart';
import 'package:final_proyect/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart'
    show WidgetsBinding, basicLocaleListResolution;
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => FirestoreProfileRepository(FirebaseFirestore.instance),
);

/// True while the account is being deleted, so the sync can't recreate
/// documents that were just removed.
final accountDeletionInProgressProvider =
    NotifierProvider<AccountDeletionInProgress, bool>(
      AccountDeletionInProgress.new,
    );

class AccountDeletionInProgress extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

/// Creates or repairs the signed-in user's profile documents. The app watches
/// it, so it runs on every sign-in, restored session and language change.
final profileSyncProvider = FutureProvider<void>((ref) async {
  final uid = ref.watch(sessionProvider.select((session) => session.value?.id));
  // Wait until registration has saved the name.
  final registering = ref.watch(registrationInProgressProvider);
  final chosenLocale = ref.watch(localeControllerProvider);
  // If a deletion fails, this runs again and restores what is missing.
  final deleting = ref.watch(accountDeletionInProgressProvider);
  if (uid == null || registering || deleting) return;

  // Read from the repository: the session stream may not have caught up with
  // a name saved a moment ago.
  final account = ref.read(authRepositoryProvider).currentUser;
  if (account == null || account.id != uid) return;
  final unsaved = ref.read(unsavedNameProvider);

  await ref
      .read(profileRepositoryProvider)
      .ensureProfile(
        uid: uid,
        accountName:
            account.displayName ?? (unsaved?.uid == uid ? unsaved?.name : null),
        // The language on screen, even when it follows the phone.
        language:
            (chosenLocale ??
                    basicLocaleListResolution(
                      WidgetsBinding.instance.platformDispatcher.locales,
                      AppLocalizations.supportedLocales,
                    ))
                .languageCode,
      );
}, retry: profileSyncRetry);

/// Retries with growing delays while it could succeed later, such as offline.
/// A rejected or invalid profile waits for the next sign-in or app start.
Duration? profileSyncRetry(int retryCount, Object error) {
  const retryable = {DataFailure.network, DataFailure.unknown};
  if (error is! DataException || !retryable.contains(error.failure)) {
    return null;
  }
  return Duration(seconds: min(60, 2 << min(retryCount, 5)));
}
