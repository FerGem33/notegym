import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:flutter/foundation.dart';

/// How long a request that needs the server waits before giving up.
const serverTimeout = Duration(seconds: 15);

DataFailure dataFailureFromCode(String code) => switch (code) {
  'unavailable' || 'deadline-exceeded' || 'aborted' => DataFailure.network,
  'permission-denied' || 'unauthenticated' => DataFailure.permissionDenied,
  _ => DataFailure.unknown,
};

/// Turns any error into a [DataException].
DataException toDataException(Object error) {
  if (error is DataException) return error;
  if (error is FormatException) {
    return const DataException(DataFailure.invalidData);
  }
  final failure = switch (error) {
    FirebaseException() => dataFailureFromCode(error.code),
    TimeoutException() => DataFailure.network,
    _ => DataFailure.unknown,
  };
  // The kind only: messages can contain document paths with user IDs.
  if (kDebugMode) debugPrint('Data request failed: ${failure.name}');
  return DataException(failure);
}

Future<T> guardData<T>(Future<T> Function() action) async {
  try {
    return await action();
  } catch (error) {
    throw toDataException(error);
  }
}
