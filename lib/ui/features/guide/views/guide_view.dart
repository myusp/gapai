import 'package:material_ui/material_ui.dart';
import 'package:gapai/ui/core/widgets/page_frame.dart';

class GuideView extends StatelessWidget {
  const GuideView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panduan')),
      body: PageFrame(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _Block(
              title: 'Kalau APK dipasang manual',
              body:
                  'Android 13 dan yang lebih baru memblokir layanan aksesibilitas dari aplikasi di luar Play Store sampai Anda mengizinkannya. Buka Setelan, cari Gapai, buka Info aplikasi, ketuk menu titik tiga di pojok, lalu pilih Izinkan pengaturan terbatas. Setelah itu baru aktifkan layanan Gapai di menu Aksesibilitas.',
            ),
            _Block(
              title: 'Mengklik area yang mati',
              body:
                  'Letakkan touchpad di sisi yang masih merespons. Geser jari untuk memindahkan kursor ke tombol yang tidak bisa disentuh, lalu ketuk touchpad sekali. Ketukan itu yang dikirim ke aplikasi di bawahnya.',
            ),
            _Block(
              title: 'Tombol di panel',
              body:
                  'Atas, bawah, kiri, dan kanan mengusap dari posisi kursor. Tahan menekan lama. Seret mengangkat item lalu mengikuti gerakan jari, lalu lepas untuk menjatuhkannya. Balik, Beranda, dan Menu adalah navigasi sistem. Notif membuka panel notifikasi. Foto mengambil tangkapan layar. Vol mengatur volume media. Kunci mematikan layar. Daya membuka menu daya.',
            ),
            _Block(
              title: 'Kalau panel sendiri terjebak',
              body:
                  'Tahan tulisan Gapai di kepala panel, lalu geser ke area yang hidup. Atau buka notifikasi Gapai lalu pilih Bawah atau Atas. Sisi kiri dan kanan ada di halaman Setelan. Tombol Kecil menyusutkan panel menjadi bola; ketuk bola itu untuk membuka lagi.',
            ),
            _Block(
              title: 'Dua jari',
              body: 'Gerakkan dua jari di touchpad untuk menggulir halaman di posisi kursor, tanpa memindahkan kursor.',
            ),
          ],
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(body, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45)),
        ],
      ),
    );
  }
}
