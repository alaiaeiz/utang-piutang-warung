# Utang-Piutang Warung

Aplikasi mobile Android untuk membantu pemilik warung mencatat utang pelanggan (kasbon), mencatat cicilan atau pelunasan, memantau total piutang, dan mendapat pengingat saat utang mendekati atau melewati jatuh tempo.

Tugas Akhir mata kuliah Pemrograman Sistem Mobile.

## Fitur Utama
- Autentikasi: register, login, logout, dan sesi tetap tersimpan setelah aplikasi ditutup
- Dashboard: total piutang, jumlah pelanggan berutang, dan utang mendekati jatuh tempo
- Manajemen pelanggan: tambah, lihat, edit, dan hapus
- Pencatatan utang dengan tanggal transaksi, keterangan, dan jatuh tempo
- Pencatatan cicilan sebagian maupun pelunasan
- Riwayat transaksi per pelanggan
- Notifikasi lokal pengingat jatuh tempo
- Penyimpanan lokal (SQLite) agar fitur inti tetap bisa dipakai tanpa internet

## Teknologi

| Kebutuhan | Teknologi |
|---|---|
| Framework | Flutter & Dart |
| State management, route, binding | GetX |
| Autentikasi | Firebase Authentication (email & password) |
| Data jarak jauh | Cloud Firestore |
| Penyimpanan lokal | SQLite (`sqflite`) |
| Notifikasi | `flutter_local_notifications` |
| Format tanggal dan uang | `intl` |

## Arsitektur

Kode dipisah menjadi model, service, controller, dan view. Logika bisnis (perhitungan sisa utang dan status) berada di service, bukan di widget.

```
lib/
├── main.dart
└── app/
    ├── bindings/      # GetX Binding (injeksi dependency per halaman)
    ├── routes/        # Nama route dan daftar halaman
    ├── data/
    │   ├── models/    # Customer, Debt, Payment
    │   └── local/     # SQLite
    ├── services/      # Auth, Firestore, sinkronisasi, notifikasi, perhitungan
    ├── modules/       # Satu folder per fitur (view + controller)
    └── widgets/       # Komponen UI yang dipakai ulang
```

## Cara Menjalankan

### Prasyarat
- Flutter SDK (stabil) dan Android Studio
- Akun Google untuk Firebase
- HP Android dengan USB Debugging, atau emulator

### Langkah
1. Clone repository:
   ```bash
   git clone https://github.com/<username>/utang-piutang-warung.git
   cd utang-piutang-warung
   git checkout develop
   ```
2. Pasang dependency:
   ```bash
   flutter pub get
   ```
3. Hubungkan dengan Firebase project sendiri (lihat bagian Konfigurasi Firebase).
4. Jalankan:
   ```bash
   flutter run
   ```

### Konfigurasi Firebase
1. Buat project di Firebase Console.
2. Aktifkan **Authentication → Email/Password**.
3. Buat **Firestore Database**.
4. Jalankan `flutterfire configure` untuk membuat `lib/firebase_options.dart`.
5. Daftarkan SHA-1 debug di Project settings → Android app. Ambil nilainya dengan `./gradlew signingReport` di folder `android/`.

> File `google-services.json` dan `firebase_options.dart` berisi konfigurasi client. Jangan pernah meng-commit file service account atau kunci admin.

## Alur Git

- `main`: versi stabil untuk pengumpulan
- `develop`: integrasi fitur
- `feature/<nama-fitur>`: pengembangan per fitur (contoh: `feature/auth`, `feature/customers`)

Commit menggunakan format `tipe: deskripsi`, misalnya `feat: tambah form pelanggan` atau `fix: validasi nominal`.

## Catatan Keamanan

- Firestore saat ini masih dalam **Test mode**, yang membuka akses selama 30 hari. Sebelum pengumpulan, aturan keamanan (Security Rules) harus diperketat agar hanya pengguna yang login dapat mengakses data miliknya sendiri.

## Known Issues

- `TextEditingController` di halaman Login dan Register dibuat di dalam `build`, sehingga dibuat ulang setiap widget digambar. Akan dirapikan dengan memindahkannya ke controller atau `StatefulWidget`.
- Pengecekan sesi di Splash memakai jeda 1 detik. Idealnya menunggu `authStateChanges()`.
- Sinkronisasi offline masih sederhana (aturan `updated_at` dan `is_synced`).
