import 'package:flutter/widgets.dart';
import 'package:gapai/app.dart';
import 'package:gapai/data/repositories/touchpad_repository.dart';
import 'package:gapai/data/services/platform_bridge_service.dart';
import 'package:gapai/ui/core/app_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = TouchpadRepository(bridge: MethodChannelBridge());
  final controller = AppController(repository);
  runApp(GapaiApp(controller: controller, repository: repository));
}
