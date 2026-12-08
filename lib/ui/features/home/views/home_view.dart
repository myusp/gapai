import 'package:material_ui/material_ui.dart';
import 'package:gapai/ui/core/theme/gapai_theme.dart';
import 'package:gapai/ui/core/widgets/page_frame.dart';
import 'package:gapai/ui/features/home/view_models/home_view_model.dart';
import 'package:provider/provider.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeViewModel>().refresh();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<HomeViewModel>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Gapai')),
          body: PageFrame(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text(
                  'Jangkau area yang tidak merespons.',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Touchpad menempel di bagian layar yang masih hidup. Jari di situ menggerakkan kursor, ketukan mengklik di ujung kursor.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45),
                ),
                const SizedBox(height: 20),
                _RunCard(viewModel: viewModel),
                if (viewModel.error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    viewModel.error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const SizedBox(height: 16),
                Text('Izin', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                _PermissionCard(viewModel: viewModel),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RunCard extends StatelessWidget {
  const _RunCard({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final running = viewModel.status.running;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(running ? 'Touchpad menyala' : 'Touchpad mati'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: viewModel.busy ? null : viewModel.toggle,
              child: Text(running ? 'Hentikan touchpad' : 'Mulai touchpad'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final status = viewModel.status;
    return Card(
      child: Column(
        children: [
          _PermissionTile(
            title: 'Tampil di atas aplikasi',
            granted: status.overlayGranted,
            detail: 'Wajib, supaya panel touchpad bisa mengambang.',
            action: 'Izinkan',
            onPressed: viewModel.requestOverlay,
          ),
          const Divider(height: 1),
          _PermissionTile(
            title: 'Layanan aksesibilitas',
            granted: status.accessibilityEnabled,
            detail: 'Wajib, supaya ketukan sampai ke aplikasi lain.',
            action: 'Buka',
            onPressed: viewModel.openAccessibility,
          ),
          const Divider(height: 1),
          _PermissionTile(
            title: 'Notifikasi',
            granted: status.notificationGranted,
            detail: 'Supaya touchpad tidak dimatikan sistem.',
            action: 'Izinkan',
            onPressed: viewModel.requestNotifications,
          ),
          const Divider(height: 1),
          _PermissionTile(
            title: 'Abaikan optimasi baterai',
            granted: status.batteryIgnored,
            detail: 'Disarankan, supaya layanan tidak tidur.',
            action: 'Buka',
            onPressed: viewModel.requestBattery,
          ),
        ],
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.title,
    required this.granted,
    required this.detail,
    required this.action,
    required this.onPressed,
  });

  final String title;
  final bool granted;
  final String detail;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: Text(detail),
      isThreeLine: true,
      trailing: granted
          ? const Icon(Icons.check_circle, color: GapaiColors.ok)
          : TextButton(onPressed: onPressed, child: Text(action)),
    );
  }
}
