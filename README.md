Jejak Dana - Aplikasi Pencatat Keuangan Flutter

Panduan Instalasi & Konfigurasi Firebase
Langkah 1: Persiapan Tools
Pastikan Anda sudah menginstal alat bantu berikut di komputer Anda.

1. Install Node.js: Diperlukan untuk menjalankan Firebase CLI.
2. Install Firebase CLI: Buka terminal dan jalankan:
   npm install -g firebase-tools
3. Install FlutterFire CLI: Di terminal, jalankan:
   dart pub global activate flutterfire_cli
4. Login ke Firebase: Di terminal, jalankan dan ikuti proses login di browser:
   firebase login

Langkah 2: Membuat Proyek Firebase
Anda harus membuat proyek Firebase baru untuk menampung data aplikasi.

1. Buka Firebase Console.
2. Klik "Add project" atau "Buat proyek".
3. Beri nama proyek Anda (misalnya, jejak-dana-testing atau nama unik lainnya).
4. Nonaktifkan Google Analytics untuk saat ini (opsional) dan klik "Create project".
5. Setelah proyek jadi, tetap di halaman Firebase Console dan aktifkan layanan yang kita butuhkan:
   - Authentication:
     - Pergi ke Build > Authentication > Sign-in method.
     - Aktifkan "Email/Password". Ini adalah satu-satunya yang kita perlukan.
   - Firestore Database:
     - Pergi ke Build > Firestore Database > Create database.
     - Pilih "Start in test mode" (Mulai dalam mode uji).
     - Pilih lokasi server (misalnya, asia-southeast2 Jakarta). Klik "Enable".

Langkah 3: Menghubungkan Flutter ke Firebase
Perintah ini akan secara otomatis mengkonfigurasi proyek Flutter Anda untuk terhubung ke proyek Firebase baru.

1. Buka terminal di folder root proyek jejak_dana Anda.
2. Jalankan perintah:
   flutterfire configure
3. Saat ditanya Would you prefer to reuse the values in your existing firebase.json file..., ketik n (untuk 'no') lalu tekan Enter.
4. Gunakan tombol panah untuk memilih proyek Firebase baru yang baru saja Anda buat.
5. Pilih platform yang ingin dikonfigurasi (misalnya android dan ios). Tekan Enter.
6. Perintah ini akan secara otomatis membuat file lib/firebase_options.dart yang baru dan mendaftarkan aplikasi Anda di Firebase.

Langkah 4: Konfigurasi Database (Firestore)
Aplikasi ini memerlukan satu "Indeks" khusus agar bisa memfilter kategori berdasarkan tipe (Pemasukan/Pengeluaran).

1. Di Firebase Console, pergi ke Build > Firestore Database > Indexes.
2. Klik "Create index" (atau "Composite").
3. Collection ID: Masukkan categories.
4. Fields to index:
   - Field 1: type, Order: Ascending.
   - Klik "Add field".
   - Field 2: name, Order: Ascending.
5. Query scope: Pilih Collection group (Grup koleksi).
6. Klik "Create". Proses pembuatan indeks ini memerlukan waktu beberapa menit. Tunggu hingga statusnya "Enabled".

Langkah 5: Menjalankan Aplikasi
Setelah semua langkah di atas selesai, Anda siap menjalankan aplikasi.

1. Di terminal (di folder root proyek), bersihkan build lama:
   flutter clean
2. Unduh semua paket (yang sudah disederhanakan di pubspec.yaml):
   flutter pub get
3. Jalankan aplikasi:
   flutter run

Membangun Aplikasi (Build APK)
Untuk membuat file .apk rilis yang dapat diinstal di perangkat Android:

1. Buka terminal di folder root proyek.
2. Jalankan perintah:
   flutter build apk --release
3. File aplikasi Anda akan tersedia di: build/app/outputs/flutter-apk/app-release.apk.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
