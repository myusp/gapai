import 'package:material_ui/material_ui.dart';
import 'package:gapai/data/repositories/touchpad_repository.dart';
import 'package:gapai/routing/app_router.dart';
import 'package:gapai/ui/core/app_controller.dart';
import 'package:gapai/ui/core/theme/gapai_theme.dart';
import 'package:gapai/ui/features/home/view_models/home_view_model.dart';
import 'package:gapai/ui/features/motions/view_models/motions_view_model.dart';
import 'package:gapai/ui/features/settings/view_models/settings_view_model.dart';
import 'package:gapai/ui/features/setup/view_models/setup_view_model.dart';
import 'package:provider/provider.dart';

class GapaiApp extends StatefulWidget {
  const GapaiApp({required this.controller, required this.repository, super.key});

  final AppController controller;
  final TouchpadRepository repository;

  @override
  State<GapaiApp> createState() => _GapaiAppState();
}

class _GapaiAppState extends State<GapaiApp> {
  late final _router = createRouter(widget.controller);

  @override
  void initState() {
    super.initState();
    widget.controller.load();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<TouchpadRepository>.value(value: widget.repository),
        ChangeNotifierProvider<AppController>.value(value: widget.controller),
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(repository: widget.repository),
        ),
        ChangeNotifierProvider(
          create: (_) => MotionsViewModel(repository: widget.repository),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsViewModel(repository: widget.repository),
        ),
        ChangeNotifierProvider(
          create: (_) => SetupViewModel(repository: widget.repository),
        ),
      ],
      child: MaterialApp.router(
        title: 'Gapai',
        theme: gapaiTheme(Brightness.light),
        darkTheme: gapaiTheme(Brightness.dark),
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
