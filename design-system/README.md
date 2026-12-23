# FMS Design System

57 komponen dan layar interaktif untuk **Web** (HTML, CSS, JavaScript) dan **Flutter**. Setiap kode berdiri sendiri, jadi bisa langsung disalin ke project.

![Galeri web dengan huruf F, M, dan S sebagai pengatur tema](docs/web.png)

Buka `index.html` di browser untuk melihat galerinya. Tidak perlu server atau `npm install`.

- Geser huruf **F**, **M**, dan **S** untuk mengatur radius, pantulan, dan palet. Semua komponen langsung ikut.
- Tekan **Salin HTML** atau **Salin Flutter**. Warna, radius, dan kurva yang sedang aktif ikut tertulis di kodenya.
- Buka detail komponen untuk parameter, event, aksesibilitas, dan prompt siap tempel ke asisten kode.

## Web

**Satu komponen.** Salin dari galeri, tempel di halaman mana pun.

**Semuanya sekaligus.** Muat dua berkas ini, lalu cukup tulis markup-nya:

```html
<link rel="stylesheet" href="dist/fms.css">

<button class="fms-button" type="button">Simpan perubahan</button>

<script src="dist/fms.js"></script>
```

`fms.js` memasang perilaku ke elemen yang sudah ada saat skrip dijalankan. Untuk elemen yang dibuat belakangan (React, Vue, Livewire), salin skrip komponennya dan jalankan setelah elemen terpasang.

Tema memakai token CSS. Untuk mode gelap, ikuti sistem atau paksa dengan `<html data-theme="dark">`. Untuk Tailwind v4, salin tab **Tailwind v4** di bagian Pasang.

Font Plus Jakarta Sans opsional:

```html
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400..800&display=swap">
```

## Flutter

**Satu widget.** Salin dari galeri ke satu berkas `.dart`. Tidak ada package tambahan selain Material.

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
    theme: FmsTheme.light(),
    darkTheme: FmsTheme.dark(),
    home: Scaffold(
      body: Center(
        child: FmsButton(label: 'Simpan perubahan', onPressed: () {}),
      ),
    ),
  ),
);
```

**Aplikasi katalog.** Semua widget dalam satu aplikasi:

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

## Ganti tema untuk `dist/` dan package Flutter

Ubah `fms.config.json`, lalu jalankan `node tools/build.mjs` (Node 18 ke atas).

| Kunci | Isi |
| --- | --- |
| `palette` | `cabai`, `jambu`, `manggis`, `nila`, `banda`, `pandan`, `kunyit` |
| `brand` | Kode hex sendiri, misalnya `"#0a7f5a"`. Mengalahkan `palette`. |
| `radius` | 0 sampai 28 |
| `bounce` | 0 (tenang) sampai 0.7 (membal) |
| `duration` | Milidetik |
| `flutterImport` | `material_ui` atau `flutter` |

## Isi folder

```
index.html            galeri dan dokumentasi
assets/               skrip dan gaya galeri, plus theme.js (mesin tema)
web/components/       sumber komponen web
flutter/lib/          sumber widget Flutter
flutter/example/      aplikasi katalog
dist/                 hasil build: fms.css, fms.js, fms_ui.dart, tokens.json
tools/                build.mjs dan data dokumentasi (catalog.mjs)
fms.config.json       tema dan pilihan import
```

Menambah komponen: buat `web/components/<id>.html`, `flutter/lib/src/fms_<id>.dart`, dan satu entri di `tools/catalog.mjs`, lalu build.

## Aksesibilitas

- Bisa dipakai dengan keyboard, dengan fokus yang selalu terlihat. Pengecualiannya kotak tanda tangan di **Layar persetujuan**: sediakan cara lain untuk menyetujui.
- Kontras teks minimal 4,5 : 1 di ketujuh palet, terang maupun gelap.
- Gerak dimatikan saat pengguna memilih *reduce motion*. Loader hanya diperlambat.
- Widget Flutter mengikuti ukuran teks sistem.

Tanda tangan di layar itu hanya gambar, bukan tanda tangan elektronik tersertifikasi.

## Lisensi

MIT, Copyright (c) 2026 FMS Projects. Lihat [LICENSE](LICENSE).

Terinspirasi oleh [BLUE dari Blibli](https://blue.blibli.com/blue3/) dan [UI Moments](https://guanmo-ai.github.io/ui-moments/). Tidak ada kode atau aset dari keduanya yang dipakai di sini.
