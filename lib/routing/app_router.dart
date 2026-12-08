import 'package:gapai/ui/core/app_controller.dart';
import 'package:gapai/ui/features/guide/views/guide_view.dart';
import 'package:gapai/ui/features/home/views/home_view.dart';
import 'package:gapai/ui/features/motions/views/motions_view.dart';
import 'package:gapai/ui/features/settings/views/settings_view.dart';
import 'package:gapai/ui/features/setup/views/setup_view.dart';
import 'package:gapai/ui/features/shell/gapai_shell.dart';
import 'package:go_router/go_router.dart';

GoRouter createRouter(AppController controller) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: controller,
    redirect: (context, state) {
      if (!controller.ready || controller.onboarded) return null;
      if (state.matchedLocation == '/setup') return null;
      return '/setup';
    },
    routes: [
      GoRoute(
        path: '/setup',
        builder: (context, state) => const SetupView(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return GapaiShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/motions',
                builder: (context, state) => const MotionsView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/guide',
                builder: (context, state) => const GuideView(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
