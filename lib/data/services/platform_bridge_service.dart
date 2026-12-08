import 'package:flutter/services.dart';

/// Platform plugin wrapper. Stateless: it does not cache or interpret models.
abstract class PlatformBridgeService {
  Future<Map<String, Object?>> getStatus();

  Future<Map<String, Object?>> getSettings();

  Future<void> saveSettings(Map<String, Object?> json);

  Future<void> start();

  Future<void> stop();

  Future<void> openAccessibilitySettings();

  Future<void> requestOverlayPermission();

  Future<void> requestNotificationPermission();

  Future<void> requestIgnoreBattery();

  Future<void> place(String anchor);

  Future<List<Map<String, Object?>>> getMotions();

  Future<void> saveMotions(List<Map<String, Object>> motions);

  Future<void> playMotion(String id);
}

class MethodChannelBridge implements PlatformBridgeService {
  MethodChannelBridge({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('app.gapai.touchpad/bridge');

  final MethodChannel _channel;

  @override
  Future<Map<String, Object?>> getStatus() {
    return _map('getStatus');
  }

  @override
  Future<Map<String, Object?>> getSettings() {
    return _map('getSettings');
  }

  @override
  Future<void> saveSettings(Map<String, Object?> json) {
    return _invoke('saveSettings', json);
  }

  @override
  Future<void> start() {
    return _invoke('start');
  }

  @override
  Future<void> stop() {
    return _invoke('stop');
  }

  @override
  Future<void> openAccessibilitySettings() {
    return _invoke('openAccessibilitySettings');
  }

  @override
  Future<void> requestOverlayPermission() {
    return _invoke('requestOverlayPermission');
  }

  @override
  Future<void> requestNotificationPermission() {
    return _invoke('requestNotificationPermission');
  }

  @override
  Future<void> requestIgnoreBattery() {
    return _invoke('requestIgnoreBattery');
  }

  @override
  Future<void> place(String anchor) {
    return _invoke('place', {'anchor': anchor});
  }

  @override
  Future<List<Map<String, Object?>>> getMotions() async {
    final raw = await _channel.invokeMethod<List<Object?>>('getMotions');
    if (raw == null) return const [];
    return raw.whereType<Map>().map((item) => Map<String, Object?>.from(item)).toList();
  }

  @override
  Future<void> saveMotions(List<Map<String, Object>> motions) {
    return _invoke('saveMotions', motions);
  }

  @override
  Future<void> playMotion(String id) {
    return _invoke('playMotion', {'id': id});
  }

  Future<Map<String, Object?>> _map(String method) async {
    final raw = await _channel.invokeMapMethod<String, Object?>(method);
    return raw ?? const {};
  }

  Future<void> _invoke(String method, [Object? arguments]) async {
    await _channel.invokeMethod<void>(method, arguments);
  }
}
