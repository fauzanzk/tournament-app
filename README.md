# 🏆 Tourney Maker

Aplikasi manajemen turnamen lintas platform berbasis **Flutter**, **Node.js / Express**, dan **MySQL 8** yang mendukung format **Single Elimination** dan **Swiss System**.

## ✨ Fitur Utama

* **Mode Panitia:** Tambah peserta massal (anti-duplikat), *generate* jadwal otomatis multi-*court*, alokasi `BYE` otomatis, laga **Perebutan Juara 3**, dan podium **Juara 1–3**.
* **Mode Penonton:** Klasemen poin Swiss & alur gugur, filter status (*Live/Selesai*) & ronde, jadwal pertandingan, serta tautan *live stream* interaktif.

## 🏗️ Struktur Proyek

```text
tournament_app/
├── API/          # Backend REST API (Express + MySQL)
├── lib/          # Frontend Flutter (Clean Architecture)
└── pubspec.yaml
```

## 🚀 Cara Menjalankan

### 1. Database & Backend (`API/`)
1. Buat database MySQL `tourney_maker` dengan tabel `tournaments`, `participants`, dan `bracket_matches`.
2. Masuk ke folder API dan pasang dependensi:
   ```bash
   cd API
   npm install
   ```
3. Salin `.env.example` menjadi `.env`, sesuaikan kredensial MySQL, lalu jalankan server:
   ```bash
   node src/server.js
   ```

### 2. Frontend Flutter
1. Kembali ke *root* folder, unduh dependensi, lalu jalankan aplikasi:
   ```bash
   cd ..
   flutter pub get
   flutter run
   ```

## 🔌 Endpoint Utama API

* `GET / POST / DELETE /api/tournaments` — Kelola data turnamen
* `GET / POST / DELETE /api/tournaments/:id/participants` — Kelola peserta
* `GET / POST / PATCH / DELETE /api/matches` — Kelola jadwal & skor pertandingan