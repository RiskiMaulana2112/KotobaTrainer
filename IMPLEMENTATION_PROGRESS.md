# IMPLEMENTATION PROGRESS: Kotoba Trainer Adaptive Learning

## Phase 0: Fondasi Data & Item-Level Progress

Status: **selesai & terverifikasi** — `flutter analyze` bersih, `flutter test` 55/55 lulus (hasil aktual).

---

## 1. Dependencies (`pubspec.yaml`)

| Package | Constraint | Terpasang | Jenis | Alasan |
|---------|-----------|-----------|-------|--------|
| `drift` | `^2.18.0` | 2.36.0 | runtime | ORM SQLite type-safe |
| `sqlite3_flutter_libs` | `^0.5.22` | — | runtime | Native SQLite untuk semua platform Flutter |
| `path` | `^1.9.0` | — | runtime | Dibutuhkan langsung oleh `app_database.dart` (join path DB) |
| `drift_dev` | `^2.18.0` | — | dev | Generator kode Drift |
| `build_runner` | `^2.4.11` | — | dev | Runner generator |

Tidak ada dependency deprecated atau yang tidak dipakai.

---

## 2. File Baru

| File | Isi |
|------|-----|
| `lib/data/database/tables/item_progress_table.dart` | Definisi tabel `item_progress` |
| `lib/data/database/app_database.dart` | `AppDatabase` + query + `AppDatabase.memory()` untuk test |
| `lib/data/models/item_progress.dart` | Domain model `ItemProgress`, `LearningStatus`, `ErrorRecord`, `ErrorType` |
| `lib/data/repositories/item_progress_repository.dart` | Repository + migrasi SP → Drift |
| `test/database_test.dart` | Test database langsung |
| `test/item_progress_repository_test.dart` | Test repository + model |
| `test/migration_test.dart` | Test skenario migrasi (termasuk kegagalan) |

## 3. File Diubah

| File | Perubahan |
|------|-----------|
| `pubspec.yaml` | Tambah dependency Drift |
| `lib/main.dart` | Daftarkan `AppDatabase` + `ItemProgressRepository` sebagai provider (UI tidak berubah, tanpa loading screen baru) |
| `lib/core/constants/app_constants.dart` | Tambah `prefMigrationV1Done` |
| `test/widget_test.dart` | Mock SharedPreferences + `AppDatabase.memory()` saat pump app |

File lama (`ProgressRepository`, seluruh screen, mode latihan) **tidak dihapus/diubah**.

---

## 4. Skema Database (v1)

```sql
CREATE TABLE item_progress (
  itemId TEXT PRIMARY KEY,          -- "nomorBab:kana:romaji" (stabil)
  nomorBab INTEGER NOT NULL,
  status INTEGER NOT NULL DEFAULT 0,
  reviewCount INTEGER NOT NULL DEFAULT 0,
  correctCount INTEGER NOT NULL DEFAULT 0,
  recognitionCorrect INTEGER NOT NULL DEFAULT 0,
  recognitionTotal INTEGER NOT NULL DEFAULT 0,
  recallCorrect INTEGER NOT NULL DEFAULT 0,
  recallTotal INTEGER NOT NULL DEFAULT 0,
  listeningCorrect INTEGER NOT NULL DEFAULT 0,
  listeningTotal INTEGER NOT NULL DEFAULT 0,
  contextualCorrect INTEGER NOT NULL DEFAULT 0,
  contextualTotal INTEGER NOT NULL DEFAULT 0,
  easeFactor REAL NOT NULL DEFAULT 2.5,
  intervalDays INTEGER NOT NULL DEFAULT 0,
  lastReviewed INTEGER,             -- nullable, ms epoch
  nextReviewDue INTEGER,            -- nullable, ms epoch
  isFavorite INTEGER NOT NULL DEFAULT 0,
  legacyErrorCount INTEGER NOT NULL DEFAULT 0,
  createdAt INTEGER NOT NULL,
  updatedAt INTEGER NOT NULL
);
```

Catatan:
- `itemId` = `Kotoba.progressKey` (`$nomorBab:$kana:$romaji`) → stabil walau urutan/teks kosakata di JSON berubah pada field lain.
- `legacyErrorCount` terpisah dari `reviewCount`/`correctCount`. Tidak ada estimasi statistik.
- Struktur `easeFactor` + `intervalDays` + `nextReviewDue` siap untuk SM-2 Phase 1.

---

## 5. Migrasi SharedPreferences → Drift

- **Idempotent**: flag `migration_v1_done`; item yang sudah ada di-update, bukan diduplikasi.
- **Transactional**: `_db.transaction()` per item (insert/update eksplisit) → gagal = rollback.
- **Non-destruktif**: `progress_favorit_keys` dan `progress_jumlah_salah` **tidak dihapus**.
- **Preservatif**: pada item existing, `legacyErrorCount` diambil nilai maksimum dan `isFavorite` di-OR, sehingga nilai lokal tidak turun.
- Item lama masuk dengan `status = belajar (1)`, `reviewCount = 0`, `correctCount = 0`, `easeFactor = 2.5`, `nextReviewDue = 0` (due sekarang).
- `itemId` format invalid dilewati + log, tidak crash.
- JSON `progress_jumlah_salah` korup → map kosong, tidak crash.
- Kegagalan migrasi → `migrationError` terisi, flag tidak diset, data lama utuh.

---

## 6. API Repository

- `initialize()` — lazy; ambil SharedPreferences sendiri bila tidak di-inject.
- Query: `getProgress`, `getProgressBatch`, `getAllProgress`, `getDueItems`, `getWeakItems`, `getFavoriteItems`, `getLegacyErrorItems`, `getItemsByChapter`, `countItems`, `countByStatus`.
- Mutasi: `upsertProgress`, `updateFromSession`, `updateSrsFields` (siap Phase 1), `toggleFavorite`, `deleteProgress`, `deleteChapterProgress`, `forceRemigrate`.

---

## 7. Testing

File dan jumlah test:

| File | Jumlah |
|------|--------|
| `test/database_test.dart` | 12 |
| `test/item_progress_repository_test.dart` | 22 |
| `test/migration_test.dart` | 9 |

Skenario migrasi yang dicakup:
- SP kosong
- hanya favorit
- hanya salah
- data Drift existing tidak tertimpa
- JSON korup
- migrasi berulang (`forceRemigrate`)
- batch 100 item
- **kegagalan migrasi** (DB ditutup): rollback, flag tidak diset, error tercatat
- SP lama tidak dihapus

### Status verifikasi: LULUS (dijalankan 2026-01-02)

Perintah yang dijalankan di mesin ini (Windows, Flutter SDK tersedia):

```bash
flutter pub get                                  # OK
dart run build_runner build                      # OK, 0 output (sudah mutakhir)
flutter analyze                                  # No issues found!
flutter test                                     # All tests passed!
```

Hasil aktual:
- Count test: **55 lulus** (12 database + 22 repository + 9 migrasi + 12 test lama lain di repo).
- `flutter analyze`: **No issues found**.
- `git diff --check`: bersih.

> Catatan: opsi `--delete-conflicting-outputs` sudah dihapus di `build_runner` terpasang; diabaikan dengan warning, tidak berbahaya. `app_database.g.dart` digenerate oleh `build_runner`, bukan diedit manual.

### Perbaikan debugging (sesi ini)

| Masalah | Akar masalah | Perbaikan |
|---------|--------------|-----------|
| `isNull`/`isNotNull` ambigu | Drift & flutter_test sama-sama ekspor | `import 'package:drift/drift.dart' hide isNull, isNotNull;` di 3 file test |
| `insertAll` tidak ada | Bukan API Drift 2.36 | Ganti loop `insert` per item di seluruh test |
| `use_of_void_result` (`app_database.dart:107,114`) | `addColumns` mengembalikan `void` (mutasi in-place) di Drift 2.36 | Pakai cascade `..addColumns(...)` lalu `query.get()/getSingleOrNull()` |
| `prefer_initializing_formals` | Assign field di konstruktor | Redirecting ctor `: this._(db, prefs)` + `_(this._db, this._prefs)` |
| `LearningStatus` undefined | Import model hilang di test migrasi | Tambah import `item_progress.dart` |
| `path` undefined | Dipakai langsung, belum dideklarasi | Tambah `path: ^1.9.0` ke `dependencies` |
| **Bug nyata: migrasi gagal pada update** | `insertOnConflictUpdate` tetap memvalidasi field wajib `nomorBab`, padahal companion update parsial | `upsertItemProgress` pilih eksplisit `insert` vs `update(...).write()` |

---

## 8. Risiko Tersisa

| Risiko | Mitigasi |
|--------|----------|
| `build_runner` / versi generator bentrok | Terverifikasi: build sukses, 0 output. Ulangi bila ada perubahan skema |
| `NativeDatabase.memory()` butuh libsqlite3 di host test | Terverifikasi di Windows host ini; macOS juga menyediakan; Linux CI perlu libsqlite3 |
| Migrasi data besar lambat | Batch dalam satu transaksi; ukur bila >10k item |
| `errorHistory` belum dipersist | Sengaja; schema v2 bila Phase 2 butuh analisis error historis |
| `getDueItems` tidak menganggap `nextReviewDue` null sebagai due | Disengaja untuk Phase 0; tentukan semantik di Phase 1 |
| Dua repository progres berjalan paralel (`ProgressRepository` + `ItemProgressRepository`) | Sengaja selama Phase 0; UI lama tetap memakai yang lama, belum ada penulisan ganda |

---

## 9. Langkah Berikutnya

Phase 0 selesai dan terverifikasi. Langkah selanjutnya (butuh persetujuan pengguna):

1. Review hasil Phase 0.
2. Phase 1: SM-2 modular + Review Center v2 + integrasi rating (belum dimulai).

---

# Phase 1A: Modular SM-2 Scheduler

Status: **selesai, ditinjau ulang terhadap spesifikasi asli & terverifikasi** — `flutter analyze` bersih, `flutter test` **77/77 lulus** (55 test lama + 22 test SRS).

Ruang lingkup: **hanya algoritma SRS**. Tidak menyentuh UI, tidak mengubah schema database, tidak mengintegrasikan ke repository/Review Center (itu Phase 1B/1C).

Referensi spesifikasi: P. A. Wozniak, *Algorithm SM-2* (1990), https://super-memory.org/english/ol/sm2.htm.

## 1A.1 File Baru

| File | Isi |
|------|-----|
| `lib/core/srs/srs_rating.dart` | Enum `SrsRating` (again/hard/good/easy) + mapping ke kualitas SM-2 |
| `lib/core/srs/srs_state.dart` | `SrsState` immutable: easeFactor, intervalDays, repetitions, lastReviewed, nextReviewDue |
| `lib/core/srs/srs_scheduler.dart` | Antarmuka `SrsScheduler` (`initial()`, `review(...)`) |
| `lib/core/srs/sm2_scheduler.dart` | `Sm2Scheduler` — implementasi standar SM-2 |
| `test/srs_test.dart` | 22 test SRS |

Tidak ada dependency baru. Modul hanya bergantung pada `dart:core` (tidak impor Flutter/Drift/SharedPreferences).

## 1A.2 Mapping Rating → Skor Kualitas SM-2

| Rating  | Quality | Arti SM-2                          | Lulus (`q >= 3`) |
|---------|---------|------------------------------------|------------------|
| `again` | 0       | Salah total / lupa sama sekali     | tidak            |
| `hard`  | 3       | Benar tapi dengan kesulitan serius | ya               |
| `good`  | 4       | Benar setelah ragu                 | ya               |
| `easy`  | 5       | Benar sempurna tanpa ragu          | ya               |

Ambang lulus standar SM-2: `quality >= 3`. Karena itu hanya `again` yang mereset repetisi.

## 1A.3 Aturan Algoritma SM-2

Urutan pemrosesan satu review (sesuai spesifikasi):
1. Hitung interval memakai **EF lama** (sebelum review ini).
2. Hitung EF baru.
3. Reset repetisi bila review gagal.

- Ease factor awal **2.5**, minimum **1.3**.
- Interval: `I(1) = 1`, `I(2) = 6`, `I(n) = ceil(I(n-1) * EF_lama)` untuk n>2.
  Spesifikasi: *"If interval is a fraction, round it up to the nearest integer"* → `ceil`, bukan `round`.
- Ease factor baru: `EF' = EF + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))`, di-clamp ke `>= 1.3`. `EF'` dipakai untuk interval **berikutnya**.
- `q < 3` (again): repetisi → 0, interval → `I(1) = 1`. Ease factor **tetap** diperbarui lewat rumus (langkah 5); frasa "without changing the E-Factor" pada langkah 6 berarti EF **tidak di-reset ke 2.5** saat mulai ulang, bukan berarti update EF dilewati.
- `q >= 3`: repetisi += 1, interval sesuai aturan di atas.
- `nextReviewDue = now + interval hari`.
- `now` injectable lewat parameter `review(now: ...)`; bila null pakai `DateTime.now()`.

## 1A.4 Desain Modular

`Sm2Scheduler implements SrsScheduler`. Pemanggil bergantung pada antarmuka `SrsScheduler`, sehingga algoritma lain (mis. FSRS) bisa ditambah tanpa mengubah pemanggil. `SrsState` bebas dari tipe Drift/Flutter.

## 1A.5 Catatan Penting

- **`repetitions` belum dipersist**: schema Drift v1 tidak punya kolom ini. Nilai repetisi hanya hidup di `SrsState` (memori). Phase 1B perlu migrasi schema untuk menyimpannya agar rantai repetisi bertahan antar sesi. Selama Phase 1A ini disengaja (larangan ubah schema).
- **Same-session repetition (langkah 7 SM-2) belum diimplementasikan**: item dengan kualitas < 4 (`again` dan `hard`) harus diulang pada sesi hari yang sama sampai memperoleh kualitas >= 4 (`good`/`easy`). Kebijakan ini ditandai oleh `SrsRating.needsSameSessionRepeat`; penanganan antrean sesi masuk Phase 1B.
- Tidak ada UI/DB yang diubah. `ItemProgressRepository.updateSrsFields` sudah tersedia dari Phase 0 tetapi belum memanggil scheduler.

## 1A.6 Cakupan Test (`test/srs_test.dart`, 22 test)

- Mapping rating & ambang lulus; penanda same-session repeat (<4).
- State awal + pemakaian lewat antarmuka `SrsScheduler`.
- Review berhasil pertama, kedua, dan berturut-turut.
- Hard/Easy pada review pertama.
- Review gagal + reset repetisi; kegagalan berulang.
- Transisi keempat rating dari state yang sama.
- **Regresi pembulatan `ceil`**: interval pecahan 14.16 → 15.
- **Regresi urutan EF**: interval memakai EF lama (easy dari baseline → 15, bukan 16).
- **Regresi sekuens campuran**: good→good→hard→easy→again→good dengan lintasan state lengkap.
- Minimum ease factor (clamp 1.3).
- Perhitungan `nextReviewDue` dengan `now` yang diinjeksi + default `DateTime.now()`.

## 1A.7 Verifikasi Aktual

```bash
flutter analyze   # No issues found!
flutter test      # All tests passed! (77 test)
```

## 1A.8 Risiko Tersisa

| Risiko | Mitigasi |
|--------|----------|
| `repetitions` tidak persist di schema v1 | Disengaja; migrasi schema di Phase 1B |
| Integrasi repository/UI belum ada | Phase 1B/1C; modul SRS sudah siap dipakai |
| Same-session repetition (<4) belum ditangani | Ditandai `needsSameSessionRepeat`; diimplementasikan Phase 1B |
| Interval besar bisa melampaui jangkauan `Duration(days:)` | Praktis aman untuk horizon belajar; tidak relevan Phase 1A |

## 1A.9 Hasil Tinjauan Kebenaran terhadap Spesifikasi Asli

Ditinjau ulang sebelum Phase 1B. Dua koreksi diterapkan pada implementasi Phase 1A sebelumnya:

| Butir | Sebelum | Sesudah (sesuai spesifikasi) |
|-------|---------|------------------------------|
| Pembulatan interval | `round()` | `ceil()` — "round it up to the nearest integer" |
| Urutan EF vs interval | interval memakai EF **baru** | interval memakai EF **lama**, EF baru dipakai interval berikutnya (langkah 3 mendahului langkah 5) |

Butir yang diverifikasi dan sudah benar:

- Ease awal 2.5, minimum 1.3.
- `I(1)=1`, `I(2)=6`, `I(n)=ceil(I(n-1)*EF)`.
- `EF' = EF + (0.1-(5-q)*(0.08+(5-q)*0.02))`, clamp 1.3.
- `q<3` → repetisi reset ke 0, interval ke 1; EF tetap diperbarui (langkah 5), tidak di-reset ke 2.5.
- `nextReviewDue = now + interval`.
- Same-session repeat untuk `q<4` didokumentasikan (belum diimplementasi; Phase 1B).

## 1A.10 Langkah Berikutnya

Phase 1A selesai dan telah ditinjau ulang. **Berhenti di sini** (sesuai instruksi). Phase 1B (persistensi `repetitions`, integrasi repository, session handling `q<4`) dan Phase 1C (Review Center v2) belum dimulai.
