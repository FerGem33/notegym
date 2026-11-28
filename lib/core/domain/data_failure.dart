/// Data errors the app knows how to react to.
enum DataFailure {
  /// Offline or the server didn't answer. Worth retrying.
  network,

  /// The security rules rejected the request. Retrying won't help.
  permissionDenied,

  /// A stored document doesn't have the expected shape.
  invalidData,
  unknown,
}

class DataException implements Exception {
  const DataException(this.failure);

  final DataFailure failure;

  @override
  String toString() => 'DataException(${failure.name})';
}
