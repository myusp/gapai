import 'package:flutter/foundation.dart';
import 'package:gapai/data/repositories/touchpad_repository.dart';
import 'package:gapai/domain/models/touchpad_settings.dart';
import 'package:gapai/domain/touchpad_failure.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required this._repository});

  final TouchpadRepository _repository;

  TouchpadSettings settings = const TouchpadSettings();
  bool loaded = false;
  String? error;

  Future<void> load() async {
    try {
      settings = await _repository.load();
      error = null;
    } on TouchpadFailure catch (failure) {
      error = failure.message;
    } finally {
      loaded = true;
      notifyListeners();
    }
  }

  Future<void> update(TouchpadSettings next) async {
    settings = next.clamped();
    notifyListeners();
    try {
      await _repository.save(settings);
      error = null;
    } on TouchpadFailure catch (failure) {
      error = failure.message;
      notifyListeners();
    }
  }

  Future<void> place(PadAnchor anchor) async {
    await update(settings.copyWith(anchor: anchor));
    try {
      await _repository.place(anchor);
    } on TouchpadFailure catch (failure) {
      error = failure.message;
      notifyListeners();
    }
  }
}
