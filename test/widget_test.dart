import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gapai/data/repositories/touchpad_repository.dart';
import 'package:gapai/data/services/platform_bridge_service.dart';
import 'package:gapai/domain/models/saved_motion.dart';
import 'package:gapai/domain/models/touchpad_settings.dart';
import 'package:gapai/domain/pad_geometry.dart';
import 'package:gapai/ui/features/home/view_models/home_view_model.dart';
import 'package:gapai/ui/features/home/views/home_view.dart';
import 'package:provider/provider.dart';

void main() {
  test('cursor stays inside the screen', () {
    final moved = PadGeometry.moveCursor(
      x: 100,
      y: 20,
      dx: 30,
      dy: -40,
      sensitivity: 2,
      width: 200,
      height: 400,
    );
    expect(moved.x, 160);
    expect(moved.y, 0);
  });

  test('a short still finger is a tap', () {
    expect(PadGeometry.isTap(distance: 4, elapsedMs: 120), isTrue);
    expect(PadGeometry.isTap(distance: 40, elapsedMs: 120), isFalse);
    expect(PadGeometry.isTap(distance: 4, elapsedMs: 500), isFalse);
  });

  test('working edge becomes the touchpad anchor', () {
    expect(PadGeometry.anchorForWorkingEdge('left'), 'left');
    expect(PadGeometry.anchorForWorkingEdge('nope'), 'bottom');
  });

  test('settings clamp and survive a json roundtrip', () {
    const raw = TouchpadSettings(opacity: 9, sensitivity: 0.1, longPressMs: 10);
    final stored = raw.clamped().toJson();
    final again = TouchpadSettings.fromJson(stored);
    expect(again.opacity, 1);
    expect(again.sensitivity, 0.6);
    expect(again.longPressMs, 250);
    expect(again, TouchpadSettings.fromJson(again.toJson()));
  });

  test('a saved motion keeps its path', () {
    const motion = SavedMotion(
      id: '1',
      name: 'Bayar',
      large: true,
      points: [MotionPoint(0, 0.2), MotionPoint(1.4, -1)],
    );
    final again = SavedMotion.fromJson(motion.toJson());
    expect(again.name, 'Bayar');
    expect(again.large, isTrue);
    expect(again.points.last.x, 1);
    expect(again.points.last.y, 0);
    expect(again.isPath, isTrue);
  });

  testWidgets('home offers to start the touchpad', (tester) async {
    final repository = TouchpadRepository(bridge: FakeBridge());
    final viewModel = HomeViewModel(repository: repository);
    await tester.pumpWidget(
      ChangeNotifierProvider<HomeViewModel>.value(
        value: viewModel,
        child: const MaterialApp(home: HomeView()),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Mulai touchpad'), findsOneWidget);
    expect(find.text('Tampil di atas aplikasi'), findsOneWidget);
  });
}

class FakeBridge implements PlatformBridgeService {
  Map<String, Object?> settings = const TouchpadSettings().toJson();
  Map<String, Object?> status = const {
    'overlayGranted': false,
    'accessibilityEnabled': false,
    'notificationGranted': true,
    'batteryIgnored': false,
    'running': false,
  };

  @override
  Future<Map<String, Object?>> getSettings() async => settings;

  @override
  Future<Map<String, Object?>> getStatus() async => status;

  @override
  Future<void> saveSettings(Map<String, Object?> json) async {
    settings = json;
  }

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> openAccessibilitySettings() async {}

  @override
  Future<void> requestOverlayPermission() async {}

  @override
  Future<void> requestNotificationPermission() async {}

  @override
  Future<void> requestIgnoreBattery() async {}

  @override
  Future<void> place(String anchor) async {}

  @override
  Future<List<Map<String, Object?>>> getMotions() async => const [];

  @override
  Future<void> saveMotions(List<Map<String, Object>> motions) async {}

  @override
  Future<void> playMotion(String id) async {}
}
