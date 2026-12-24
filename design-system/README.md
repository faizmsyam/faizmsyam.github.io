# FMS Design System

Komponen dan layar interaktif untuk **Web** (HTML, CSS, JavaScript) dan **Flutter**, dalam dua gaya:

| Gaya | Rasa | Web | Flutter |
| --- | --- | --- | --- |
| **Global** | Penuh warna, animasi memantul | `dist/fms.css` | `FmsTheme.light()` |
| **Corporate** | Bersih, padat, bergaris tipis, gerak tenang | `dist/fms-corporate.css` | `FmsTheme.corporate()` |

Markup, JavaScript (`dist/fms.js`), dan nama kelasnya sama. Pindah gaya cukup mengganti satu `<link>` atau satu tema. Satu halaman memakai satu gaya.

![Galeri web dengan huruf F, M, dan S sebagai pengatur tema](docs/web.png)

Buka `index.html` di browser untuk melihat galerinya. Tidak perlu server atau `npm install`.

- Pilih **Global** atau **Corporate**. Seluruh galeri dan kode yang disalin ikut berganti.
- Buka **Setelan** untuk mengatur tombol, kolom isian, kartu, tabel, dan gerak, lalu salin hasilnya.
- Buka satu komponen untuk HTML, CSS, JavaScript, dan Flutter-nya, masing-masing di berkas sendiri.

## Web

**Satu komponen.** Salin `html`, `css`, dan `js`-nya ke berkas masing-masing, atau pilih **Satu berkas** untuk mencobanya langsung.

**Semuanya sekaligus.** Muat dua berkas ini, lalu cukup tulis markup-nya:

```html
<link rel="stylesheet" href="dist/fms-corporate.css">

<button class="fms-button" type="button">Simpan perubahan</button>

<script src="dist/fms.js" defer></script>
```

`fms.js` memasang perilaku ke elemen yang sudah ada saat skrip dijalankan. Setelah menambah elemen baru (hasil `fetch`, React, Vue, Livewire), panggil `FMS.mount()`, atau `FMS.mount(elemen)` untuk satu bagian saja. Elemen yang sudah terpasang dilewati, jadi aman dipanggil berulang.

Mode gelap mengikuti sistem, atau paksa dengan `<html data-theme="dark">`. Untuk Tailwind v4, salin tab **Tailwind v4** di bagian Pasang.

Font Plus Jakarta Sans opsional:

```html
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400..800&display=swap">
```

### Nilai di form

Komponen yang bukan elemen form asli (Dropdown, Kalender, Stepper, Chip filter, Kontrol segmen, Input Rupiah) mengirim nilainya lewat atribut `data-name`:

```html
<div class="fms-rupiah" data-name="uang">...</div> <!-- terkirim: uang=50000 -->
```

## Setelan

Semua ukuran punya satu nama di semua komponen. Tulis setelah `fms.css`:

```css
/* seluruh aplikasi */
:root { --fms-button-pad: 28px; --fms-field-h: 44px; }

/* satu bagian saja */
.form-ringkas { --fms-field-h: 36px; }
```

```html
<!-- satu elemen -->
<button class="fms-button" style="--fms-radius: 999px">Kirim</button>
```

| Bagian | CSS | `fms.config.json` | Global | Corporate |
| --- | --- | --- | --- | --- |
| Tombol, tinggi | `--fms-button-h` | `buttonHeight` | 48 | 40 |
| Tombol, padding | `--fms-button-pad` | `buttonPad` | 22 | 16 |
| Tombol, rounded | `--fms-button-radius` | `buttonRadius` | ikut dasar | ikut dasar |
| Kolom isian, tinggi | `--fms-field-h` | `fieldHeight` | 56 | 40 |
| Kolom isian, padding | `--fms-field-pad` | `fieldPad` | 17 | 12 |
| Kolom isian, rounded | `--fms-field-radius` | `fieldRadius` | ikut dasar | ikut dasar |
| Kartu dan dialog, padding | `--fms-box-pad` | `boxPad` | 18 | 16 |
| Kartu dan dialog, rounded | `--fms-box-radius` | `boxRadius` | 1,5 x dasar | 1,5 x dasar |
| Tabel dan daftar, tinggi baris | `--fms-cell-h` | `cellHeight` | 50 | 40 |
| Tabel dan daftar, padding | `--fms-cell-pad` | `cellPad` | 16 | 12 |
| Checkbox | `--fms-check` | `control` | 28 | 18 |
| Chip | `--fms-chip-h` | `chipHeight` | 44 | 32 |
| Badge dan chip, rounded | `--fms-small-radius` | `smallRadius` | 0,6 x dasar | 0,6 x dasar |
| Ukuran huruf | `--fms-text` | `text` | 16 | 15 |
| Jarak | `--fms-gap` | `gap` | 10 | 8 |
| Tebal garis | `--fms-line-w` | `line` | 2 | 1 |
| Rounded dasar | `--fms-radius` | `radius` | 14 | 6 |

Di layar sentuh, gaya Corporate otomatis memakai target yang cukup untuk jari: tombol dan kolom minimal 44 px, huruf 16 px.

Yang hanya ada di `fms.config.json`: `field` (`filled` atau `outlined`), `label` (`inside` atau `top`), `motion` (`full` atau `calm`), `bounce`, `duration`, `shadow`, `palette`, dan `brand`. Dengan `"motion": "full"`, Corporate memakai animasi Global.

## Bangun ulang `dist/` dan package Flutter

Ubah `fms.config.json`, lalu jalankan `node tools/build.mjs` (Node 18 ke atas). Panel Setelan di galeri bisa menyalin isinya.

```json
{
  "global": { "palette": "kunyit" },
  "corporate": { "palette": "laut", "buttonPad": 20, "fieldHeight": 44 },
  "components": ["button", "text-field", "table"],
  "flutterImport": "material_ui"
}
```

`components` berisi `"all"` atau daftar id komponen yang ikut dibundel. Palet: `cabai`, `jambu`, `manggis`, `nila`, `laut`, `banda`, `pandan`, `kunyit`, atau `brand` dengan kode hex sendiri.

## Flutter

**Satu widget.** Salin `fms_theme.dart` sekali, lalu widget yang dibutuhkan di sebelahnya. Tidak ada package tambahan selain Material.

**Sebagai package.** Salin folder `flutter/` ke repo, lalu:

```yaml
dependencies:
  fms_ui:
    path: packages/fms_ui
```

```dart
import 'package:fms_ui/fms_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    theme: FmsTheme.corporate(),
    darkTheme: FmsTheme.corporate(Brightness.dark),
    home: Scaffold(
      body: Center(
        child: FmsButton(label: 'Simpan perubahan', onPressed: () {}),
      ),
    ),
  ),
);
```

Setelannya sama namanya dengan di `fms.config.json`:

```dart
FmsTheme.light(tokens: const FmsTokens(buttonPad: 28)); // seluruh aplikasi

FmsScope( // satu bagian saja
  tokens: FmsTokens.of(context).copyWith(fieldHeight: 36),
  child: const FormRingkas(),
);
```

**Aplikasi katalog.** Semua widget dalam satu aplikasi, dengan tombol untuk pindah gaya:

![Aplikasi katalog Flutter: tombol, form, data, dan layar kasir](docs/flutter.png)

```sh
cd flutter/example
flutter create --empty .
flutter run
```

### Pilih import yang sesuai versi Flutter

| Flutter | Import | `flutterImport` di `fms.config.json` |
| --- | --- | --- |
| 3.47 ke atas | `package:material_ui/material_ui.dart` | `material_ui` (bawaan) |
| 3.27 sampai 3.46 | `package:flutter/material.dart` | `flutter` |

Samakan dengan import di project. Kalau keduanya tercampur, tema tidak terbaca dan warna kembali ke bawaan Material.

## Isi folder

```
index.html            galeri dan dokumentasi
assets/               skrip dan gaya galeri, plus theme.js (mesin tema)
web/<id>/             satu komponen: <id>.html, <id>.css, <id>.corporate.css, <id>.js
flutter/lib/          sumber widget Flutter
flutter/example/      aplikasi katalog
dist/                 hasil build: fms.css, fms-corporate.css, fms.js, fms_ui.dart, tokens
tools/                build.mjs dan data dokumentasi (catalog.mjs)
fms.config.json       setelan kedua gaya, daftar komponen, dan pilihan import
```

`<id>.corporate.css` hanya berisi bedanya. Build menggabungkannya dengan `<id>.css` menjadi satu lembar yang rapi, jadi hasil akhirnya tidak punya aturan ganda.

Menambah komponen: buat `web/<id>/`, `flutter/lib/src/fms_<id>.dart`, dan satu entri di `tools/catalog.mjs`, lalu build.

## Pindah dari 1.1

- **Web:** tidak ada yang wajib diubah. Nama kelas, atribut, event, dan `--fms-radius` tetap sama, dan `fms.css` tetap bergaya Global. `fms.config.json` lama masih terbaca sebagai setelan Global.
- **Web, sumber:** `web/components/<id>.html` menjadi folder `web/<id>/` dengan HTML, CSS, dan JS terpisah.
- **Flutter:** pakai `FmsTheme.light()` di `MaterialApp`, dan salin `fms_theme.dart` di samping widget yang disalin satuan. `FmsTheme.radius`, `FmsTheme.duration`, dan `FmsTheme.spring` pindah ke `FmsTokens.of(context)`.

## Aksesibilitas

- Bisa dipakai dengan keyboard, dengan fokus yang selalu terlihat. Pengecualiannya kotak tanda tangan di **Layar persetujuan**: sediakan cara lain untuk menyetujui.
- Kontras teks minimal 4,5 : 1 di semua palet, terang maupun gelap, di kedua gaya.
- Gerak dimatikan saat pengguna memilih *reduce motion*. Loader hanya diperlambat.
- Widget Flutter mengikuti ukuran teks sistem.

Tanda tangan di layar itu hanya gambar, bukan tanda tangan elektronik tersertifikasi.
