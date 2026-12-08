# Gapai

Touchpad mengambang untuk ponsel Android yang **sebagian layarnya tidak bisa disentuh**.

Jari tetap di area yang masih hidup. Kursor yang bergerak, dan ketukan di touchpad menjadi klik di ujung kursor — termasuk tombol yang ada di area mati.

Ini bukan aplikasi satu-tangan biasa. Panelnya bisa diletakkan di **bawah, atas, kiri, atau kanan**, lalu digeser kalau ikut tertutup area rusak.

## Cara pakai

1. Pasang APK rilis (lihat di bawah).
2. Buka Gapai.
3. Izinkan **tampil di atas aplikasi lain**.
4. Pada Android 13+, buka Info aplikasi Gapai → menu titik tiga → **Izinkan pengaturan terbatas**. Langkah ini wajib untuk APK yang dipasang di luar Play Store.
5. Buka Aksesibilitas, nyalakan layanan **Gapai**, lalu setujui.
6. Izinkan notifikasi, lalu ketuk **Mulai touchpad**.
7. Letakkan panel di sisi yang masih merespons.

Gerakkan satu jari di bidang touchpad untuk menggeser kursor. Ketuk singkat untuk klik. Dua jari menggulir. **Tahan** menekan lama. **Seret** mengangkat objek lalu mengikuti jari. **Balik**, **Awal**, dan **Menu** adalah navigasi sistem.

Kalau panel sendiri jatuh ke area mati, geser tulisan **Gapai** di kepala panel, atau buka notifikasi Gapai lalu pilih **Bawah** atau **Atas**. Kiri dan kanan ada di halaman Setelan.

## Mengambil APK

Setiap push ke `main` menjalankan [GitHub Actions](https://github.com/myusp/gapai/actions). Unduh artifact **gapai-release**. APK ini ditandatangani dengan kunci debug supaya bisa langsung dipasang; jangan memakainya untuk Play Store.

Bisa juga membangun sendiri:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Butuh Flutter stable (proyek ini dibuat dengan Flutter 3.50 / Dart 3.14) dan Android SDK. Aplikasi menargetkan Android 8 ke atas.

## Arsitektur

Mengikuti panduan arsitektur Flutter (UI / data, MVVM, aliran data satu arah):

- **View** hanya menggambar state dan meneruskan ketukan.
- **ViewModel** (`ChangeNotifier`) memegang state layar dan perintah.
- **Repository** adalah satu-satunya sumber pengaturan dan status layanan.
- **Service** `MethodChannel` (`app.gapai.touchpad/bridge`) membungkus Android, tanpa menyimpan state.

Touchpad, kursor, dan gerakan sentuh **bukan** widget Flutter. Layanan aksesibilitas dan jendela overlay harus hidup di atas aplikasi lain, jadi bagian itu ditulis di Kotlin dan diperintah dari Flutter. Setelan disimpan di `SharedPreferences` yang sama, supaya overlay tetap jalan saat UI Flutter ditutup.

Navigasi memakai `go_router`. Layar lebar memakai `NavigationRail`, layar sempit memakai `NavigationBar`.

## Izin

| Izin | Untuk apa |
| --- | --- |
| Tampil di atas aplikasi | Panel touchpad dan kursor |
| Layanan aksesibilitas | Klik, tekan lama, usap, seret, navigasi, tangkapan layar |
| Notifikasi | Layanan latar depan, plus tombol pindah panel |
| Abaikan optimasi baterai | Supaya sistem tidak mematikan layanan |
| Mulai saat boot | Opsional, lewat setelan |

Layanan aksesibilitas hanya dipakai untuk gerakan yang Anda minta. Aplikasi tidak membaca isi layar untuk dikirim ke mana pun.
