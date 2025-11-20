# Elysium (elysium_2)

Geo-Catatan — A aplikasi Flutter sederhana untuk menyimpan catatan lokasi.

Deskripsi singkat: Proyek ini menampilkan aplikasi peta Flutter sederhana yang memungkinkan pengguna menambahkan catatan berbasis lokasi (catatan) dengan memilih tipe (Toko, Rumah, Kantor), melihat dan menghapus marker, serta menyimpan marker secara lokal agar tidak hilang saat aplikasi ditutup.

Tujuan: Disiapkan sebagai proyek mahasiswa singkat untuk menunjukkan penggunaan layanan lokasi, interaksi peta, dan penyimpanan lokal di Flutter untuk keperluan demonstrasi ke dosen.

Status: Prototype — bekerja di Android dan platform lain yang didukung Flutter (peta menggunakan tile OpenStreetMap).

Repository: Elysium_v2

Fitur
- Tambah marker: Tekan lama untuk menambahkan marker di lokasi beserta alamat hasil reverse-geocoding.
- Ikon marker kustom: Ikon/warna berbeda untuk tiap tipe catatan: `Toko` (toko), `Rumah` (rumah), `Kantor` (kantor).
- Hapus marker: Ketuk marker → buka detail → hapus.
- Penyimpanan: Marker disimpan secara lokal menggunakan `SharedPreferences` sehingga bertahan antar sesi.

Dependensi (ringkasan)
- `flutter_map` — menampilkan peta dan layer marker.
- `geolocator` — lokasi perangkat dan pengelolaan izin lokasi.
- `geocoding` — reverse geocoding (koordinat → alamat).
- `shared_preferences` — penyimpanan sederhana untuk marker yang disimpan.

Cara menjalankan (lokal)

- Prasyarat: SDK `Flutter` terpasang (kompatibel dengan Dart SDK >= 3.9). Disarankan menggunakan Android Studio atau VS Code.
- Kloning repo dan jalankan:

```powershell
git clone <repo-url>
cd e:\zami\mobile\elysium_2
flutter pub get
flutter run
```

Catatan tentang izin platform
- Android: File `android/app/src/main/AndroidManifest.xml` sudah berisi izin yang diperlukan: `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, dan `INTERNET`. Untuk Android 6.0+ aplikasi juga meminta izin lokasi saat runtime melalui `geolocator`.
- iOS: Jika menjalankan di iOS, tambahkan `NSLocationWhenInUseUsageDescription` ke `ios/Runner/Info.plist`.

Cara memakai aplikasi
- Buka aplikasi pada perangkat atau emulator dengan akses jaringan.
- Tekan lama pada peta untuk menambahkan catatan.
  - Isi teks catatan (opsional) dan pilih tipe (`Toko`, `Rumah`, `Kantor`).
- Ketuk marker yang sudah ada untuk melihat detail dan menghapusnya.
- Gunakan tombol mengambang (floating action button) untuk memusatkan peta ke lokasi Anda saat ini (akan meminta izin bila perlu).

Struktur proyek (file penting)
- `lib/main.dart` — UI utama dan logika peta (tambah, hapus, penyimpanan).
- `lib/catatan_model.dart` — model catatan dengan serialisasi JSON untuk penyimpanan.
- `android/app/src/main/AndroidManifest.xml` — manifest Android dan izin.
- `pubspec.yaml` — deklarasi dependensi.

