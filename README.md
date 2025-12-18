# KampungKu (jawara_kel3)

Aplikasi Flutter untuk manajemen kampung: autentikasi berperan, data warga, keuangan iuran, marketplace warga, riwayat aktivitas, dan dashboard metrik dengan backend Firebase + Cloudinary dan persistensi lokal.

## ✨ Ringkasan Fitur (tingkat produk)
- Autentikasi & otorisasi berbasis Firebase (role: admin/rt/rw/warga/bendahara)
- Data warga: CRUD, mutasi keluar, detail keluarga, pencarian/penyaringan
- Keuangan iuran: pencatatan, konfirmasi, riwayat transaksi, filter per peran
- Marketplace: unggah produk (kamera/galeri), cek kebersihan sayur via ML API, Cloudinary upload
- Riwayat aktivitas terpadu: gabungan keuangan, warga, marketplace (real-time)
- Dashboard: ringkasan metrik warga, transaksi, aktivitas
- Tema terang/gelap dengan persistensi lokal (SharedPreferences)
- Real-time data dengan Firestore streams; offline-friendly melalui cache lokal ringan

## 🏗️ Arsitektur Aplikasi (teks)
```
Flutter (UI Layer)
 ├─ Screens: dashboard, keuangan, data warga, marketplace, riwayat, settings
 ├─ State: Provider + ChangeNotifier (login, dashboard, data_warga, keuangan,
 │         market, riwayat, theme) → konsumsi Services, expose state & streams
 ├─ Services:
 │    • AuthService (Firebase Auth)
 │    • Firestore services: warga_service, keuangan_service, marketplace_service,
 │      aktivitas_service, dashboard_service
 │    • CloudinaryService (media upload)
 │    • VegetableCleanlinessService (ML API)
 │    • LocalStorageService (SharedPreferences)
 ├─ Models: mapping Firestore/API ke entity domain
 └─ Utils: auth_helper, formatters, image_picker_helper

Cloud / External
 ├─ Firebase Auth
 ├─ Firebase Firestore: users, warga_data, keuangan_iuran, marketplace_produk, aktivitas_riwayat
 ├─ Cloudinary: penyimpanan media produk
 └─ ML API: inspeksi kebersihan sayuran
```

## 🔄 Alur Utama (end-to-end)
- Login: UI → LoginViewModel → AuthService (Firebase Auth) → cache role di LocalStorage → route ke dashboard via AuthGate.
- Data warga: UI (DataWarga) → ViewModel → WargaService (Firestore) → StreamBuilder menampilkan daftar real-time; mutasi keluar update status_akun.
- Keuangan: UI (Keuangan/Input Pembayaran) → KeuanganViewModel → KeuanganService (Firestore) → Stream transaksi; konfirmasi oleh peran terkait.
- Marketplace: UI (Market/Jual Produk) → MarketViewModel → MarketplaceService + CloudinaryService; image picker (kamera/galeri) + ML API cek kebersihan.
- Riwayat: RiwayatService menggabungkan 3 stream (keuangan, warga, marketplace) → ViewModel → StreamBuilder di UI.
- Tema & preferensi: ThemeViewModel + LocalStorageService menyimpan pilihan dark/light dan sesi user lokal.

## 🧩 Modul & Folder
- `lib/auth_gate.dart` — kontrol alur login & routing awal via auth stream
- `lib/view_models/` — state management (Provider + ChangeNotifier) untuk setiap domain
- `lib/services/` — integrasi Firebase, Cloudinary, ML API, SharedPreferences
- `lib/app/` — layar fitur (dashboard, keuangan, data warga, marketplace, riwayat, settings)
- `lib/utils/` — helper (auth, formatter, image picker, config)
- `lib/models/` — model data/mapper Firestore & API

## 🛠️ Teknologi
- Flutter 3, Dart 3
- Firebase Auth & Firestore (streams, real-time queries)
- Provider (state management)
- SharedPreferences (persistensi lokal)
- Cloudinary (media upload)
- HTTP client (ML API kebersihan sayur)

## 👥 Tim Developer
1. Aryo Adi Putro - Front End Developer
2. Hamdan Azizul Hakim - Model Machine Learning
3. Muhammad Alif Febriansyah - Back End Developer
4. Sadiya Maritza - Front End Developer

## 🚀 Menjalankan Proyek
1) Pasang dependency: `flutter pub get`
2) Jalankan: `flutter run`
3) Uji tema: buka Settings page atau gunakan `ThemeToggleButton`

## 🔗 Integrasi Eksternal
- Firebase: Auth, Firestore
- Cloudinary: penyimpanan foto produk
- ML API: prediksi kebersihan sayuran (VegetableCleanlinessService)
