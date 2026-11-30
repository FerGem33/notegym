import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/profile/domain/delete_account.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_account_data_store.dart';

void main() {
  test('removes every document, the code first and the user last', () async {
    final store = FakeAccountDataStore();
    final total = store.documents.length;

    await deleteAccountData(store, '1');

    expect(store.documents, isEmpty);
    expect(store.deleted, hasLength(total));
    expect(store.deleted.first, 'friendCodes/ABCD2345');
    expect(store.deleted.last, 'users/1');
    // New requests are blocked before the friendships are listed.
    expect(
      store.deleted.indexOf('friendCodes/ABCD2345'),
      lessThan(store.deleted.indexOf('friendships/1_2')),
    );
  });

  final steps = FakeAccountDataStore().documents.length;
  for (var done = 0; done < steps; done++) {
    test('a retry finishes after failing at delete ${done + 1}', () async {
      final store = FakeAccountDataStore()..failAfter = done;
      await expectLater(
        deleteAccountData(store, '1'),
        throwsA(isA<DataException>()),
      );
      expect(store.documents, hasLength(steps - done));

      // The fake refuses what the rules would, such as deleting twice.
      store.failAfter = null;
      await deleteAccountData(store, '1');

      expect(store.documents, isEmpty);
    });
  }

  test('running again after success does no harm', () async {
    final store = FakeAccountDataStore();
    await deleteAccountData(store, '1');
    await deleteAccountData(store, '1');
    expect(store.documents, isEmpty);
  });

  test('a code that now belongs to someone else is left alone', () async {
    final store = FakeAccountDataStore()..codeOwner = '9';

    await deleteAccountData(store, '1');

    expect(store.documents, {'friendCodes/ABCD2345'});
  });
}
