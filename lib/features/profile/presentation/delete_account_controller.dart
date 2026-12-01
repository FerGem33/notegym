import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/auth/domain/auth_failure.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/profile/data/firestore_account_data_store.dart';
import 'package:final_proyect/features/profile/domain/delete_account.dart';
import 'package:final_proyect/features/profile/presentation/profile_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final accountDataStoreProvider = Provider<AccountDataStore>(
  (ref) => FirestoreAccountDataStore(FirebaseFirestore.instance),
);

sealed class DeleteAccountError {
  const DeleteAccountError();
}

/// The password couldn't be confirmed. Nothing was deleted.
class NotConfirmed extends DeleteAccountError {
  const NotConfirmed(this.failure);

  final AuthFailure failure;
}

/// It stopped partway. Running it again finishes the job.
class Unfinished extends DeleteAccountError {
  const Unfinished();
}

class DeleteAccountState {
  const DeleteAccountState({this.isDeleting = false, this.error});

  final bool isDeleting;
  final DeleteAccountError? error;
}

final deleteAccountProvider =
    NotifierProvider.autoDispose<DeleteAccountController, DeleteAccountState>(
      DeleteAccountController.new,
    );

/// Confirms the password, deletes the stored data and then the account. The
/// order matters: only a signed-in user can reach their data.
class DeleteAccountController extends Notifier<DeleteAccountState> {
  @override
  DeleteAccountState build() => const DeleteAccountState();

  /// Returns true once the account is gone; the app then signs out by itself.
  Future<bool> delete(String password) async {
    if (state.isDeleting) return false;
    // Read now: this controller may be disposed before the work ends.
    final auth = ref.read(authRepositoryProvider);
    final store = ref.read(accountDataStoreProvider);
    final inProgress = ref.read(accountDeletionInProgressProvider.notifier);
    final uid = auth.currentUser?.id;

    void finish([DeleteAccountError? error]) {
      if (ref.mounted) state = DeleteAccountState(error: error);
    }

    if (uid == null) {
      finish(const NotConfirmed(AuthFailure.unknown));
      return false;
    }
    state = const DeleteAccountState(isDeleting: true);
    // Stops Riverpod from disposing the controller while it works.
    final keepAlive = ref.keepAlive();
    try {
      try {
        await auth.reauthenticate(password: password);
      } on AuthException catch (error) {
        finish(NotConfirmed(error.failure));
        return false;
      }
      inProgress.set(true);
      try {
        await deleteAccountData(store, uid);
        await auth.deleteAccount();
        await _clearLocalCopy(store);
      } on DataException {
        finish(const Unfinished());
        return false;
      } on AuthException {
        finish(const Unfinished());
        return false;
      } finally {
        // After a failure, the profile sync restores what is missing.
        inProgress.set(false);
      }
      finish();
      return true;
    } finally {
      keepAlive.close();
    }
  }

  /// Best effort: the account is already deleted, so a failure here must not
  /// report the deletion as unfinished.
  Future<void> _clearLocalCopy(AccountDataStore store) async {
    try {
      await store.clearLocalCopy();
    } on DataException {
      if (kDebugMode) debugPrint('Could not clear the offline copy.');
    }
  }
}
