import 'package:flutter/services.dart';
import 'package:gapai/data/services/platform_bridge_service.dart';
import 'package:gapai/domain/models/bridge_status.dart';
import 'package:gapai/domain/models/saved_motion.dart';
import 'package:gapai/domain/models/touchpad_settings.dart';
import 'package:gapai/domain/touchpad_failure.dart';

/// Single source of truth for touchpad settings and service state.
class TouchpadRepository {
  TouchpadRepository({required this._bridge});

  final PlatformBridgeService _bridge;
  TouchpadSettings? _cachedSettings;

  Future<TouchpadSettings> load() async {
    return _guard(() async {
      final settings = TouchpadSettings.fromJson(await _bridge.getSettings());
      _cachedSettings = settings;
      return settings;
    });
  }

  Future<void> save(TouchpadSettings settings) {
    return _guard(() async {
      final next = settings.clamped();
      _cachedSettings = next;
      await _bridge.saveSettings(next.toJson());
    });
  }

  Future<BridgeStatus> status() {
    return _guard(() async => BridgeStatus.fromJson(await _bridge.getStatus()));
  }

  Future<void> start() {
    return _guard(_bridge.start);
  }

  Future<void> stop() {
    return _guard(_bridge.stop);
  }

  Future<void> openAccessibilitySettings() {
    return _guard(_bridge.openAccessibilitySettings);
  }

  Future<void> requestOverlay() {
    return _guard(_bridge.requestOverlayPermission);
  }

  Future<void> requestNotifications() {
    return _guard(_bridge.requestNotificationPermission);
  }

  Future<void> requestBatteryExemption() {
    return _guard(_bridge.requestIgnoreBattery);
  }

  Future<void> place(PadAnchor anchor) {
    return _guard(() async {
      final current = _cachedSettings ?? await load();
      final next = current.copyWith(anchor: anchor);
      _cachedSettings = next;
      await _bridge.saveSettings(next.toJson());
      if (anchor != PadAnchor.free) {
        await _bridge.place(anchor.name);
      }
    });
  }

  Future<List<SavedMotion>> loadMotions() {
    return _guard(() async {
      final raw = await _bridge.getMotions();
      return raw.map(SavedMotion.fromJson).where((motion) => motion.points.isNotEmpty).toList();
    });
  }

  Future<void> saveMotions(List<SavedMotion> motions) {
    return _guard(() => _bridge.saveMotions(motions.map((motion) => motion.toJson()).toList()));
  }

  Future<void> playMotion(String id) {
    return _guard(() => _bridge.playMotion(id));
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PlatformException catch (error) {
      throw TouchpadFailure(error.message ?? 'Perintah ke Android gagal');
    } on MissingPluginException {
      throw TouchpadFailure('Fitur ini hanya berjalan di aplikasi Android.');
    }
  }
}
