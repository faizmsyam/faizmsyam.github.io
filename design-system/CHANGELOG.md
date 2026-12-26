# Catatan versi

Nomor versi mengikuti [Semantic Versioning](https://semver.org/lang/id/): angka pertama naik kalau ada yang harus diubah di project kamu, angka kedua kalau ada tambahan, angka ketiga kalau hanya perbaikan.

## 2.1.0 (2026-12-26)

Layar daftar akun dan lupa sandi, paket npm, dan test otomatis. Tidak ada yang wajib diubah di project kamu.

### Baru

- [Layar daftar akun](https://faizmsyam.github.io/design-system/#komponen-screen-register) untuk Web dan Flutter, dengan pesan galat dari server dan kirim ulang email.
- [Layar lupa sandi](https://faizmsyam.github.io/design-system/#komponen-screen-reset) untuk Web dan Flutter: email, kode, lalu kata sandi baru.
- `FmsEntry` di Flutter, kolom isian dengan label, pesan galat, dan tombol untuk melihat kata sandi.
- Berkas minified (`fms.min.css`, `fms.min.js`, dan lainnya) untuk paket npm.
- `npm test` memeriksa setiap komponen di Chromium: aksesibilitas, galat JavaScript, dan lebar layar HP.
- Gambar pratinjau saat link situs dibagikan, nomor versi, dan catatan versi di situs.

### Diperbaiki

- [Kalender acara](https://faizmsyam.github.io/design-system/#komponen-event-calendar): teks acara berwarna kurang kontras, paling rendah 4,28 : 1. Sekarang minimal 4,5 : 1.
- [Blok kode](https://faizmsyam.github.io/design-system/#komponen-code-block): kata kunci di gaya Global kurang terbaca di semua palet selain Kunyit.
- [Hero](https://faizmsyam.github.io/design-system/#komponen-hero): tulisan putih di tombol contoh kurang kontras di empat palet.
- Blok kode di Flutter, gaya Global mode gelap: latarnya terang, padahal seharusnya tetap gelap.

## 2.0.0 (2026-12-24)

Dua gaya, 147 komponen, dan kelas utilitas. Cara pindah dari 1.1 ada di README.

### Baru

- Gaya Corporate yang bersih dan padat, di samping gaya Global. Pindah gaya cukup mengganti satu berkas CSS atau satu tema Flutter.
- 90 komponen baru, dari 57 menjadi 147.
- Setelan ukuran untuk tombol, kolom isian, kartu, tabel, dan lainnya, lewat CSS, `fms.config.json`, atau `FmsTokens`.
- `fms-utilities.css` dan `fms_utilities.dart`: kelas dengan nama seperti Bootstrap dan Tailwind.

### Berubah

- Flutter: temanya dipasang lewat `FmsTheme.light()` atau `FmsTheme.corporate()`, dan `radius`, `duration`, serta `spring` pindah ke `FmsTokens`.
- Web: sumber komponen pindah dari `web/components/<id>.html` ke folder `web/<id>/`.
