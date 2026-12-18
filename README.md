# Keuangan Mahasiswa

Nama: (I GEDE ARYA SUJANA)  
NIM: (2401020077)  
Mata kuliah: Pemrograman Mobile, TI PAGI3

Aplikasi Flutter untuk mencatat pemasukan dan pengeluaran harian mahasiswa.

## Fitur
- Tambah, ubah, hapus transaksi dengan kategori (sqflite).
- Ringkasan saldo dan total pemasukan/pengeluaran per bulan.
- Pie chart pengeluaran per kategori (fl_chart).
- Batas anggaran bulanan dengan notifikasi lokal saat mencapai 80% dan saat melewati 100%.
- Filter rentang tanggal dan ekspor data (yang sedang tampil) ke CSV.

## Cara menjalankan
```bash
flutter create --project-name keuangan_mahasiswa --platforms=android keuangan_mahasiswa
cd keuangan_mahasiswa
# salin folder lib/, test/ dan file pubspec.yaml dari proyek ini (timpa yang ada)
flutter pub get
flutter run
flutter test
flutter analyze
flutter build apk --release
```
Jika `pub get` gagal karena konflik versi: `flutter pub upgrade --major-versions`.

## Pengaturan Android (untuk notifikasi)
1. `android/app/src/main/AndroidManifest.xml`, di dalam `<manifest>`:
   ```xml
   <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
   ```
2. `android/app/build.gradle.kts` (atau `build.gradle`):
   ```kotlin
   android {
       compileOptions {
           isCoreLibraryDesugaringEnabled = true
       }
   }
   dependencies {
       coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
   }
   ```
   (Di `build.gradle` Groovy: `coreLibraryDesugaringEnabled true`.)

## Aturan bisnis (lib/services/finance_logic.dart)
| Aturan | Rumus |
|---|---|
| Saldo | total pemasukan - total pengeluaran |
| Pengeluaran bulanan | jumlah pengeluaran pada bulan yang dipilih |
| Anggaran aman | pengeluaran < 80% anggaran |
| Hampir terlampaui | 80% sampai 100% anggaran (notifikasi) |
| Terlampaui | > 100% anggaran (notifikasi) |
| Anggaran 0 | fitur anggaran nonaktif |
| Jumlah transaksi | bilangan bulat lebih dari 0 |
| Judul | wajib, maksimal 50 karakter |
| Filter tanggal | batas awal dan akhir ikut dihitung |

## Struktur
```
lib/models      TransactionModel (fromMap/toMap), daftar kategori
lib/services    finance_logic (aturan bisnis), database, settings, notification, export
lib/providers   FinanceProvider (state management)
lib/screens     root, home, form transaksi, statistik, anggaran
lib/widgets     komponen UI dan tampilan loading/kosong/error
test/           unit test aturan bisnis
```

## Unduh APK
[app-release.apk](https://github.com/aryzzzzp/keuangan-mahasiswa/releases/download/v1.0.0/app-release.apk)

## Video Demo
[Tonton video demo](https://www.loom.com/share/b525ea7152eb49c5a2c71fd725d2ce89)

## Screenshot
| Transaksi | Form | Statistik | Anggaran |
|---|---|---|---|
| ![Transaksi](screenshots/beranda.png) | ![Form](screenshots/form.png) | ![Statistik](screenshots/statistik.png) | ![Anggaran](screenshots/anggaran.png) |