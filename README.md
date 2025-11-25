# HafalQ V3

Aplikasi untuk membantu menghafal, membaca, dan memahami Al-Qur'an dengan pendekatan modern dan personal.

## Demo Project
Link: `https://drive.google.com/drive/folders/16bNlwfoCrWwZsRz4ERcVJF29l3aTJsRx`

## Fitur

- Autentikasi lokal (login/register sederhana) dengan penyimpanan `SharedPreferences`.
- Beranda dengan jadwal sholat berbasis lokasi + cache, kutipan harian, dan akses cepat ke menu utama.
- Daftar surah lengkap dengan pencarian; detail surah menampilkan teks Arab, latin, terjemahan, serta pemutar audio per surah/ayat (dukungan kecepatan dan repeat).
- Bookmark ayat untuk navigasi cepat ke surah/ayat yang disimpan.
- Qari pilihan dengan sample audio streaming.
- Halaman Hafalan untuk memantau progres hafalan (progress bar, filter, dan catatan).
- Kompas kiblat berbasis sensor + GPS.
- Pengaturan tema terang/gelap, slider ukuran font dan volume audio, serta profil pengguna lokal.

## Teknologi & Data Sumber

- Flutter 3.8.1 • Dart 3.8
- Paket utama: provider, audioplayers, shared_preferences, geolocator, geocoding, flutter_compass, hijri, animations.
- API Al-Qur'an: `https://api.quran.gading.dev` (fallback `https://api.alquran.cloud`).
- Transliterasi latin: `https://api.npoint.io/99c279bb173a6e28359c/surat`.
- Jadwal sholat: `https://api.aladhan.com/v1/timings` berbasis koordinat.
- Audio qari: streaming dari `quranicaudio.com`.

## Struktur Singkat

- `app/lib/pages` — layar utama (Home, Quran, SurahDetail, Bookmark, Qari, Hafalan, Kiblat, Settings, Login/Register).
- `app/lib/services` — layanan API/cache (Quran API, jadwal sholat, bookmark, tema, auth lokal, user).
- `app/lib/models` — model Surah dan Ayat.
- `app/assets` — ikon, font, ilustrasi, dan tangkapan layar aplikasi.

## Menjalankan Proyek

1. Pastikan Flutter 3.8.1+ sudah terpasang dan emulator/perangkat tersambung.
2. Masuk ke folder aplikasi:
   ```bash
   cd app
   ```
3. Instal dependensi:
   ```bash
   flutter pub get
   ```
4. Jalankan di emulator/perangkat:
   ```bash
   flutter run
   ```

Perizinan yang dibutuhkan: akses lokasi (jadwal sholat & kompas kiblat) dan internet (pengambilan data dan audio).

## Tampilan

| Home | Detail Surah | List Surah | Bookmark |
|------|--------------|------------|----------|
| ![Home](app/assets/home.jpg) | ![Surah](app/assets/surah.jpg) | ![List](app/assets/list.jpg) | ![Bookmark](app/assets/bookmark.jpg) |

## Catatan Data

- Autentikasi, tema, dan bookmark disimpan lokal via `SharedPreferences` (tidak ada backend).
- Data surah/ayat serta jadwal sholat di-cache untuk penggunaan ulang saat koneksi terbatas.

## Kontribusi

Panduan kontribusi belum tersedia; untuk saat ini silakan buat issue/PR dengan ringkasan perubahan dan cara uji yang dilakukan.
