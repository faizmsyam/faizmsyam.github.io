# FMS Design System

149 komponen dan layar interaktif untuk **Web** (HTML, CSS, JavaScript) dan **Flutter**, dalam dua gaya:

| Gaya | Rasa | Web | Flutter |
| --- | --- | --- | --- |
| **Global** | Penuh warna, animasi memantul | `dist/fms.css` | `FmsTheme.light()` |
| **Corporate** | Bersih, padat, bergaris tipis, gerak tenang | `dist/fms-corporate.css` | `FmsTheme.corporate()` |

Markup, JavaScript (`dist/fms.js`), dan nama kelasnya sama. Pindah gaya cukup mengganti satu `<link>` atau satu tema. Satu halaman memakai satu gaya.

![Galeri web dalam dua gaya: Global di kiri, Corporate di kanan](https://faizmsyam.github.io/design-system/docs/web.png)

| Kategori | Jumlah | Contoh |
| --- | --- | --- |
| Aksi | 15 | Button, Split button, Tahan untuk hapus, Menu dropdown |
| Form | 42 | Date picker, Rentang tanggal, Select2, Autocomplete, Input bermasker, Transfer, Wizard |
| Navigasi | 12 | Navbar, Menu samping, Command palette, Paginasi, Breadcrumb |
| Umpan balik | 21 | Modal, Drawer, Toast, Popover, Tur panduan, Halaman galat |
| Data | 33 | Data table, Kanban, Kalender acara, Grafik, Tree view, Kode QR |
| Tata letak | 14 | Kerangka aplikasi, Grid, Bento, Masonry, Panel geser, Header halaman |
| Layar jadi | 12 | Masuk, Daftar akun, Lupa sandi, Dashboard, Daftar data, Form, Pengaturan, Faktur, Profil, Kasir |

Enam komponen khusus web: Navbar, Breadcrumb, Menu klik kanan, Daftar isi, Footer, dan Editor teks. Sisanya ada di Web dan Flutter.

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

### Data, event, dan server

Setiap komponen mengabarkan perubahannya lewat event berawalan `fms:`, yang bisa ditangkap di elemennya atau di atasnya. Nama event dan isinya ada di tab **Panduan** masing-masing.

```js
document.addEventListener('fms:order', event => {
  const { items, total, until } = event.detail;
  until(fetch('/pesanan', { method: 'POST', body: JSON.stringify(items) }).then(r => {
    if (!r.ok) throw new Error(r.status);
  }));
});
```

Kalau ada `until(promise)`, komponennya menunggu: tombolnya sibuk sampai server menjawab, dan isian tidak hilang kalau gagal. Layar dashboard dan daftar data menerima data baru lewat event `fms:data`:

```js
layar.dispatchEvent(new CustomEvent('fms:data', { detail: pelanggan }));
```

Teks buatan komponen (nama bulan, "Hari ini", pesan kosong) mengikuti atribut `lang` terdekat: Indonesia bawaannya, Inggris dengan `lang="en"`.

### Layar jadi dan tata letak

Komponen di kategori Layar dan Tata letak menyesuaikan diri dengan lebar **wadahnya**, bukan lebar jendela. Jadi satu layar bisa dipasang penuh, di samping menu, atau di dalam modal. Beri wadahnya tinggi (misalnya `height: 100dvh`) supaya bar bawahnya menempel di tempat yang benar.

### Nilai di form

Komponen yang bukan elemen form asli (Dropdown, Kalender, Stepper, Chip filter, Kontrol segmen, Input Rupiah) mengirim nilainya lewat atribut `data-name`:

```html
<div class="fms-rupiah" data-name="uang">...</div> <!-- terkirim: uang=50000 -->
```

## Utilitas

Kelas kecil dengan nama yang sama seperti Bootstrap 5 dan Tailwind, tapi warna, sudut, garis, bayangan, dan jaraknya ikut tema FMS. Muat setelah tema:

```html
<link rel="stylesheet" href="dist/fms-corporate.css">
<link rel="stylesheet" href="dist/fms-utilities.css">

<div class="row g-4">
  <div class="col-12 col-md-4">
    <div class="p-4 rounded border bg-primary-subtle">
      <h3 class="fs-5 fw-bold mb-1">Hemat</h3>
      <p class="text-muted mb-4">Satu desain dan cetak</p>
      <button class="fms-button w-100" type="button">Pilih</button>
    </div>
  </div>
</div>
```

Dua cara menulis dikenali bersamaan, jadi pakai yang sudah biasa:

| Untuk | Tailwind | Bootstrap |
| --- | --- | --- |
| Jarak | `mb-4` `px-3` `gap-2` | `mb-4` `px-3` `gap-2` |
| Mulai layar 768 px | `md:mb-4` | `mb-md-4` |
| Kolom | `grid grid-cols-3` | `row` `col-4` |
| Sembunyikan | `hidden md:block` | `d-none d-md-block` |
| Huruf | `text-lg font-bold` | `fs-5 fw-bold` |
| Warna | `bg-brand text-muted` | `bg-primary text-muted` |
| Saat ditunjuk | `hover:shadow` | `shadow-hover` |
| Saat dicetak | `print:hidden` | `d-print-none` |

Yang perlu diingat:

- **Satu langkah jarak adalah 4 px**, seperti Tailwind: `mb-4` = 16 px. Di Bootstrap asli `mb-4` = 24 px. Ubah langkahnya lewat `--fms-space`.
- `bg-primary` dan warna latar lain sekaligus mengatur warna teks yang terbaca di atasnya.
- Ukuran layar: `sm` 640, `md` 768, `lg` 1024, `xl` 1280, `2xl` 1536 px (Bootstrap: `xxl`).
- Layout siap pakai: `layout-app`, `layout-sidebar`, `layout-split`, `layout-center`, `layout-cover`, `layout-bento`, `layout-masonry`, `layout-reel`, `layout-cluster`, `layout-section`, `layout-bleed`. Ukurannya diatur lewat `--side`, `--min`, dan `--gap`.
- Halaman yang sudah memuat Bootstrap atau Tailwind: pakai awalan, misalnya `"prefix": "f-"`, sehingga menjadi `f-mb-4` dan `md:f-mb-4`.

Yang belum ada dari Tailwind: palet bernomor seperti `red-500` (pakai warna tema atau `bg-[#...]`), `mask-*`, nama logis seperti `mbs-4`, dan beberapa kelas langka lain. Semua kelas utilitas dan grid Bootstrap 5.3 dikenali.

Berkas lengkapnya sekitar 328 KB (43 KB setelah gzip). Kalau mau lebih kecil, buat berkas yang isinya hanya kelas yang dipakai di folder kamu:

```sh
node tools/utilities.mjs views -o public/fms-utilities.css           # sekali jalan
node tools/utilities.mjs views -o public/fms-utilities.css --watch   # terus memantau
```

Cara ini juga mengenali nilai bebas dan awalan yang ditumpuk: `w-[320px]`, `bg-brand/20`, `md:hover:bg-subtle`, `group-hover:underline`, `data-[state=open]:block`. Kelas yang disusun lewat kode (`'mb-' + n`) tidak terbaca, jadi tulis namanya utuh.

Pilihan bawaannya ada di `fms.config.json`:

```json
"utilities": { "syntax": "both", "prefix": "" }
```

`syntax` berisi `both`, `tailwind`, atau `bootstrap`. Satu penulisan saja membuat berkasnya lebih kecil.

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
| Langkah utilitas | `--fms-space` | `space` | 4 | 4 |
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
  "utilities": { "syntax": "both", "prefix": "" },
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

**Utilitas.** `fms_utilities.dart` berisi kelas yang sama sebagai method, ditulis dari dalam ke luar. Satu langkah tetap 4 px:

```dart
Text('Halo').p(4).bg(warna).rounded().mb(4);   // p-4 bg-... rounded mb-4
Text('Rp 27.000').text2xl().heavy();           // text-2xl font-extrabold
Text('Hemat').hideFrom(FmsScreen.md);          // md:hidden

FmsCols( // row g-4
  gap: 4,
  children: [
    FmsCol(span: 12, md: 8, child: isi),       // col-12 col-md-8
    FmsCol(span: 12, md: 4, child: samping),
  ],
);
```

Ada juga `FmsVStack`, `FmsHStack`, `FmsCluster`, `FmsContainer`, `FmsGap`, dan `context.at(1, md: 2, lg: 3)` untuk nilai yang berbeda per ukuran layar.

**Aplikasi katalog.** Semua widget dalam satu aplikasi, dengan tombol untuk pindah gaya. Contohnya (`demos.dart`) dibuat oleh build dari sumber yang sama dengan galeri.

![Layar Flutter: dashboard dan daftar harga gaya Global, faktur dan profil gaya Corporate](https://faizmsyam.github.io/design-system/docs/flutter.png)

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
dist/                 hasil build: fms.css, fms-corporate.css, fms-utilities.css, fms.js, fms_ui.dart, tokens
tools/                build.mjs, utilities.mjs (berkas utilitas kecil), shared.dart (bagian Flutter yang dipakai bersama), dan data dokumentasi (catalog.mjs)
fms.config.json       setelan kedua gaya, daftar komponen, dan pilihan import
tests/                test otomatis: komponen, palet, alur akun, dan hasil build
CHANGELOG.md          catatan versi, juga ditampilkan di situs
```

`<id>.corporate.css` hanya berisi bedanya. Build menggabungkannya dengan `<id>.css` menjadi satu lembar yang rapi, jadi hasil akhirnya tidak punya aturan ganda.

Menambah komponen: buat `web/<id>/`, `flutter/lib/src/fms_<id>.dart`, dan satu entri di `tools/catalog.mjs`, lalu build.

## Test dan rilis

```sh
npm install
npx playwright install chromium
npm test
```

`npm test` membuka setiap komponen di Chromium, dalam dua gaya, terang dan gelap. Yang diperiksa: aksesibilitas (axe-core), galat JavaScript, muat di layar 360 px, kontras teks di semua palet, dan apakah `dist/` sudah sama dengan sumbernya. Lamanya sekitar 4 menit. GitHub Actions menjalankannya di setiap push.

Merilis versi baru:

1. Naikkan `VERSION` di `assets/theme.js`, tulis catatannya di `CHANGELOG.md`, lalu `npm run build`.
2. Jalankan `npm test`.
3. Jalankan `npm publish`. Berkas `.min` dibuat otomatis sebelum paketnya dikirim.

Setelah paketnya terbit, pemakainya cukup memasang `fms-design-system`:

```js
import 'fms-design-system/fms-corporate.css'; // atau fms.css
import 'fms-design-system'; // menjalankan komponennya
```

```html
<!-- tanpa npm, lewat CDN -->
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/fms-design-system@2/dist/fms-corporate.min.css">
<script src="https://cdn.jsdelivr.net/npm/fms-design-system@2/dist/fms.min.js" defer></script>
```

## Dukungan browser

Chrome dan Edge 114, Firefox 125, Safari 17, atau yang lebih baru. Diuji di Chromium 159, Firefox 162, dan WebKitGTK 2.52 di Linux; belum diuji di HP dan Safari sungguhan.

## Pindah dari 1.1

**Web.** Tidak ada yang wajib diubah. Nama kelas, atribut, event, dan `--fms-radius` tetap sama, dan `fms.css` tetap bergaya Global. `fms.config.json` lama masih terbaca sebagai setelan Global.

1. Ganti isi folder `dist/` dengan yang baru.
2. Mau gaya Corporate: ganti `fms.css` menjadi `fms-corporate.css`. Markup-nya tidak berubah.
3. Mau utilitas: muat `fms-utilities.css` setelahnya. Kalau halamannya sudah memakai Bootstrap atau Tailwind, pakai awalan dulu.
4. Kalau dulu menyalin dari `web/components/<id>.html`: sumbernya sekarang folder `web/<id>/` dengan HTML, CSS, dan JS terpisah.

**Flutter.** Ada tiga hal yang berubah:

1. Pasang temanya di `MaterialApp`: `theme: FmsTheme.light()` dan `darkTheme: FmsTheme.dark()`.
2. Widget yang disalin satuan butuh `fms_theme.dart` di sebelahnya.
3. `FmsTheme.radius`, `FmsTheme.duration`, dan `FmsTheme.spring` pindah ke `FmsTokens.of(context)`.

## Aksesibilitas

- Bisa dipakai dengan keyboard, dengan fokus yang selalu terlihat. Pengecualiannya kotak tanda tangan di **Layar persetujuan**: sediakan cara lain untuk menyetujui.
- Kontras teks minimal 4,5 : 1 di semua palet, terang maupun gelap, di kedua gaya. Diperiksa otomatis lewat `npm test`.
- Gerak dimatikan saat pengguna memilih *reduce motion*. Loader hanya diperlambat.
- Widget Flutter mengikuti ukuran teks sistem.

Tanda tangan di layar itu hanya gambar, bukan tanda tangan elektronik tersertifikasi.
