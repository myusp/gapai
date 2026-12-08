import 'package:material_ui/material_ui.dart';
import 'package:gapai/domain/models/touchpad_settings.dart';
import 'package:gapai/ui/core/theme/gapai_theme.dart';
import 'package:gapai/ui/core/widgets/page_frame.dart';
import 'package:gapai/ui/features/settings/view_models/settings_view_model.dart';
import 'package:provider/provider.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<SettingsViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SettingsViewModel>();
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final settings = viewModel.settings;
        return Scaffold(
          appBar: AppBar(title: const Text('Setelan')),
          body: PageFrame(
            child: viewModel.loaded
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    children: [
                      Text('Letakkan di sisi yang masih hidup', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final anchor in const [
                            PadAnchor.bottom,
                            PadAnchor.top,
                            PadAnchor.left,
                            PadAnchor.right,
                          ])
                            ChoiceChip(
                              label: Text(_anchorLabel(anchor)),
                              selected: settings.anchor == anchor,
                              onSelected: (_) => viewModel.place(anchor),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _SliderTile(
                        label: 'Kecepatan kursor',
                        value: settings.sensitivity,
                        min: 0.6,
                        max: 4,
                        display: '${settings.sensitivity.toStringAsFixed(1)}×',
                        onChanged: (value) => viewModel.update(settings.copyWith(sensitivity: value)),
                      ),
                      _SliderTile(
                        label: 'Ukuran panel',
                        value: settings.scale,
                        min: 0.75,
                        max: 1.45,
                        display: settings.scale.toStringAsFixed(2),
                        onChanged: (value) => viewModel.update(settings.copyWith(scale: value)),
                      ),
                      _SliderTile(
                        label: 'Transparansi',
                        value: settings.opacity,
                        min: 0.45,
                        max: 1,
                        display: '${(settings.opacity * 100).round()}%',
                        onChanged: (value) => viewModel.update(settings.copyWith(opacity: value)),
                      ),
                      _SliderTile(
                        label: 'Ukuran kursor',
                        value: settings.cursorScale,
                        min: 0.7,
                        max: 2.2,
                        display: settings.cursorScale.toStringAsFixed(1),
                        onChanged: (value) => viewModel.update(settings.copyWith(cursorScale: value)),
                      ),
                      _SliderTile(
                        label: 'Lama tekan',
                        value: settings.longPressMs.toDouble(),
                        min: 250,
                        max: 1500,
                        display: '${settings.longPressMs} ms',
                        onChanged: (value) => viewModel.update(settings.copyWith(longPressMs: value.round())),
                      ),
                      _SliderTile(
                        label: 'Jarak usapan',
                        value: settings.swipeDistanceDp,
                        min: 80,
                        max: 480,
                        display: '${settings.swipeDistanceDp.round()} dp',
                        onChanged: (value) => viewModel.update(settings.copyWith(swipeDistanceDp: value)),
                      ),
                      const SizedBox(height: 8),
                      Text('Bentuk kursor', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      SegmentedButton<CursorStyle>(
                        segments: const [
                          ButtonSegment(value: CursorStyle.arrow, label: Text('Panah')),
                          ButtonSegment(value: CursorStyle.dot, label: Text('Titik')),
                          ButtonSegment(value: CursorStyle.cross, label: Text('Silang')),
                        ],
                        selected: {settings.cursorStyle},
                        onSelectionChanged: (value) {
                          viewModel.update(settings.copyWith(cursorStyle: value.first));
                        },
                      ),
                      const SizedBox(height: 16),
                      Text('Warna kursor', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final color in const [0xFFE25B45, 0xFFF4F0E8, 0xFF1A1C22, 0xFF3C9A68, 0xFFE2B15A])
                            _ColorDot(
                              color: color,
                              selected: settings.cursorColor == color,
                              onTap: () => viewModel.update(settings.copyWith(cursorColor: color)),
                            ),
                        ],
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Getar saat klik'),
                        value: settings.haptic,
                        onChanged: (value) => viewModel.update(settings.copyWith(haptic: value)),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Nyalakan lagi setelah ponsel menyala'),
                        value: settings.startOnBoot,
                        onChanged: (value) => viewModel.update(settings.copyWith(startOnBoot: value)),
                      ),
                      if (viewModel.error != null)
                        Text(viewModel.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    ],
                  )
                : const Center(child: CircularProgressIndicator()),
          ),
        );
      },
    );
  }
}

String _anchorLabel(PadAnchor anchor) {
  return switch (anchor) {
    PadAnchor.bottom => 'Bawah',
    PadAnchor.top => 'Atas',
    PadAnchor.left => 'Kiri',
    PadAnchor.right => 'Kanan',
    PadAnchor.free => 'Bebas',
  };
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.display,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String display;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text(display, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        Slider(value: value.clamp(min, max).toDouble(), min: min, max: max, onChanged: onChanged),
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.color, required this.selected, required this.onTap});

  final int color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Warna kursor',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Color(color),
            shape: BoxShape.circle,
            border: Border.all(color: selected ? GapaiColors.accent : GapaiColors.muted, width: selected ? 3 : 1),
          ),
        ),
      ),
    );
  }
}
