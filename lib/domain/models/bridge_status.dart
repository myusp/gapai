final class BridgeStatus {
  const BridgeStatus({
    required this.overlayGranted,
    required this.accessibilityEnabled,
    required this.notificationGranted,
    required this.batteryIgnored,
    required this.running,
  });

  final bool overlayGranted;
  final bool accessibilityEnabled;
  final bool notificationGranted;
  final bool batteryIgnored;
  final bool running;

  static const unknown = BridgeStatus(
    overlayGranted: false,
    accessibilityEnabled: false,
    notificationGranted: false,
    batteryIgnored: false,
    running: false,
  );

  bool get ready => overlayGranted && accessibilityEnabled;

  factory BridgeStatus.fromJson(Map<String, Object?> json) {
    bool flag(String key) => json[key] == true;
    return BridgeStatus(
      overlayGranted: flag('overlayGranted'),
      accessibilityEnabled: flag('accessibilityEnabled'),
      notificationGranted: flag('notificationGranted'),
      batteryIgnored: flag('batteryIgnored'),
      running: flag('running'),
    );
  }
}
