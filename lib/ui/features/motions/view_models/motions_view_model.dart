import 'package:flutter/foundation.dart';
import 'package:gapai/data/repositories/touchpad_repository.dart';
import 'package:gapai/domain/models/saved_motion.dart';
import 'package:gapai/domain/touchpad_failure.dart';

class MotionsViewModel extends ChangeNotifier {
  MotionsViewModel({required this._repository});

  final TouchpadRepository _repository;

  List<SavedMotion> motions = const [];
  bool loaded = false;
  String? error;
  String? playingId;

  Future<void> load() async {
    try {
      motions = await _repository.loadMotions();
      error = null;
    } on TouchpadFailure catch (failure) {
      error = failure.message;
    } finally {
      loaded = true;
      notifyListeners();
    }
  }

  Future<void> rename(SavedMotion motion, String name) async {
    final next = name.trim();
    if (next.isEmpty) return;
    await _write(motions.map((item) => item.id == motion.id ? item.copyWith(name: next) : item).toList());
  }

  Future<void> toggleLarge(SavedMotion motion) async {
    await _write(
      motions.map((item) => item.id == motion.id ? item.copyWith(large: !item.large) : item).toList(),
    );
  }

  Future<void> remove(SavedMotion motion) async {
    await _write(motions.where((item) => item.id != motion.id).toList());
  }

  Future<void> play(SavedMotion motion) async {
    playingId = motion.id;
    notifyListeners();
    try {
      await _repository.playMotion(motion.id);
      error = null;
    } on TouchpadFailure catch (failure) {
      error = failure.message;
    } finally {
      playingId = null;
      notifyListeners();
    }
  }

  Future<void> _write(List<SavedMotion> next) async {
    motions = next;
    notifyListeners();
    try {
      await _repository.saveMotions(next);
      error = null;
    } on TouchpadFailure catch (failure) {
      error = failure.message;
      notifyListeners();
    }
  }
}
