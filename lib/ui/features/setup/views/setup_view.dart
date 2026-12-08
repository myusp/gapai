import 'package:material_ui/material_ui.dart';
import 'package:gapai/domain/models/touchpad_settings.dart';
import 'package:gapai/ui/core/app_controller.dart';
import 'package:gapai/ui/core/widgets/page_frame.dart';
import 'package:gapai/ui/features/setup/view_models/setup_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class SetupView extends StatelessWidget {
  const SetupView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SetupViewModel>();
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Siapkan Gapai')),
          body: PageFrame(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text('Langkah ${viewModel.step + 1} dari 4', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 12),
                switch (viewModel.step) {
                  0 => const _Welcome(),
                  1 => _EdgeStep(viewModel: viewModel),
                  2 => _PermissionStep(viewModel: viewModel),
                  _ => const _FinishStep(),
                },
                if (viewModel.message != null) ...[
                  const SizedBox(height: 12),
                  Text(viewModel.message!),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    if (viewModel.step > 0)
                      TextButton(onPressed: viewModel.back, child: const Text('Kembali')),
                    const Spacer(),
                    FilledButton(
                      onPressed: viewModel.busy
                          ? null
                          : () async {
                              if (viewModel.step < 3) {
                                viewModel.next();
                                return;
                              }
                              final ok = await viewModel.finish();
                              if (!ok || !context.mounted) return;
                              context.read<AppController>().markOnboarded();
                              context.go('/');
                            },
                      child: Text(viewModel.step < 3 ? 'Lanjut' : 'Selesai'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bagian layar yang mati tetap bisa diklik.'),
        SizedBox(height: 12),
        Text(
          'Gapai menaruh touchpad di sisi yang masih merespons. Gerakkan jari di touchpad untuk menggeser kursor, lalu ketuk untuk mengklik di posisi kursor — termasuk tombol yang ada di area rusak.',
        ),
      ],
    );
  }
}

class _EdgeStep extends StatelessWidget {
  const _EdgeStep({required this.viewModel});

  final SetupViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Sisi mana yang masih bisa disentuh?'),
        const SizedBox(height: 8),
        const Text('Touchpad akan menempel di sana. Nanti posisinya masih bisa digeser.'),
        const SizedBox(height: 16),
        for (final edge in const [PadAnchor.bottom, PadAnchor.top, PadAnchor.left, PadAnchor.right])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => viewModel.choose(edge),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: viewModel.workingEdge == edge
                      ? Theme.of(context).colorScheme.primaryContainer
                      : null,
                ),
                child: Text(_label(edge)),
              ),
            ),
          ),
      ],
    );
  }

  String _label(PadAnchor edge) {
    return switch (edge) {
      PadAnchor.bottom => 'Bawah masih hidup',
      PadAnchor.top => 'Atas masih hidup',
      PadAnchor.left => 'Kiri masih hidup',
      PadAnchor.right => 'Kanan masih hidup',
      PadAnchor.free => 'Bebas',
    };
  }
}

class _PermissionStep extends StatelessWidget {
  const _PermissionStep({required this.viewModel});

  final SetupViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Dua izin wajib'),
        const SizedBox(height: 12),
        FilledButton(onPressed: viewModel.requestOverlay, child: const Text('Izinkan tampil di atas aplikasi')),
        const SizedBox(height: 12),
        const Text(
          'Di Android 13 ke atas, APK yang dipasang manual perlu satu langkah tambahan sebelum aksesibilitas bisa diaktifkan: buka Info aplikasi Gapai, ketuk menu titik tiga, lalu Izinkan pengaturan terbatas.',
        ),
        const SizedBox(height: 12),
        FilledButton.tonal(
          onPressed: viewModel.openAccessibility,
          child: const Text('Buka pengaturan aksesibilitas'),
        ),
        const SizedBox(height: 8),
        const Text('Di daftar layanan, nyalakan Gapai dan setujui.'),
      ],
    );
  }
}

class _FinishStep extends StatelessWidget {
  const _FinishStep();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Cara pakai'),
        SizedBox(height: 8),
        Text('1. Jari satu di touchpad menggerakkan kursor.'),
        Text('2. Ketuk singkat untuk klik di ujung kursor.'),
        Text('3. Dua jari menggulir. Tombol Tahan menekan lama.'),
        Text('4. Seret mengangkat objek lalu mengikuti jari.'),
        Text('5. Kepala panel bisa digeser kalau posisinya jatuh ke area mati.'),
        SizedBox(height: 8),
        Text('Kalau panel tertutup area mati, geser tulisan Gapai. Notifikasi Gapai juga punya tombol Bawah dan Atas.'),
      ],
    );
  }
}
