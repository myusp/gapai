import 'package:material_ui/material_ui.dart';
import 'package:gapai/domain/models/saved_motion.dart';
import 'package:gapai/ui/core/widgets/page_frame.dart';
import 'package:gapai/ui/features/motions/view_models/motions_view_model.dart';
import 'package:provider/provider.dart';

class MotionsView extends StatefulWidget {
  const MotionsView({super.key});

  @override
  State<MotionsView> createState() => _MotionsViewState();
}

class _MotionsViewState extends State<MotionsView> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MotionsViewModel>().load();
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
      context.read<MotionsViewModel>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MotionsViewModel>();
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Koleksi gerak')),
          body: PageFrame(
            child: viewModel.loaded
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    children: [
                      Text(
                        'Simpan kursor, pakai lagi.',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Di touchpad, Titik menyimpan klik instan di posisi kursor. Rekam mengikuti jari dari titik awal ke titik akhir, lalu mengklik di ujungnya. Besar membuat tombol putar ulang lebih besar. Koleksi ini bisa diisi sampai 24 dan tetap ada setelah aplikasi ditutup.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45),
                      ),
                      if (viewModel.error != null) ...[
                        const SizedBox(height: 12),
                        Text(viewModel.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      ],
                      const SizedBox(height: 16),
                      if (viewModel.motions.isEmpty)
                        const Text('Belum ada gerak. Nyalakan touchpad, arahkan kursor, lalu tekan Titik atau Rekam.')
                      else
                        for (final motion in viewModel.motions)
                          _MotionTile(motion: motion, playing: viewModel.playingId == motion.id),
                    ],
                  )
                : const Center(child: CircularProgressIndicator()),
          ),
        );
      },
    );
  }
}

class _MotionTile extends StatelessWidget {
  const _MotionTile({required this.motion, required this.playing});

  final SavedMotion motion;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<MotionsViewModel>();
    final kind = motion.isPath ? 'Lintasan ${motion.points.length} titik' : 'Klik instan';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(motion.name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(kind),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                FilledButton(
                  onPressed: playing ? null : () => viewModel.play(motion),
                  style: motion.large
                      ? FilledButton.styleFrom(minimumSize: const Size(160, 56), textStyle: const TextStyle(fontSize: 18))
                      : null,
                  child: Text(playing ? 'Memutar…' : 'Putar'),
                ),
                TextButton(onPressed: () => _rename(context, viewModel), child: const Text('Ubah nama')),
                TextButton(
                  onPressed: () => viewModel.toggleLarge(motion),
                  child: Text(motion.large ? 'Ukuran biasa' : 'Tombol besar'),
                ),
                TextButton(onPressed: () => viewModel.remove(motion), child: const Text('Hapus')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _rename(BuildContext context, MotionsViewModel viewModel) async {
    final controller = TextEditingController(text: motion.name);
    final next = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nama gerak'),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 32,
            decoration: const InputDecoration(hintText: 'Bayar, menu, geser atas'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Simpan')),
          ],
        );
      },
    );
    controller.dispose();
    if (next != null) await viewModel.rename(motion, next);
  }
}
