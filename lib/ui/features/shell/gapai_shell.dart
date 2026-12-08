import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class GapaiShell extends StatelessWidget {
  const GapaiShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _go(int index) {
    navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _go,
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.touch_app_outlined),
                      label: Text('Touchpad'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.swipe),
                      label: Text('Gerak'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.tune),
                      label: Text('Setelan'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      label: Text('Panduan'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: navigationShell),
              ],
            ),
          );
        }

        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _go,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.touch_app_outlined), label: 'Touchpad'),
              NavigationDestination(icon: Icon(Icons.swipe), label: 'Gerak'),
              NavigationDestination(icon: Icon(Icons.tune), label: 'Setelan'),
              NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Panduan'),
            ],
          ),
        );
      },
    );
  }
}
