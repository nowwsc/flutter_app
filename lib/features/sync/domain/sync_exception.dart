class SyncException implements Exception {
  const SyncException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'SyncException: $message';
}
