import 'package:flutter/foundation.dart';
import 'package:gapai/data/repositories/touchpad_repository.dart';
import 'package:gapai/domain/models/bridge_status.dart';
import 'package:gapai/domain/touchpad_failure.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required this._repository});

  final TouchpadRepository _repository;

  BridgeStatus status = BridgeStatus.unknown;
  bool busy = false;
  String? error;

  Future<void> refresh() async {
    try {
      status = await _repository.status();
      error = null;
    } on TouchpadFailure catch (failure) {
      error = failure.message;
    }
    notifyListeners();
  }

  Future<void> toggle() async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      if (status.running) {
        await _repository.stop();
      } else {
        if (!status.overlayGranted) {
          error = 'Izinkan tampil di atas aplikasi terlebih dahulu.';
          return;
        }
        if (!status.accessibilityEnabled) {
          error = 'Aktifkan layanan aksesibilitas Gapai terlebih dahulu.';
          return;
        }
        if (!status.notificationGranted) {
          await _repository.requestNotifications();
          error = 'Izinkan notifikasi, lalu ketuk Mulai lagi.';
          return;
        }
        await _repository.start();
      }
      status = await _repository.status();
    } on TouchpadFailure catch (failure) {
      error = failure.message;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> requestOverlay() => _open(_repository.requestOverlay);

  Future<void> openAccessibility() => _open(_repository.openAccessibilitySettings);

  Future<void> requestNotifications() => _open(_repository.requestNotifications);

  Future<void> requestBattery() => _open(_repository.requestBatteryExemption);

  Future<void> _open(Future<void> Function() action) async {
    try {
      await action();
    } on TouchpadFailure catch (failure) {
      error = failure.message;
      notifyListeners();
    }
  }
}
