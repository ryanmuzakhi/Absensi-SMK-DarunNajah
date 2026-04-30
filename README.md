# 📱 Absensi SMK Darun Najah

Aplikasi Absensi Digital berbasis mobile untuk **Guru dan Admin** SMK Darun Najah.  
Dibangun menggunakan Flutter yang terhubung ke backend **Laragon (Apache + MySQL)** melalui REST API, sehingga proses presensi harian, perizinan, dan pemantauan riwayat kehadiran dapat dilakukan secara **real‑time** dan terpusat di database sekolah.

---

## ✨ Fitur Utama

### 👨‍🏫 Fitur Guru
- **Presensi Masuk & Pulang**  
  Dilengkapi fitur **Geofencing** (validasi lokasi GPS) dan **Selfie Camera** untuk memastikan kehadiran di area SMK Darun Najah sebelum data presensi dikirim ke server MySQL.
- **Form Perizinan**  
  Fitur pengajuan izin disertai dengan lampiran bukti foto yang di‑upload ke server Laragon.
- **Riwayat Presensi & Izin**  
  Menampilkan daftar riwayat kehadiran, absen, dan perizinan yang telah diajukan, diambil dari database MySQL.

### 👨‍🏫 Fitur Admin
- **Manajemen Data Pengguna**  
  Mengelola data pengguna (guru dan siswa) melalui dashboard admin yang di‑host di Laragon.
- **Pengaturan Area Geofencing**  
  Mengatur titik koordinat sekolah dan radius toleransi (misal 100 meter) untuk validasi lokasi presensi guru.
- **Laporan Absensi**  
  Melihat dan mengekspor laporan absensi per kelas, jurusan, mata pelajaran, dan per guru.

### 🔐 Fitur Umum
- **Autentikasi**  
  Login akun dan fitur lupa password yang di‑proses melalui API backend di Laragon.
- **Profil Pengguna**  
  Menampilkan informasi detail data diri pengguna (guru/admin) dari database MySQL.
- **Format Lokal**  
  Dukungan format tanggal dan waktu Bahasa Indonesia (`intl`).

---

## 🚀 Teknologi yang Digunakan

- **Framework Frontend:** [Flutter](https://flutter.dev/) (Dart)
- **Backend & Database:**  
  - Server: **Laragon** (Apache + PHP)  
  - Database: **MySQL** (menyimpan data `users`, `presensi`, `perizinan`, dan `setting_geofencing`)
- **Metode Komunikasi:**  
  - REST API (HTTP) untuk menghubungkan Flutter dengan backend Laravel/PHP di Laragon
- **Plugin Pendukung Flutter:**
  - `http`: untuk mengirim request ke API (login, presensi, izin, laporan)
  - `geolocator`: mendapatkan titik koordinat GPS untuk validasi geofencing
  - `image_picker`: mengambil foto selfie atau lampiran izin
  - `intl`: memformat tanggal dan waktu ke Bahasa Indonesia

---

## 📁 Struktur Proyek Flutter

Struktur folder sudah dibuat berdasarkan fitur:

```text
lib/
├── models/         # Model data (User, HistoryData, Absensi, Izin, dll)
├── pages/
│   ├── auth/       # Login & Forgot Password (request ke API /api/login)
│   ├── home/       # Home, History, & Profile (request ke /api/riwayat-presensi)
│   ├── guru/       # Form Absen & Izin Guru (POST ke API presensi & perizinan)
│   └── admin/      # Fitur admin (jika ada UI admin di Flutter)
├── utils/          # Konstanta warna & gaya (Constants)
├── widgets/        # Komponen UI yang dipakai berulang (Header, Nav, Card)
└── main.dart       # Entry point aplikasi
```

---

## 🛠️ Instalasi & Konfigurasi

1. **Clone Repositori**
   ```bash
   git clone https://github.com/aliakbar9/absensi_smk.git
   cd absensi_smk
   ```

2. **Dapatkan Dependencies**
   ```bash
   flutter pub get
   ```

3. **Konfigurasi Backend (Laragon)**
   - Pastikan folder backend API (misal `C:\laragon\www\absensi_api`) berisi:
     - File PHP atau Laravel (Lumen) untuk endpoint:
       - `/api/login`
       - `/api/presensi`
       - `/api/izin`
       - `/api/riwayat-presensi`
       - `/api/setting-geofencing`
     - Konfigurasi koneksi ke **MySQL** (username, password, nama database).
   - Jalankan server lewat Laragon:
     - Klik **Start All** (Apache & MySQL).
     - Pastikan API bisa diakses, misalnya:  
       `http://localhost/absensi_api/public/api/login`

4. **Konfigurasi URL API di Flutter**
   - Di proyek Flutter, atur `BASE_URL` di `utils/constants.dart` atau file konfigurasi:
     ```dart
     const String BASE_URL = "http://localhost/absensi_api/public";
     ```
   - Endpoint contoh:
     - Login: `BASE_URL + "/api/login"`
     - Presensi: `BASE_URL + "/api/presensi"`
     - Izin: `BASE_URL + "/api/izin"`
     - Riwayat: `BASE_URL + "/api/riwayat-presensi"`
   - Jika menjalankan di HP fisik, ganti `localhost` dengan IP LAN (misal `192.168.1.10`).

5. **Jalankan Aplikasi**
   ```bash
   flutter run
   ```

---

## 📍 Lokasi Presensi (Geofencing)

Aplikasi ini diatur untuk memvalidasi lokasi di **SMK Darun Najah** dengan radius toleransi **100 meter** dari titik koordinat sekolah.  
- Koordinat dan radius di‑simpan di tabel MySQL (misal `setting_geofencing`).  
- Saat guru melakukan presensi, Flutter mengirimkan **latitude & longitude** ke API, lalu backend melakukan perhitungan jarak dan memastikan lokasi berada di dalam radius yang ditentukan.

---

© 2026 Absensi SMK Darun Najah – Developed by [Ali Akbar Al amin](https://github.com/aliakbar9)
