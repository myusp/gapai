/// Pure pointer math shared by the overlay and tests.
abstract final class PadGeometry {
  static ({double x, double y}) moveCursor({
    required double x,
    required double y,
    required double dx,
    required double dy,
    required double sensitivity,
    required double width,
    required double height,
  }) {
    final nextX = (x + dx * sensitivity).clamp(0, width).toDouble();
    final nextY = (y + dy * sensitivity).clamp(0, height).toDouble();
    return (x: nextX, y: nextY);
  }

  /// A finger-up is a click when the finger barely moved and lifted quickly.
  static bool isTap({required double distance, required int elapsedMs}) {
    return distance < 18 && elapsedMs >= 0 && elapsedMs < 320;
  }

  /// The touchpad belongs on the edge the user can still touch.
  static String anchorForWorkingEdge(String workingEdge) {
    switch (workingEdge) {
      case 'top':
      case 'bottom':
      case 'left':
      case 'right':
        return workingEdge;
      default:
        return 'bottom';
    }
  }
}
