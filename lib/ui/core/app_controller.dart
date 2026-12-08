import 'package:flutter/foundation.dart';
import 'package:gapai/data/repositories/touchpad_repository.dart';
import 'package:gapai/domain/touchpad_failure.dart';

/// App-shell state: whether first-run setup is still required.
class AppController extends ChangeNotifier {
  AppController(this._repository);

  final TouchpadRepository _repository;
  bool ready = false;
  bool onboarded = false;
  String? error;

  Future<void> load() async {
    try {
      final settings = await _repository.load();
      onboarded = settings.onboarded;
      error = null;
    } on TouchpadFailure catch (failure) {
      error = failure.message;
    } finally {
      ready = true;
      notifyListeners();
    }
  }

  void markOnboarded() {
    onboarded = true;
    notifyListeners();
  }
}
