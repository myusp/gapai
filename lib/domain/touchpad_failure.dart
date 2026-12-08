final class TouchpadFailure implements Exception {
  TouchpadFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
