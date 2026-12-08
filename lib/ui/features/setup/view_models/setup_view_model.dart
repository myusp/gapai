import 'package:flutter/foundation.dart';
import 'package:gapai/data/repositories/touchpad_repository.dart';
import 'package:gapai/domain/models/touchpad_settings.dart';
import 'package:gapai/domain/touchpad_failure.dart';

class SetupViewModel extends ChangeNotifier {
  SetupViewModel({required this._repository});

  final TouchpadRepository _repository;

  int step = 0;
  PadAnchor workingEdge = PadAnchor.bottom;
  bool busy = false;
  String? message;

  void choose(PadAnchor edge) {
    workingEdge = edge;
    notifyListeners();
  }

  void next() {
    step = (step + 1).clamp(0, 3);
    notifyListeners();
  }

  void back() {
    step = (step - 1).clamp(0, 3);
    notifyListeners();
  }

  Future<void> requestOverlay() async {
    await _run(_repository.requestOverlay);
  }

  Future<void> openAccessibility() async {
    await _run(_repository.openAccessibilitySettings);
  }

  Future<bool> finish() async {
    busy = true;
    message = null;
    notifyListeners();
    try {
      final current = await _repository.load();
      await _repository.save(
        current.copyWith(anchor: workingEdge, onboarded: true),
      );
      await _repository.place(workingEdge);
      final status = await _repository.status();
      if (status.ready) {
        await _repository.start();
        message = 'Touchpad menyala di sisi yang masih bisa disentuh.';
        return true;
      }
      message = 'Pengaturan tersimpan. Nyalakan izin yang belum aktif, lalu mulai dari beranda.';
      return true;
    } on TouchpadFailure catch (failure) {
      message = failure.message;
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on TouchpadFailure catch (failure) {
      message = failure.message;
      notifyListeners();
    }
  }
}
