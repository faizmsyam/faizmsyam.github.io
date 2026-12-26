// dart format off
// FMS Design System v2.1.0 | MIT License | (c) 2026 FMS Projects
// Dibuat oleh tools/build.mjs dari contoh di tools/catalog.mjs. Ubah di sana.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:fms_ui/fms_ui.dart';

class Demo {
  const Demo(this.group, this.name, this.hint, this.build, {this.isScreen = false});

  final String group;
  final String name;
  final String hint;
  final Widget Function() build;
  final bool isScreen;
}

const List<String> groups = ['Aksi', 'Form', 'Navigasi', 'Umpan balik', 'Tampilan data', 'Tata letak', 'Layar'];

/// State of the samples. Lives outside the list, so it survives scrolling.
int _demoSegment = 0;
bool _demoSwitch = true;
int _demoPlan = 1;
double _demoSlide = 12;
String _demoPay = 'QRIS';
Set<String> _demoChips = {'Mug', 'Dingin'};
int _demoNav = 0;
int _demoStep = 1;
int _demoPage = 3;
int _demoSide = 0;
int _demoBell = 2;
final GlobalKey _demoTour = GlobalKey();
int _demoShell = 0;
bool _demoFilter = true;

final List<Demo> demos = [
  Demo(
    'Aksi',
    'Button',
    'Riak dari titik sentuh',
    () => FmsButton(label: 'Simpan perubahan', onPressed: () {}),
  ),
  Demo(
    'Aksi',
    'Tombol proses',
    'Memuat, berhasil, gagal',
    () => FmsAsyncButton(
      label: 'Kirim dokumen',
      doneLabel: 'Terkirim',
      onPressed: () => Future<void>.delayed(const Duration(seconds: 2)),
    ),
  ),
  Demo(
    'Aksi',
    'Tahan untuk hapus',
    'Tekan dan tahan 1,1 detik',
    () => FmsHoldConfirm(
      label: 'Tahan untuk hapus',
      onConfirmed: () {},
    ),
  ),
  Demo(
    'Aksi',
    'Geser untuk bayar',
    'Geser sampai ujung',
    () => FmsSwipeConfirm(
      label: 'Geser untuk bayar',
      doneLabel: 'Pembayaran diproses',
      onConfirmed: () {},
    ),
  ),
  Demo(
    'Aksi',
    'Tombol suka',
    'Letupan dan angka bergulir',
    () => FmsLikeButton(count: 128, onChanged: (bool liked) {}),
  ),
  Demo(
    'Aksi',
    'Menu FAB',
    'Aksi mekar melengkung',
    () => FmsFabMenu(
      actions: [
        FmsFabAction(
          icon: Icons.qr_code_rounded,
          label: 'Pindai QR',
          onPressed: () {},
        ),
        FmsFabAction(
          icon: Icons.photo_camera_outlined,
          label: 'Ambil foto',
          onPressed: () {},
        ),
        FmsFabAction(
          icon: Icons.upload_rounded,
          label: 'Unggah berkas',
          onPressed: () {},
        ),
        FmsFabAction(
          icon: Icons.edit_outlined,
          label: 'Tulis catatan',
          onPressed: () {},
        ),
      ],
    ),
  ),
  Demo(
    'Aksi',
    'Kontrol segmen',
    'Pil meregang saat pindah',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) {
        return FmsSegmented(
          items: const ['Hari ini', 'Minggu', 'Bulan'],
          selected: _demoSegment,
          onChanged: (int i) => setState(() => _demoSegment = i),
        );
      },
    ),
  ),
  Demo(
    'Aksi',
    'Salin kode',
    'Ikon berubah jadi centang',
    () => const FmsCopyField(text: 'FMS-2026-1223'),
  ),
  Demo(
    'Aksi',
    'Grup tombol',
    'Yang ditekan mendesak tetangganya',
    () => FmsButtonGroup(
      children: [
        FmsGroupButton(
          icon: Icons.content_cut_rounded,
          label: 'Potong',
          onTap: () {},
        ),
        FmsGroupButton(
          icon: Icons.copy_rounded,
          label: 'Salin',
          onTap: () {},
        ),
        FmsGroupButton(
          icon: Icons.content_paste_rounded,
          label: 'Tempel',
          onTap: () {},
        ),
      ],
    ),
  ),
  Demo(
    'Aksi',
    'Split button',
    'Pilih cara menyimpannya',
    () => FmsSplitButton(
      options: const [
        FmsSplitOption('simpan', 'Simpan', 'Tetap di halaman ini'),
        FmsSplitOption('kirim', 'Simpan dan kirim', 'Pelanggan langsung dapat'),
        FmsSplitOption('draf', 'Simpan sebagai draf', 'Belum masuk laporan'),
      ],
      onPressed: (String value) {},
    ),
  ),
  Demo(
    'Aksi',
    'Tombol ikon',
    'Ikonnya menunjukkan status',
    () => Wrap(
      spacing: 10,
      children: [
        FmsIconButton(
          icon: Icons.star_outline_rounded,
          selectedIcon: Icons.star_rounded,
          selected: true,
          label: 'Simpan ke favorit',
          onChanged: (bool on) {},
        ),
        FmsIconButton(
          icon: Icons.mic_none_rounded,
          selectedIcon: Icons.mic_off_rounded,
          selected: false,
          label: 'Matikan mikrofon',
          onChanged: (bool on) {},
        ),
        FmsIconButton(
          icon: Icons.ios_share_rounded,
          label: 'Bagikan',
          onTap: () {},
        ),
      ],
    ),
  ),
  Demo(
    'Aksi',
    'Menu dropdown',
    'Bisa bertingkat, ketik hurufnya',
    () => FmsMenuButton(
      label: 'Kelola pesanan',
      items: [
        FmsMenuItem('Ubah', icon: Icons.edit_outlined, onTap: () {}),
        FmsMenuItem('Gandakan', icon: Icons.copy_rounded, onTap: () {}),
        FmsMenuItem(
          'Pindahkan ke',
          icon: Icons.folder_outlined,
          children: [
            FmsMenuItem('Diproses', onTap: () {}),
            FmsMenuItem('Dikirim', onTap: () {}),
            FmsMenuItem('Selesai', onTap: () {}),
          ],
        ),
        const FmsMenuItem.line(),
        FmsMenuItem(
          'Hapus',
          icon: Icons.delete_outline_rounded,
          danger: true,
          onTap: () {},
        ),
      ],
    ),
  ),
  Demo(
    'Aksi',
    'Pilihan tema',
    'Terang, gelap, atau ikut perangkat',
    () => FmsThemeToggle(value: ThemeMode.system, onChanged: (ThemeMode mode) {}),
  ),
  Demo(
    'Aksi',
    'Tautan',
    'Garisnya menggambar sendiri',
    () => FmsLink('Lihat semua pesanan', kind: FmsLinkKind.go, onTap: () {}),
  ),
  Demo(
    'Form',
    'Input teks',
    'Garis fokus dari titik klik',
    () => FmsTextField(
      label: 'Email',
      helper: 'Struk dikirim ke alamat ini.',
      keyboardType: TextInputType.emailAddress,
      validator: (String v) => v.contains('@')
          ? null
          : 'Alamatnya belum lengkap. Contoh: rani@toko.id',
    ),
  ),
  Demo(
    'Form',
    'Area teks',
    'Tumbuh sendiri, sisa huruf',
    () => const FmsTextArea(
      label: 'Catatan untuk kurir',
      hint: 'Contoh: titip di pos satpam',
    ),
  ),
  Demo(
    'Form',
    'Kata sandi',
    'Meteran kekuatan',
    () => FmsPasswordField(
      label: 'Kata sandi baru',
      onChanged: (String v) {},
    ),
  ),
  Demo(
    'Form',
    'Input OTP',
    'Coba ketik 482913',
    () => FmsOtpField(
      label: 'Masukkan 6 digit kode',
      onCompleted: (String code) async => code == '482913',
    ),
  ),
  Demo(
    'Form',
    'Input Rupiah',
    'Titik ribuan otomatis',
    () => FmsRupiahField(
      label: 'Uang diterima',
      initial: 50000,
      exact: 86000,
      onChanged: (int value) {},
    ),
  ),
  Demo(
    'Form',
    'Switch',
    'Jempol melar saat ditekan',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) =>
          FmsSwitch(
            label: 'Pesanan baru',
            caption: 'Bunyi dan getar',
            value: _demoSwitch,
            onChanged: (bool v) => setState(() => _demoSwitch = v),
          ),
    ),
  ),
  Demo(
    'Form',
    'Checklist',
    'Coretan dan progres',
    () => FmsChecklist(
      title: 'Tutup buku',
      items: const [
        'Hitung uang di laci',
        'Cocokkan dengan laporan',
        'Setor ke brankas',
        'Kunci aplikasi',
      ],
      initial: const {0},
      onChanged: (Set<int> done) {},
    ),
  ),
  Demo(
    'Form',
    'Kartu pilihan',
    'Penanda meluncur antar kartu',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) =>
          FmsRadioCards(
            options: const [
              FmsOption(
                'Sampai hari ini',
                caption: 'Dipesan sebelum 14.00',
                trailing: 'Rp 25.000',
              ),
              FmsOption(
                'Besok',
                caption: 'Kamis, 24 Desember',
                trailing: 'Rp 12.000',
              ),
              FmsOption(
                'Ambil di toko',
                caption: 'Siap dalam 1 jam',
                trailing: 'Gratis',
              ),
            ],
            selected: _demoPlan,
            onChanged: (int i) => setState(() => _demoPlan = i),
          ),
    ),
  ),
  Demo(
    'Form',
    'Slider',
    'Balon nilai berayun',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) =>
          FmsSlider(
            value: _demoSlide,
            min: 1,
            max: 30,
            unit: 'km',
            onChanged: (double v) => setState(() => _demoSlide = v),
          ),
    ),
  ),
  Demo(
    'Form',
    'Stepper jumlah',
    'Tahan untuk menambah cepat',
    () => FmsStepper(value: 2, max: 20, onChanged: (int v) {}),
  ),
  Demo(
    'Form',
    'Rating bintang',
    'Bintang muncul berurutan',
    () => FmsRating(
      title: 'Bagaimana pesananmu?',
      value: 4,
      onChanged: (int v) {},
    ),
  ),
  Demo(
    'Form',
    'Dropdown',
    'Pilihan turun berurutan',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) =>
          FmsDropdown(
            label: 'Metode bayar',
            items: const [
              'QRIS',
              'Tunai',
              'Kartu debit',
              'Transfer bank',
            ],
            value: _demoPay,
            onChanged: (String v) => setState(() => _demoPay = v),
          ),
    ),
  ),
  Demo(
    'Form',
    'Chip filter',
    'Bisa pilih lebih dari satu',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) =>
          FmsFilterChips(
            items: const [
              'Mug',
              'Teh',
              'Tanpa logo',
              'Dingin',
              'Buku',
              'Promo',
            ],
            selected: _demoChips,
            onChanged: (Set<String> v) =>
                setState(() => _demoChips = v),
          ),
    ),
  ),
  Demo(
    'Form',
    'Pencarian',
    'Tombol mekar jadi kolom',
    () => FmsSearch(
      hint: 'Cari produk',
      items: const [
        'Mug keramik',
        'Pulpen gel',
        'Map dokumen',
        'Buku catatan',
        'Tas kanvas',
      ],
      onPicked: (String v) {},
    ),
  ),
  Demo(
    'Form',
    'Kalender',
    'Bulan bergeser, Senin di depan',
    () => FmsCalendar(onChanged: (DateTime v) {}),
  ),
  Demo(
    'Form',
    'Unggah berkas',
    'Letakkan berkas di sini',
    () => FmsUpload(
      files: const [
        FmsUploadItem(
          name: 'bukti-transfer.jpg',
          size: '840 KB',
          progress: 1,
        ),
        FmsUploadItem(
          name: 'kontrak-sewa.pdf',
          size: '1,2 MB',
          progress: 0.6,
        ),
      ],
      onPick: () {},
      onRemove: (int i) {},
    ),
  ),
  Demo(
    'Form',
    'Date picker',
    'Ketik atau pilih di kalender',
    () => FmsDateField(
      label: 'Jatuh tempo',
      value: DateTime(2026, 12, 24),
      first: DateTime(2026),
      last: DateTime(2028, 12, 31),
      holidays: {DateTime(2026, 12, 25): 'Natal'},
      onChanged: (DateTime? date) {},
    ),
  ),
  Demo(
    'Form',
    'Rentang tanggal',
    'Pintasan 30 hari terakhir',
    () => FmsDateRangeField(
      label: 'Periode laporan',
      value: DateTimeRange(
        start: DateTime(2026, 12),
        end: DateTime(2026, 12, 24),
      ),
      onChanged: (DateTimeRange range) {},
    ),
  ),
  Demo(
    'Form',
    'Input jam',
    'Jarum ikut berputar',
    () => FmsTimeField(
      label: 'Jam ambil',
      value: const TimeOfDay(hour: 14, minute: 30),
      first: const TimeOfDay(hour: 8, minute: 0),
      last: const TimeOfDay(hour: 21, minute: 0),
      onChanged: (TimeOfDay? time) {},
    ),
  ),
  Demo(
    'Form',
    'Bulan dan tahun',
    'Tanpa tanggal',
    () => FmsMonthField(
      label: 'Masa pajak',
      value: DateTime(2026, 12),
      first: DateTime(2020),
      last: DateTime(2027, 6),
      onChanged: (DateTime month) {},
    ),
  ),
  Demo(
    'Form',
    'Select2',
    'Cari, multi, grup, server',
    () => FmsSelect2<String>(
      label: 'Tim',
      multiple: true,
      options: const [
        FmsSelectOption('rani', 'Rani Wijaya'),
        FmsSelectOption('bagas', 'Bagas Pratama'),
        FmsSelectOption('sinta', 'Sinta Maharani'),
        FmsSelectOption('yoga', 'Yoga Saputra'),
      ],
      selected: const ['rani', 'bagas'],
      onChanged: (List<String> values) {},
    ),
  ),
  Demo(
    'Form',
    'Autocomplete',
    'Saran abu-abu, Tab untuk melengkapi',
    () => FmsAutocomplete(
      label: 'Pelanggan',
      hint: 'Nama atau nomor HP',
      suggestions: const [
        FmsSuggestion('Rani Wijaya', '0812 5550 1234'),
        FmsSuggestion('Ratna Kusuma', '0857 5550 9012'),
        FmsSuggestion('Bagas Pratama', '0811 5550 3456'),
      ],
      onPicked: (FmsSuggestion item) {},
    ),
  ),
  Demo(
    'Form',
    'Pilihan berjenjang',
    'Provinsi, kota, kecamatan',
    () => FmsCascadeField(
      label: 'Wilayah',
      levels: const ['Provinsi', 'Kota', 'Kecamatan'],
      value: const ['Banten', 'Kota Tangerang', 'Cipondoh'],
      data: const {
        'Banten': {
          'Kota Tangerang': ['Batuceper', 'Cipondoh', 'Karawaci'],
          'Kota Serang': ['Kasemen', 'Serang'],
        },
        'Jawa Barat': {
          'Kota Bandung': ['Andir', 'Coblong', 'Lengkong'],
        },
      },
      onChanged: (List<String> path) {},
    ),
  ),
  Demo(
    'Form',
    'Tree select',
    'Centang satu cabang sekaligus',
    () => FmsTreeSelect(
      label: 'Unit penerima',
      hint: 'Pilih unit',
      nodes: const [
        FmsTreeNode('dinkes', 'Dinas Kesehatan', [
          FmsTreeNode('pkm-cipondoh', 'Puskesmas Cipondoh'),
          FmsTreeNode('pkm-ciledug', 'Puskesmas Ciledug'),
          FmsTreeNode('labkesda', 'Laboratorium Daerah'),
        ]),
        FmsTreeNode('kominfo', 'Dinas Kominfo'),
      ],
      selected: const {'pkm-cipondoh', 'kominfo'},
      onChanged: (Set<String> values) {},
    ),
  ),
  Demo(
    'Form',
    'Input tag',
    'Enter atau koma, lalu lanjut',
    () => FmsTagInput(
      label: 'Kata kunci',
      hint: 'Tambah, lalu Enter',
      values: const ['mug', 'promo', 'akhir tahun'],
      max: 6,
      onChanged: (List<String> values) {},
    ),
  ),
  Demo(
    'Form',
    'Input angka',
    'Titik ribuan otomatis, label bisa digeser',
    () => FmsNumberField(
      label: 'Berat',
      unit: 'kg',
      value: 1250.5,
      step: 0.5,
      decimals: 1,
      max: 100000,
      onChanged: (double value) {},
    ),
  ),
  Demo(
    'Form',
    'Input group',
    'Awalan, akhiran, pilihan, tombol',
    () => const FmsInputGroup(
      label: 'Alamat toko',
      prefix: 'https://',
      suffix: '.web.id',
      value: 'tokotepikali',
    ),
  ),
  Demo(
    'Form',
    'Input bermasker',
    'NIK, NPWP, nomor HP',
    () => FmsMaskedField(
      label: 'NIK',
      mask: '000000 000000 0000',
      value: '367101240890',
      helper: 'Sesuai KTP.',
      error: 'NIK terdiri dari 16 angka.',
      onChanged: (String value) {},
    ),
  ),
  Demo(
    'Form',
    'Checkbox',
    'Centang berubah jadi strip',
    () => FmsCheckboxGroup(
      label: 'Izin akses',
      allLabel: 'Semua izin',
      options: const [
        FmsCheckOption('lihat', 'Lihat pesanan', caption: 'Termasuk riwayatnya'),
        FmsCheckOption('harga', 'Ubah harga'),
        FmsCheckOption('hapus', 'Hapus transaksi'),
      ],
      selected: const {'lihat', 'harga'},
      onChanged: (Set<String> values) {},
    ),
  ),
  Demo(
    'Form',
    'Radio',
    'Titik jatuh lalu mantap',
    () => FmsRadioGroup(
      label: 'Kirim struk lewat',
      options: const [
        FmsRadioOption('wa', 'WhatsApp'),
        FmsRadioOption('email', 'Email', caption: 'Sampai dalam 1 menit'),
        FmsRadioOption('cetak', 'Cetak di kasir'),
      ],
      value: 'wa',
      onChanged: (String value) {},
    ),
  ),
  Demo(
    'Form',
    'Color picker',
    'Bidang warna, hex, dan contoh',
    () => FmsColorPicker(
      label: 'Warna label',
      value: const Color(0xFF00718F),
      swatches: const [
        Color(0xFFD6330F),
        Color(0xFFFFB800),
        Color(0xFF1F7A37),
        Color(0xFF00718F),
        Color(0xFF1B4B91),
      ],
      onChanged: (Color color) {},
    ),
  ),
  Demo(
    'Form',
    'Form dengan ringkasan galat',
    'Kirim kosong untuk mencoba',
    () => FmsForm(
      submitLabel: 'Daftarkan toko',
      sections: [
        FmsFormSection('Pemilik', [
          FmsFormFieldSpec(
            name: 'nama',
            label: 'Nama lengkap',
            validator: (String v) =>
                v.isEmpty ? 'Tulis nama lengkap sesuai KTP.' : null,
          ),
        ]),
        FmsFormSection('Toko', [
          FmsFormFieldSpec(
            name: 'toko',
            label: 'Nama toko',
            validator: (String v) =>
                v.length < 3 ? 'Nama toko minimal 3 huruf.' : null,
          ),
          const FmsFormFieldSpec(name: 'catatan', label: 'Catatan'),
        ]),
      ],
      onSubmit: (Map<String, String> values) {},
    ),
  ),
  Demo(
    'Form',
    'Crop foto',
    'Geser, cubit, lalu kirim',
    () => FmsImageCrop(
      image: const NetworkImage('https://picsum.photos/id/64/800/600'),
      round: true,
      onChanged: (Rect visible) {},
    ),
  ),
  Demo(
    'Form',
    'Edit di tempat',
    'Klik teksnya, ubah, Enter',
    () => FmsInlineEdit(
      label: 'Nama toko',
      value: 'Toko Tepi Kali',
      onSave: (String value) => Future<void>.delayed(
        const Duration(milliseconds: 600),
      ),
    ),
  ),
  Demo(
    'Form',
    'Range dua titik',
    'Batang ikut menyala',
    () => FmsRangeSlider(
      label: 'Rentang harga',
      values: const RangeValues(30000, 90000),
      max: 150000,
      step: 5000,
      minGap: 10000,
      bars: const [2, 4, 7, 12, 17, 20, 16, 13, 9, 6, 5, 3, 2, 2, 1],
      onChanged: (RangeValues values) {},
    ),
  ),
  Demo(
    'Form',
    'Tanda tangan',
    'Gambar, atau ketik nama',
    () => FmsSignaturePad(
      label: 'Tanda tangan penerima',
      onChanged: (bool signed) {},
    ),
  ),
  Demo(
    'Form',
    'Transfer',
    'Dua daftar, pindah sekaligus',
    () => FmsTransfer<String>(
      leftTitle: 'Semua petugas',
      rightTitle: 'Piket Sabtu',
      options: const {
        'rani': 'Rani Wijaya',
        'bagas': 'Bagas Pratama',
        'sinta': 'Sinta Maharani',
        'yoga': 'Yoga Saputra',
        'dewi': 'Dewi Lestari',
      },
      selected: const {'bagas', 'dewi'},
      onChanged: (Set<String> values) {},
    ),
  ),
  Demo(
    'Form',
    'Wizard',
    'Satu langkah, lalu periksa',
    () => FmsWizard(
      doneLabel: 'Simpan',
      onDone: () {},
      steps: const [
        FmsWizardStep(
          title: 'Barang',
          child: TextField(
            decoration: InputDecoration(labelText: 'Nama barang'),
          ),
        ),
        FmsWizardStep(
          title: 'Stok',
          child: TextField(
            decoration: InputDecoration(labelText: 'Jumlah awal'),
          ),
        ),
        FmsWizardStep(
          title: 'Periksa',
          child: Text('Pastikan semuanya sudah benar.'),
        ),
      ],
    ),
  ),
  Demo(
    'Form',
    'Input nomor HP',
    'Tempel +65 9123 4567',
    () => FmsPhoneField(
      label: 'Nomor HP',
      helper: 'Kode masuk dikirim lewat WhatsApp.',
      onChanged: (String number, bool valid) {},
    ),
  ),
  Demo(
    'Form',
    'Keypad PIN',
    'PIN-nya 123456',
    () => FmsPinPad(
      title: 'Masukkan PIN',
      onDone: (String pin) async => pin == '123456',
    ),
  ),
  Demo(
    'Form',
    'Skala nilai 0 sampai 10',
    'Geser kursor dari 0 ke 10',
    () => FmsNps(
      question: 'Seberapa mungkin kamu mengajak teman makan di sini?',
      low: 'Tidak mungkin',
      high: 'Pasti',
      onSubmit: (int value, String note) {},
    ),
  ),
  Demo(
    'Navigasi',
    'Tabs',
    'Garis meregang, isi ikut arah',
    () => const FmsTabs(
      tabs: [
        FmsTab(
          'Diproses',
          badge: '8',
          child: Text('8 pesanan sedang dikemas'),
        ),
        FmsTab(
          'Dikirim',
          badge: '3',
          child: Text('3 pesanan di perjalanan'),
        ),
        FmsTab('Selesai', child: Text('41 pesanan selesai bulan ini')),
      ],
    ),
  ),
  Demo(
    'Navigasi',
    'Navigasi bawah',
    'Menu aktif melebar',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) =>
          FmsBottomNav(
            items: const [
              FmsNavItem(Icons.home_outlined, 'Beranda'),
              FmsNavItem(Icons.receipt_long_outlined, 'Pesanan'),
              FmsNavItem(Icons.inventory_2_outlined, 'Stok'),
              FmsNavItem(Icons.person_outline_rounded, 'Akun'),
            ],
            index: _demoNav,
            onChanged: (int i) => setState(() => _demoNav = i),
          ),
    ),
  ),
  Demo(
    'Navigasi',
    'Akordeon',
    'Plus berputar jadi minus',
    () => const FmsAccordion(
      items: [
        FmsAccordionItem(
          'Kapan pesanan dikirim?',
          'Pesanan sebelum pukul 14.00 dikirim hari itu juga.',
        ),
        FmsAccordionItem(
          'Bagaimana cara retur?',
          'Buka detail pesanan, pilih Retur, lalu foto barangnya.',
        ),
        FmsAccordionItem(
          'Bisa bayar di tempat?',
          'Bisa, untuk pesanan sampai Rp 500.000.',
        ),
      ],
    ),
  ),
  Demo(
    'Navigasi',
    'Langkah',
    'Garis mengisi ke langkah berikut',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) =>
          GestureDetector(
            onTap: () =>
                setState(() => _demoStep = (_demoStep + 1) % 4),
            child: FmsSteps(
              labels: const ['Keranjang', 'Alamat', 'Bayar', 'Selesai'],
              current: _demoStep,
            ),
          ),
    ),
  ),
  Demo(
    'Navigasi',
    'Paginasi',
    'Lebar tetap, penanda meluncur',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) =>
          FmsPagination(
            total: 12,
            page: _demoPage,
            onChanged: (int p) => setState(() => _demoPage = p),
          ),
    ),
  ),
  Demo(
    'Navigasi',
    'Menu samping',
    'Ciut jadi deretan ikon',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) =>
          FmsSidebar(
            items: const [
              FmsSideItem(Icons.home_outlined, 'Ringkasan'),
              FmsSideItem(
                Icons.description_outlined,
                'Dokumen',
                badge: '12',
              ),
              FmsSideItem(Icons.draw_outlined, 'Tanda tangan'),
              FmsSideItem(Icons.bar_chart_rounded, 'Laporan'),
            ],
            index: _demoSide,
            onChanged: (int i) => setState(() => _demoSide = i),
          ),
    ),
  ),
  Demo(
    'Navigasi',
    'App bar gulir',
    'Gulir daftarnya',
    () => SizedBox(
      height: 520,
      child: FmsCollapsingPage(
        title: 'Pesanan',
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
        slivers: [
          SliverList.builder(
            itemCount: 20,
            itemBuilder: (BuildContext context, int i) =>
                ListTile(title: Text('Pesanan ${i + 1}')),
          ),
        ],
      ),
    ),
  ),
  Demo(
    'Umpan balik',
    'Toast',
    'Tumpuk, geser, urungkan',
    () => Builder(
      builder: (BuildContext context) => FilledButton(
        onPressed: () => FmsToast.show(
          context,
          message: 'Menu dihapus',
          actionLabel: 'Urungkan',
          onAction: () {},
          danger: true,
        ),
        child: const Text('Hapus menu'),
      ),
    ),
  ),
  Demo(
    'Umpan balik',
    'Dialog konfirmasi',
    'Tumbuh dari tombolnya',
    () => Builder(
      builder: (BuildContext context) => FilledButton(
        onPressed: () => showFmsDialog(
          context,
          title: 'Tolak dokumen ini?',
          message: 'Pengirim mendapat pemberitahuan dan bisa mengirim ulang.',
          confirmLabel: 'Tolak dokumen',
          danger: true,
        ),
        child: const Text('Tolak dokumen'),
      ),
    ),
  ),
  Demo(
    'Umpan balik',
    'Bottom sheet',
    'Tarik turun untuk menutup',
    () => Builder(
      builder: (BuildContext context) => FilledButton(
        onPressed: () => showFmsSheet(
          context,
          title: 'Bagikan struk',
          actions: const [
            FmsSheetAction(
              Icons.mail_outline_rounded,
              'Kirim ke email',
            ),
            FmsSheetAction(
              Icons.smartphone_rounded,
              'Kirim ke nomor HP',
            ),
            FmsSheetAction(Icons.download_rounded, 'Simpan PDF'),
          ],
        ),
        child: const Text('Bagikan struk'),
      ),
    ),
  ),
  Demo(
    'Umpan balik',
    'Banner pesan',
    'Tutup, sisanya merapat',
    () => const FmsAlert(
      tone: FmsAlertTone.warning,
      title: 'Stok tinggal 3',
      message: 'Pesan lagi sebelum Jumat.',
    ),
  ),
  Demo(
    'Umpan balik',
    'Progres cincin',
    'Selesai jadi centang',
    () => TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(seconds: 4),
      builder: (BuildContext context, double value, _) =>
          FmsProgressRing(value: value),
    ),
  ),
  Demo(
    'Umpan balik',
    'Skeleton',
    'Kilau serempak, tanpa lompat',
    () => const FmsSkeleton(
      loading: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FmsBone(width: 160, height: 20),
          SizedBox(height: 10),
          FmsBone(width: 260, height: 14),
          SizedBox(height: 8),
          FmsBone(width: 220, height: 14),
        ],
      ),
    ),
  ),
  Demo(
    'Umpan balik',
    'Loader',
    'Titik yang mengeja F, M, S',
    () => const Row(
      mainAxisSize: MainAxisSize.min,
      children: [FmsDotLoader(), SizedBox(width: 48), FmsBarLoader()],
    ),
  ),
  Demo(
    'Umpan balik',
    'Tooltip',
    'Satu tip meluncur antar ikon',
    () => FmsTipBar(
      items: [
        FmsTipItem(Icons.copy_rounded, 'Salin', () {}),
        FmsTipItem(Icons.download_rounded, 'Unduh sebagai PDF', () {}),
        FmsTipItem(Icons.share_outlined, 'Bagikan', () {}),
      ],
    ),
  ),
  Demo(
    'Umpan balik',
    'Lonceng notifikasi',
    'Berayun saat ada yang baru',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) => FmsBell(
        count: _demoBell,
        onPressed: () => setState(() => _demoBell++),
      ),
    ),
  ),
  Demo(
    'Umpan balik',
    'Tarik untuk segarkan',
    'Tarik judulnya ke bawah',
    () => SizedBox(
      height: 420,
      child: FmsPullRefresh(
        onRefresh: () =>
            Future<void>.delayed(const Duration(seconds: 1)),
        child: ListView(
          children: const [
            ListTile(title: Text('Pulpen gel')),
            ListTile(title: Text('Map dokumen')),
            ListTile(title: Text('Buku catatan')),
          ],
        ),
      ),
    ),
  ),
  Demo(
    'Umpan balik',
    'Keadaan kosong',
    'Kotaknya terbuka',
    () => FmsEmptyState(
      title: 'Belum ada pesanan hari ini',
      message: 'Pesanan baru muncul di sini begitu masuk.',
      actionLabel: 'Buat pesanan',
      onAction: () {},
    ),
  ),
  Demo(
    'Umpan balik',
    'Modal',
    'Ubah isinya, lalu coba tutup',
    () => Builder(
      builder: (BuildContext context) => FilledButton(
        onPressed: () => showFmsModal(
          context,
          title: 'Ubah menu',
          changed: () => true,
          child: const Column(
            spacing: 14,
            children: [
              TextField(decoration: InputDecoration(labelText: 'Nama menu')),
              TextField(decoration: InputDecoration(labelText: 'Harga')),
            ],
          ),
        ),
        child: const Text('Ubah menu'),
      ),
    ),
  ),
  Demo(
    'Umpan balik',
    'Drawer samping',
    'Buka, lalu geser ke samping',
    () => Builder(
      builder: (BuildContext context) => FilledButton(
        onPressed: () => showFmsDrawer(
          context,
          title: 'Saring pesanan',
          onReset: () {},
          child: const Text('Isi saringan di sini.'),
        ),
        child: const Text('Saring pesanan'),
      ),
    ),
  ),
  Demo(
    'Umpan balik',
    'Popover',
    'Klik namanya',
    () => FmsPopoverCard(
      content: (BuildContext context) => const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Rani Wijaya'),
          Text('Staf keuangan. Hari ini sudah menyelesaikan 41 pesanan.'),
        ],
      ),
      child: const Text('Rani Wijaya'),
    ),
  ),
  Demo(
    'Umpan balik',
    'Konfirmasi kecil',
    'Klik ikon tempat sampah',
    () => FmsConfirmButton(
      icon: Icons.delete_outline_rounded,
      label: 'Hapus berkas',
      ask: 'Hapus berkas ini?',
      yes: 'Hapus',
      onConfirm: () {},
    ),
  ),
  Demo(
    'Umpan balik',
    'Progress bar',
    'Klik untuk mengulang',
    () => const FmsProgressBar(
      value: 0.64,
      label: 'Mengunggah 3 berkas',
      doneLabel: '3 berkas terunggah',
      caption: 'Sisa sekitar 12 detik',
    ),
  ),
  Demo(
    'Umpan balik',
    'Halaman hasil dan galat',
    'Angka nolnya mengikuti kursor',
    () => FmsResult(
      kind: FmsResultKind.notFound,
      title: 'Halaman ini tidak ada',
      message: 'Alamatnya mungkin salah ketik, atau halamannya sudah dipindah.',
      actions: [
        FilledButton(onPressed: () {}, child: const Text('Ke beranda')),
      ],
    ),
  ),
  Demo(
    'Umpan balik',
    'Tur panduan',
    'Ikuti tiga langkahnya',
    () => FilledButton(
      key: _demoTour,
      onPressed: () => startFmsTour(
        _demoTour.currentContext!,
        [
          FmsTourStep(
            target: _demoTour,
            title: 'Mulai dari sini',
            text: 'Tombol ini membuka panduannya lagi kapan saja.',
          ),
        ],
      ),
      child: const Text('Kenalan dulu'),
    ),
  ),
  Demo(
    'Umpan balik',
    'Penampil gambar',
    'Klik satu foto, geser, cubit',
    () => const FmsPhotoGrid(
      photos: [
        FmsPhoto(
          image: NetworkImage('https://picsum.photos/id/28/900/600'),
          caption: 'Hutan pinus saat pagi',
        ),
        FmsPhoto(
          image: NetworkImage('https://picsum.photos/id/29/900/600'),
          caption: 'Pegunungan dari jauh',
        ),
        FmsPhoto(
          image: NetworkImage('https://picsum.photos/id/57/900/600'),
          caption: 'Sungai di kaki bukit',
        ),
      ],
    ),
  ),
  Demo(
    'Umpan balik',
    'Banner pengumuman',
    'Ganti pesannya dengan panah',
    () => FmsBanner(
      messages: const [
        FmsBannerMessage(
          'Gratis ongkir sampai 31 Desember.',
          action: 'Lihat syaratnya',
        ),
        FmsBannerMessage('Pada 24 Desember kantor tutup pukul 18.00.'),
      ],
      onClose: () {},
    ),
  ),
  Demo(
    'Umpan balik',
    'Persetujuan cookie',
    'Klik Atur sendiri',
    () => FmsConsent(
      title: 'Data penggunaan',
      message: 'Data wajib menjaga kamu tetap masuk. Sisanya hanya dikirim kalau kamu izinkan.',
      options: const [
        FmsConsentOption('wajib', 'Wajib', 'Masuk akun', required: true),
        FmsConsentOption('statistik', 'Statistik', 'Layar yang sering dibuka'),
        FmsConsentOption('pemasaran', 'Pemasaran', 'Promo yang sesuai'),
      ],
      onDone: (Map<String, bool> answer) {},
    ),
  ),
  Demo(
    'Tampilan data',
    'Kartu produk',
    'Miring mengikuti kursor',
    () => FmsProductCard(
      title: 'Mug keramik',
      price: 'Rp 22.000',
      onAdd: (int count) {},
    ),
  ),
  Demo(
    'Tampilan data',
    'Avatar bertumpuk',
    'Ketuk +3 untuk melihat semua',
    () => const FmsAvatarGroup(
      names: [
        'Rani Wijaya',
        'Bagas Pratama',
        'Sinta Maharani',
        'Yoga Saputra',
        'Dewi Lestari',
        'Arif Nugroho',
        'Maya Kusuma',
      ],
    ),
  ),
  Demo(
    'Tampilan data',
    'Kartu statistik',
    'Sentuh garisnya',
    () => FmsStatCard(
      label: 'Penjualan 7 hari',
      values: const [820, 910, 760, 1180, 1040, 1390, 1520],
      labels: const ['Kam', 'Jum', 'Sab', 'Min', 'Sen', 'Sel', 'Rab'],
      format: (double v) => 'Rp ${v.round()} rb',
      delta: '18% dari minggu lalu',
    ),
  ),
  Demo(
    'Tampilan data',
    'Grafik batang',
    'Ketuk batang, ganti minggu',
    () => const FmsBarChart(
      title: 'Pesanan per hari',
      unit: 'pesanan',
      values: [42, 38, 51, 47, 63, 88, 74],
      labels: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
    ),
  ),
  Demo(
    'Tampilan data',
    'Tabel urut',
    'Klik judul kolom',
    () => const FmsSortableTable(
      columns: ['Faktur', 'Pelanggan', 'Total'],
      rows: [
        [
          FmsCell('INV-1042'),
          FmsCell('Toko Sinar Pagi'),
          FmsCell('4.250.000', sort: 4250000),
        ],
        [
          FmsCell('INV-1039'),
          FmsCell('Toko Bu Tini'),
          FmsCell('1.875.000', sort: 1875000),
        ],
        [
          FmsCell('INV-1041'),
          FmsCell('Toko Tepi Kali'),
          FmsCell('960.000', sort: 960000),
        ],
      ],
    ),
  ),
  Demo(
    'Tampilan data',
    'Daftar geser',
    'Geser baris ke kiri',
    () => FmsSwipeList(
      items: const [
        FmsSwipeItem('Undangan rapat kerja', 'Bagas Pratama, 09.12'),
        FmsSwipeItem('Penawaran laptop kantor', 'Dewi Lestari, 08.40'),
        FmsSwipeItem('Laporan stok Desember', 'Arif Nugroho, kemarin'),
      ],
      onArchive: (FmsSwipeItem item) {},
      onDelete: (FmsSwipeItem item) {},
    ),
  ),
  Demo(
    'Tampilan data',
    'Carousel',
    'Bentuknya bergeser beda laju',
    () => const FmsCarousel(
      slides: [
        FmsSlide(
          'Barang kedua gratis',
          'Setiap Senin, sampai pukul 11.00',
        ),
        FmsSlide('Ongkir Rp 0', 'Belanja minimal Rp 75.000'),
        FmsSlide('Bawa tas sendiri', 'Potongan Rp 3.000 per barang'),
      ],
    ),
  ),
  Demo(
    'Tampilan data',
    'Lacak pesanan',
    'Garis mengalir ke bawah',
    () => const FmsTimeline(
      current: 2,
      steps: [
        FmsTrackStep('Pesanan dikemas', 'Tangerang, 09.12'),
        FmsTrackStep('Diserahkan ke kurir', 'Tangerang, 11.40'),
        FmsTrackStep('Dalam perjalanan', 'Perkiraan tiba 14.30'),
        FmsTrackStep('Sampai di alamat', 'Menunggu'),
      ],
    ),
  ),
  Demo(
    'Tampilan data',
    'Tumpukan kartu',
    'Geser kanan setuju, kiri tolak',
    () => FmsCardStack(
      items: const [
        FmsStackItem(
          'Cuti tahunan',
          'Sinta Maharani',
          '28 sampai 31 Desember',
        ),
        FmsStackItem(
          'Lembur',
          'Yoga Saputra',
          'Sabtu 26 Desember, 5 jam',
        ),
        FmsStackItem('Reimburse', 'Dewi Lestari', 'Rp 340.000'),
      ],
      onAnswer: (FmsStackItem item, bool approved) {},
    ),
  ),
  Demo(
    'Tampilan data',
    'Struk kasir',
    'Tekan Cetak struk',
    () => FmsReceipt(
      store: 'Toko Tepi Kali',
      date: '23 Desember 2026, 14.52',
      lines: const [
        FmsReceiptLine('2 Mug keramik', '44.000'),
        FmsReceiptLine('1 Buku catatan', '18.000'),
        FmsReceiptLine('1 Tas kanvas', '24.000'),
      ],
      total: 'Rp 86.000',
      onPrint: () {},
    ),
  ),
  Demo(
    'Tampilan data',
    'Kupon',
    'Sobek untuk memakai',
    () => FmsVoucher(
      title: 'Rp 15.000',
      subtitle: 'Minimal belanja Rp 60.000',
      caption: 'Sampai 31 Desember 2026',
      onChanged: (bool used) {},
    ),
  ),
  Demo(
    'Tampilan data',
    'Hitung mundur',
    'Papan angka membalik',
    () => const FmsCountdown(
      duration: Duration(hours: 2, minutes: 44, seconds: 34),
    ),
  ),
  Demo(
    'Tampilan data',
    'Badge dan status',
    'Tekan Pesan masuk',
    () => const Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FmsBadge('Baru'),
        FmsBadge('Lunas', tone: FmsTone.ok),
        FmsBadge('Menunggu', tone: FmsTone.warn),
        FmsBadge('Terlambat', tone: FmsTone.bad),
        FmsBadge('Layanan buka', tone: FmsTone.ok, live: true),
        FmsCount(12),
      ],
    ),
  ),
  Demo(
    'Tampilan data',
    'Avatar',
    'Foto, inisial, dan status',
    () => const Wrap(
      spacing: 14,
      children: [
        FmsAvatar(name: 'Rani Wijaya', size: 64, status: FmsPresence.on),
        FmsAvatar(name: 'Bagas Pratama', status: FmsPresence.away),
        FmsAvatar(name: 'Sinta Maharani', status: FmsPresence.off),
        FmsAvatar(name: 'Yoga Saputra', size: 34),
      ],
    ),
  ),
  Demo(
    'Tampilan data',
    'Kartu umum',
    'Judul, isi, dan aksi',
    () => FmsPanel(
      title: 'Penjualan hari ini',
      caption: 'Diperbarui 2 menit lalu',
      actions: [
        OutlinedButton(onPressed: () {}, child: const Text('Unduh')),
        FilledButton(onPressed: () {}, child: const Text('Lihat rincian')),
      ],
      child: const Text('41 pesanan, rata-rata Rp 44.900 per pesanan.'),
    ),
  ),
  Demo(
    'Tampilan data',
    'Daftar',
    'Ikon, dua baris, dan angka',
    () => FmsList(
      children: [
        FmsListTile(
          icon: Icons.local_cafe_outlined,
          title: 'Mug keramik',
          caption: 'Suvenir, tersedia 38',
          trailing: const Text('22.000'),
          onTap: () {},
        ),
        FmsListTile(
          icon: Icons.menu_book_rounded,
          title: 'Buku catatan',
          caption: 'Alat tulis, tersedia 9',
          trailing: const Text('18.000'),
          onTap: () {},
        ),
      ],
    ),
  ),
  Demo(
    'Tampilan data',
    'Deskripsi',
    'Label dan nilainya, bisa disalin',
    () => const FmsDescription(
      items: [
        FmsDetail('Nomor pesanan', 'TK-2026-1224-041', copy: true),
        FmsDetail('Pelanggan', 'Rani Wijaya'),
        FmsDetail('Waktu', '24 Desember 2026, 14.52'),
        FmsDetail('Pembayaran', 'QRIS, lunas'),
        FmsDetail('Alamat kirim', 'Jalan Daan Mogot 69, Tangerang', wide: true),
      ],
    ),
  ),
  Demo(
    'Tampilan data',
    'Kbd',
    'Tekan tombol aslinya',
    () => const Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        FmsKey('Ctrl', trigger: LogicalKeyboardKey.controlLeft),
        FmsKey('S', trigger: LogicalKeyboardKey.keyS),
      ],
    ),
  ),
  Demo(
    'Tampilan data',
    'Blok kode',
    'Nomor baris, diff, dan salin',
    () => const FmsCodeBlock(
      title: 'bayar.dart',
      code: '''
    // Kembalian tidak boleh minus.
    int kembalian(int total, int uang) {
    - return uang - total;
    + return (uang - total).clamp(0, uang);
    }''',
    ),
  ),
  Demo(
    'Tampilan data',
    'Feed aktivitas',
    'Siapa melakukan apa',
    () => const FmsFeed(
      title: 'Aktivitas',
      items: [
        FmsActivity(
          who: 'Rani Wijaya',
          text: 'menyetujui Penawaran laptop kantor',
          time: '14.41',
          kind: FmsActivityKind.ok,
        ),
        FmsActivity(
          who: 'Bagas Pratama',
          text: 'menambahkan komentar',
          quote: 'Harga pasang belum termasuk pajak.',
          time: '13.05',
        ),
      ],
    ),
  ),
  Demo(
    'Tampilan data',
    'Chat',
    'Kirim pesan, tunggu balasannya',
    () => FmsChat(
      title: 'Tim gudang',
      messages: const [
        FmsMessage('Order 104 minta dikirim hari ini.', name: 'Bagas', time: '14.40'),
        FmsMessage('Siap, sedang dibuat.', mine: true, time: '14.41'),
      ],
      typing: 'Sinta',
      onSend: (String text) {},
    ),
  ),
  Demo(
    'Tampilan data',
    'Tree view',
    'Buka map, atau pakai panah',
    () => FmsTreeView(
      selected: 'Desember.xlsx',
      onSelected: (String name) {},
      nodes: const [
        FmsBranch('Laporan', open: true, children: [
          FmsBranch('Desember.xlsx'),
          FmsBranch('November.xlsx'),
        ]),
        FmsBranch('Foto menu', children: [FmsBranch('Mug.jpg')]),
        FmsBranch('Catatan.txt'),
      ],
    ),
  ),
  Demo(
    'Tampilan data',
    'Data table',
    'Cari, filter, urutkan, pilih banyak',
    () => FmsDataTable(
      title: 'Pesanan',
      pageSize: 5,
      columns: const [
        FmsColumn('nomor', 'Nomor'),
        FmsColumn('nama', 'Pelanggan'),
        FmsColumn('status', 'Status', filter: true),
        FmsColumn('total', 'Total', numeric: true),
      ],
      rows: const [
        {'nomor': 'TK-041', 'nama': 'Rani Wijaya', 'status': 'Lunas', 'total': 86000},
        {'nomor': 'TK-040', 'nama': 'Bagas Pratama', 'status': 'Menunggu', 'total': 44000},
        {'nomor': 'TK-039', 'nama': 'Sinta Maharani', 'status': 'Lunas', 'total': 128500},
        {'nomor': 'TK-038', 'nama': 'Yoga Saputra', 'status': 'Batal', 'total': 22000},
        {'nomor': 'TK-037', 'nama': 'Dewi Lestari', 'status': 'Lunas', 'total': 61000},
        {'nomor': 'TK-036', 'nama': 'Arif Nugroho', 'status': 'Menunggu', 'total': 240000},
      ],
      tones: const {
        'Lunas': FmsTone.ok,
        'Menunggu': FmsTone.warn,
        'Batal': FmsTone.bad,
      },
      bulkActions: {'Cetak': (Set<Object?> ids) {}, 'Hapus': (Set<Object?> ids) {}},
    ),
  ),
  Demo(
    'Tampilan data',
    'Kanban',
    'Seret kartunya, atau tekan Spasi',
    () => FmsKanban<String>(
      columns: const [
        FmsKanbanColumn(id: 'baru', title: 'Baru', cards: ['Order 104', 'Order 107']),
        FmsKanbanColumn(id: 'dibuat', title: 'Dibuat', cards: ['Order 102'], max: 2),
        FmsKanbanColumn(id: 'siap', title: 'Siap', cards: []),
      ],
      cardBuilder: (BuildContext context, String card) => Text(card),
      onMoved: (String card, String column, int index) {},
    ),
  ),
  Demo(
    'Tampilan data',
    'Kalender acara',
    'Pilih tanggal untuk melihat acaranya',
    () => FmsEventCalendar(
      month: DateTime(2026, 12),
      events: [
        FmsEvent('Rapat mingguan', DateTime(2026, 12, 15), time: '09.00'),
        FmsEvent(
          'Stok opname',
          DateTime(2026, 12, 17),
          end: DateTime(2026, 12, 19),
          tone: FmsTone.warn,
        ),
        FmsEvent('Libur Natal', DateTime(2026, 12, 25), tone: FmsTone.ok),
      ],
      onDay: (DateTime day) {},
    ),
  ),
  Demo(
    'Tampilan data',
    'Grafik garis',
    'Geser untuk membaca angkanya',
    () => FmsLineChart(
      title: 'Omzet per bulan',
      labels: const ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun'],
      names: const ['2026', '2025'],
      values: const [31.2, 29.8, 34.6, 38.1, 36.4, 41.9],
      compare: const [28.4, 27.1, 30.2, 33.5, 34.1, 32.8],
      format: (double v) => 'Rp ${v.toStringAsFixed(1)} jt',
    ),
  ),
  Demo(
    'Tampilan data',
    'Grafik donat',
    'Tunjuk satu potongan',
    () => const FmsDonutChart(
      title: 'Cara bayar minggu ini',
      unit: 'pesanan',
      slices: [
        FmsSlice('QRIS', 148),
        FmsSlice('Tunai', 96),
        FmsSlice('Kartu debit', 41),
        FmsSlice('Lainnya', 15),
      ],
    ),
  ),
  Demo(
    'Tampilan data',
    'Daftar yang bisa diurutkan',
    'Tarik titik enamnya',
    () => FmsSortableList(
      items: const [
        FmsSortItem('paket', 'Paket hemat', note: '6 produk'),
        FmsSortItem('cetak', 'Cetak', note: '12 produk'),
        FmsSortItem('alat', 'Alat tulis', note: '9 produk'),
        FmsSortItem('pakaian', 'Pakaian', note: '14 produk'),
      ],
      onChanged: (List<String> order) {},
    ),
  ),
  Demo(
    'Tampilan data',
    'Bagan organisasi',
    'Tekan lingkaran di bawah nama',
    () => const FmsOrgChart(
      root: FmsPerson(
        'Dewi Lestari',
        'Pemilik',
        below: [
          FmsPerson(
            'Bagas Pratama',
            'Kepala produksi',
            below: [
              FmsPerson('Yoga Saputra', 'Staf produksi'),
              FmsPerson('Sinta Maharani', 'Staf produksi'),
            ],
          ),
          FmsPerson(
            'Rani Wijaya',
            'Kepala keuangan',
            below: [FmsPerson('Hadi Gunawan', 'Staf keuangan')],
          ),
        ],
      ),
    ),
  ),
  Demo(
    'Tampilan data',
    'Alur persetujuan',
    'Setujui atau tolak',
    () => FmsApprovalFlow(
      steps: const [
        FmsFlowStep(
          title: 'Pengaju',
          person: 'Rani Wijaya',
          note: '22 Des, 09.14',
          state: FmsFlowState.approved,
        ),
        FmsFlowStep(
          title: 'Kepala bidang',
          person: 'Sinta Maharani',
          note: 'Menunggu 2 hari',
          state: FmsFlowState.current,
          mine: true,
        ),
        FmsFlowStep(
          title: 'Sekretaris',
          person: 'Dewi Lestari',
          note: 'Belum sampai',
        ),
      ],
      onDecide: (int step, bool approved, String reason) {},
    ),
  ),
  Demo(
    'Tampilan data',
    'Perbandingan gambar',
    'Tarik garis di tengahnya',
    () => FmsCompare(
      before: Image.network(
        'https://picsum.photos/id/28/900/600?grayscale',
        fit: BoxFit.cover,
      ),
      after: Image.network(
        'https://picsum.photos/id/28/900/600',
        fit: BoxFit.cover,
      ),
    ),
  ),
  Demo(
    'Tampilan data',
    'Meter',
    'Klik untuk mengganti nilainya',
    () => const FmsGauge(
      title: 'Beban server',
      value: 68,
      unit: '%',
      zones: [50, 80],
      labels: ['Longgar', 'Ramai', 'Penuh'],
    ),
  ),
  Demo(
    'Tampilan data',
    'Kode QR',
    'Ganti isinya, kodenya ikut berubah',
    () => const FmsQrCode(text: 'https://contoh.id/pesanan/104'),
  ),
  Demo(
    'Layar',
    'Layar masuk',
    'Nomor HP, OTP, selesai',
    () => FmsLoginScreen(
      onSendCode: (String phone) async {},
      onVerify: (String code) async => code == '482913',
      onDone: () {},
    ),
    isScreen: true,
  ),
  Demo(
    'Layar',
    'Layar daftar akun',
    'Isi form, kartunya ikut terisi',
    () => FmsRegisterScreen(
      onRegister: (String name, String email, String password) async =>
          email == 'rani@contoh.id' ? 'Email ini sudah terdaftar.' : null,
      onResend: (String email) {},
      onSignIn: () {},
      onTerms: () {},
    ),
    isScreen: true,
  ),
  Demo(
    'Layar',
    'Layar lupa sandi',
    'Email, kode, kata sandi baru',
    () => FmsResetScreen(
      onSendCode: (String email) async {},
      onVerify: (String code) async => code == '482913',
      onSave: (String password) async => null,
      onDone: () {},
      onBack: () {},
    ),
    isScreen: true,
  ),
  Demo(
    'Layar',
    'Layar kasir',
    'Ketuk menu, lalu Bayar',
    () => FmsPosScreen(
      title: 'Order 104',
      cashier: 'Rani',
      items: const [
        FmsPosItem('Mug keramik', 22000),
        FmsPosItem('Pulpen gel', 15000),
        FmsPosItem('Buku catatan', 18000),
        FmsPosItem('Tas kanvas', 24000),
      ],
      onPaid: (int total, Map<FmsPosItem, int> cart) {},
    ),
    isScreen: true,
  ),
  Demo(
    'Layar',
    'Layar persetujuan',
    'Tanda tangani, lalu setujui',
    () => FmsApprovalScreen(
      title: 'Perjanjian sewa kios',
      body: 'Kios nomor 12 disewa selama 1 tahun mulai 1 Januari 2027.',
      signer: 'Rani Wijaya',
      onAnswer: (bool approved, List<List<Offset>> strokes) {},
    ),
    isScreen: true,
  ),
  Demo(
    'Layar',
    'Layar dashboard',
    'Pindah ke Minggu ini',
    () => const FmsDashboardScreen(
      title: 'Karya Utama',
      subtitle: 'Kamis, 24 Desember',
      ranges: [
        FmsDashRange(
          label: 'Hari ini',
          figures: [
            FmsDashFigure('Omzet', 1284000, 12, money: true),
            FmsDashFigure('Pesanan', 42, 6),
            FmsDashFigure('Rata-rata nota', 30571, 4, money: true),
            FmsDashFigure('Menit proses', 8, -11, lowIsGood: true),
          ],
          times: ['07.00', '09.00', '11.00', '13.00', '15.00', '17.00'],
          now: [42000, 61000, 196000, 312000, 97000, 48000],
          before: [38000, 66000, 150000, 262000, 110000, 36000],
          top: {'Kartu nama': 17, 'Stiker label': 11, 'Brosur': 9},
        ),
        FmsDashRange(
          label: 'Minggu ini',
          figures: [
            FmsDashFigure('Omzet', 9640000, 7, money: true),
            FmsDashFigure('Pesanan', 318, 5),
            FmsDashFigure('Rata-rata nota', 30314, 2, money: true),
            FmsDashFigure('Menit proses', 9, 3, lowIsGood: true),
          ],
          times: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
          now: [1180000, 1024000, 1296000, 1284000, 1610000, 1870000, 1376000],
          before: [1090000, 1130000, 1160000, 1210000, 1420000, 1690000, 1310000],
          top: {'Kartu nama': 121, 'Amplop': 104, 'Stiker label': 73},
        ),
      ],
      alerts: {
        'Stok brosur habis': 'Sejak 12.40, masih ada di 3 pesanan',
        'Order 109 menunggu 14 menit': 'Biasanya selesai dalam 8 menit',
      },
    ),
    isScreen: true,
  ),
  Demo(
    'Layar',
    'Layar daftar data',
    'Pilih satu nama',
    () => FmsListScreen(
      title: 'Pelanggan',
      groups: const ['Rutin', 'Baru'],
      onAdd: () {},
      onChat: (FmsCustomer person) {},
      people: const [
        FmsCustomer(
          name: 'Rani Wijaya',
          phone: '0812 5550 1234',
          group: 'Rutin',
          last: 'Hari ini',
          facts: {'Datang': '28 kali', 'Total': 'Rp 1.640.000'},
          orders: {'24 Des': 'Rp 84.000', '21 Des': 'Rp 62.000'},
        ),
        FmsCustomer(
          name: 'Bagas Pratama',
          phone: '0811 5550 3456',
          group: 'Rutin',
          last: 'Kemarin',
          facts: {'Datang': '17 kali', 'Total': 'Rp 912.000'},
          orders: {'23 Des': 'Rp 58.000'},
        ),
        FmsCustomer(
          name: 'Sinta Maharani',
          phone: '0878 5550 2211',
          group: 'Baru',
          last: '22 Des',
          facts: {'Datang': '1 kali', 'Total': 'Rp 46.000'},
          orders: {'22 Des': 'Rp 46.000'},
        ),
      ],
    ),
    isScreen: true,
  ),
  Demo(
    'Layar',
    'Layar form',
    'Isi namanya, lihat kartunya',
    () => FmsFormScreen(
      title: 'Tambah produk',
      message: 'Langsung tampil di katalog setelah disimpan.',
      kinds: const ['Cetak', 'Alat tulis', 'Pakaian', 'Jasa'],
      onSave: (FmsProductDraft menu) async {},
    ),
    isScreen: true,
  ),
  Demo(
    'Layar',
    'Layar pengaturan',
    'Matikan Terima pesanan online',
    () => FmsSettingsScreen(
      title: 'Pengaturan',
      deleteWord: 'Karya Utama',
      onDelete: () {},
      onChanged: (String name, Object value) async => true,
      groups: const [
        FmsSettingGroup('Pesanan', [
          FmsSetting.choice(
            'batas',
            'Batas waktu proses',
            choices: ['10 menit', '15 menit', '20 menit'],
            value: '15 menit',
            note: 'Lewat dari ini, pesanannya ditandai',
          ),
          FmsSetting.toggle(
            'meja',
            'Terima pesanan online',
            value: true,
            note: 'Pelanggan memesan lewat tautan toko',
          ),
          FmsSetting.toggle('setuju', 'Admin menyetujui dulu', needs: 'meja'),
        ]),
        FmsSettingGroup('Pemberitahuan', [
          FmsSetting.toggle('bunyi', 'Bunyi pesanan baru', value: true),
          FmsSetting.level('keras', 'Keras bunyi', value: 7, needs: 'bunyi'),
        ]),
      ],
    ),
    isScreen: true,
  ),
  Demo(
    'Layar',
    'Layar faktur',
    'Tekan Tandai lunas',
    () => FmsInvoiceScreen(
      from: const ['Karya Utama', 'Jl. Melati 12, Tangerang'],
      to: const ['PT Sinar Abadi', 'Bagian umum, Rani Wijaya'],
      number: 'INV-1042',
      date: '24 Desember 2026',
      due: '7 Januari 2027',
      tax: 10,
      lines: const [
        FmsBillLine('Kaos seragam', 40, 32000),
        FmsBillLine('Amplop', 40, 8000),
        FmsBillLine('Ongkos kirim', 1, 150000),
      ],
      onPaid: (bool paid) {},
    ),
    isScreen: true,
  ),
  Demo(
    'Layar',
    'Layar profil',
    'Gulir, lalu tekan Sedang bertugas',
    () => FmsProfileScreen(
      name: 'Rani Wijaya',
      role: 'Manajer proyek di Karya Utama',
      stats: const {'pesanan bulan ini': '412', 'jam kerja': '138', 'nilai pelanggan': '4,8'},
      activity: const {
        'Hari ini': [
          FmsProfileEvent('Menyetujui anggaran', '10.42', 'Rp 8.400.000, untuk pelatihan'),
          FmsProfileEvent('Mengirim laporan mingguan', '07.55', 'Delapan halaman, sudah ditandatangani'),
        ],
        'Kemarin': [
          FmsProfileEvent('Menerima proyek baru', '16.20', 'PT Sinar Abadi, 40 kotak'),
          FmsProfileEvent('Menutup laporan bulanan', '15.05', 'Angkanya cocok dengan catatan'),
        ],
      },
      info: const {
        'WhatsApp': '0812 5550 1234',
        'Email': 'rani@toko.id',
        'Jadwal': 'Senin–Jumat, 08.00–15.00',
        'Bergabung': 'Maret 2024',
      },
      onPhoto: () {},
      onSave: (String name, String role) async {},
    ),
    isScreen: true,
  ),
  Demo(
    'Layar',
    'Layar daftar harga',
    'Tekan tombol tambah',
    () => FmsPriceListScreen(
      title: 'Daftar harga',
      groups: const [
        FmsPriceGroup('Cetak', [
          FmsPriceItem('Kartu nama', 25000, note: 'Isi 100 lembar, dua sisi'),
          FmsPriceItem('Stiker label', 23000, note: 'Tahan air, potong bebas'),
          FmsPriceItem('Brosur lipat', 38000, note: 'Lipat tiga, kertas tebal'),
          FmsPriceItem('Kaos polos', 45000, note: 'Katun, semua ukuran', soldOut: true),
        ]),
        FmsPriceGroup('Alat tulis', [
          FmsPriceItem('Amplop', 8000, note: 'Isi 20, dengan logo'),
          FmsPriceItem('Pulpen gel', 12000, note: 'Empat warna, isi 10'),
          FmsPriceItem('Buku saku', 10000, note: '80 halaman bergaris'),
        ]),
        FmsPriceGroup('Jasa', [
          FmsPriceItem('Jilid buku', 15000, note: 'Selesai di hari yang sama'),
          FmsPriceItem('Laminasi', 14000, note: 'Ukuran A4, per lembar'),
        ]),
      ],
      onOrder: (Map<FmsPriceItem, int> order) async {},
    ),
    isScreen: true,
  ),
  Demo(
    'Navigasi',
    'Command palette',
    'Tekan Ctrl K, ketik "lpb"',
    () => FmsCommandButton(
      label: 'Cari menu atau perintah',
      commands: [
        FmsCommand(
          'Pesanan hari ini',
          group: 'Buka',
          words: 'order transaksi',
          onRun: () {},
        ),
        FmsCommand('Laporan bulanan', group: 'Buka', onRun: () {}),
        FmsCommand(
          'Buat pesanan baru',
          group: 'Lakukan',
          shortcut: 'N',
          onRun: () {},
        ),
        FmsCommand('Tutup buku', group: 'Lakukan', onRun: () {}),
      ],
    ),
  ),
  Demo(
    'Tata letak',
    'Grid',
    'Geser ukuran kotaknya',
    () => FmsGrid(
      children: [
        for (int i = 1; i <= 10; i++)
          Card(
            margin: EdgeInsets.zero,
            child: Center(child: Text('Meja $i')),
          ),
      ],
    ),
  ),
  Demo(
    'Tata letak',
    'Divider',
    'Lewatkan kursor di garisnya',
    () => const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Bayar di kasir dengan tunai atau kartu.'),
        FmsDivider(label: 'atau'),
        Text('Pindai QRIS di meja.'),
        FmsDivider(),
        Text('Layanan buka sampai pukul 22.00.'),
      ],
    ),
  ),
  Demo(
    'Tata letak',
    'Panel geser',
    'Tarik pembatasnya sampai habis',
    () => const SizedBox(
      height: 260,
      child: FmsPanes(
        initial: 0.4,
        first: Text('Pesanan 1042\nPesanan 1041\nPesanan 1040'),
        second: Text('2 kartu nama, satu tanpa logo. 1 amplop.'),
      ),
    ),
  ),
  Demo(
    'Tata letak',
    'Header halaman',
    'Sempitkan, lalu buka titik tiga',
    () => FmsPageHeader(
      title: 'Pesanan 1042',
      tag: 'Dibayar',
      note: 'Rani Wijaya, Tangerang, 12 menit lalu',
      back: 'Semua pesanan',
      onBack: () {},
      actions: [
        FmsHeaderAction('Cetak bon', () {}),
        FmsHeaderAction('Bagi tagihan', () {}),
        FmsHeaderAction('Pindah meja', () {}),
      ],
      main: FmsHeaderAction('Selesaikan', () {}),
    ),
  ),
  Demo(
    'Tata letak',
    'Kerangka aplikasi',
    'Tarik tepinya sampai selebar HP',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) => SizedBox(
        height: 380,
        child: FmsShell(
          title: 'Karya Utama',
          items: const [
            FmsShellItem(Icons.bar_chart_rounded, 'Ringkasan'),
            FmsShellItem(Icons.receipt_long_outlined, 'Pesanan'),
            FmsShellItem(Icons.restaurant_rounded, 'Menu'),
            FmsShellItem(Icons.trending_up_rounded, 'Laporan'),
          ],
          selected: _demoShell,
          onSelect: (int i) => setState(() => _demoShell = i),
          body: const Text('42 pesanan sejak pukul 07.00.'),
        ),
      ),
    ),
  ),
  Demo(
    'Tata letak',
    'Kolom samping',
    'Sembunyikan saringannya',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) => FmsSidebarLayout(
        visible: _demoFilter,
        side: const Text('Barang\nJasa\nDigital'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton(
              onPressed: () => setState(() => _demoFilter = !_demoFilter),
              child: Text(_demoFilter ? 'Sembunyikan saringan' : 'Tampilkan saringan'),
            ),
            const Text('Kartu nama, stiker label, brosur lipat'),
          ],
        ),
      ),
    ),
  ),
  Demo(
    'Tata letak',
    'Dua kolom',
    'Lewatkan kursor di bonnya',
    () => FmsDuo(
      first: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tim tahu duluan'),
          Text('Pesanan pelanggan muncul di layar tim saat itu juga.'),
        ],
      ),
      second: Container(
        height: 160,
        color: Colors.amber,
        alignment: Alignment.center,
        child: const Text('Gambar'),
      ),
    ),
  ),
  Demo(
    'Tata letak',
    'Tengah layar',
    'Ketik nomor mejanya',
    () => SizedBox(
      height: 360,
      child: FmsCenter(
        header: const Text('Karya Utama'),
        footer: const Text('Panggil pelayan kalau nomornya hilang.'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            const Text('Meja berapa?'),
            const TextField(
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
            ),
            FilledButton(onPressed: () {}, child: const Text('Lihat menu')),
          ],
        ),
      ),
    ),
  ),
  Demo(
    'Tata letak',
    'Bento',
    'Klik kotak mana saja',
    () => const FmsBento(
      selected: 0,
      tiles: [
        FmsBentoTile(
          title: 'Omzet hari ini',
          value: 'Rp 1.284.000',
          note: 'Paling ramai pukul 12.00.',
          tone: FmsBentoTone.brand,
        ),
        FmsBentoTile(
          title: 'Diproses',
          value: '5',
          note: 'Paling lama order 109, 14 menit.',
        ),
        FmsBentoTile(
          title: 'Selesai',
          value: '38',
          note: 'Naik 6 dibanding kemarin.',
        ),
        FmsBentoTile(
          title: 'Menu terlaris',
          value: 'Kartu nama',
          note: '17 terjual, disusul stiker label 11.',
          wide: true,
          tone: FmsBentoTone.ink,
        ),
      ],
    ),
  ),
  Demo(
    'Tata letak',
    'Masonry',
    'Tekan Baca semua',
    () => const FmsMasonry(
      min: 150,
      children: [
        Card(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Text('Pesanan sampai sehari lebih cepat.'),
          ),
        ),
        Card(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Text('Hasilnya rapi.'),
          ),
        ),
        Card(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Text('Kuahnya tidak tumpah sama sekali. Kerupuknya dibungkus sendiri.'),
          ),
        ),
      ],
    ),
  ),
  Demo(
    'Tata letak',
    'Baris geser',
    'Tarik kartunya, lalu lempar',
    () => FmsRail(
      title: 'Paling laku minggu ini',
      children: [
        for (final String name in const [
          'Kartu nama',
          'Amplop',
          'Brosur',
          'Stiker label',
          'Kaos polos',
        ])
          Card(
            margin: EdgeInsets.zero,
            child: Center(child: Text(name)),
          ),
      ],
    ),
  ),
  Demo(
    'Tata letak',
    'Hero',
    'Ketuk menunya',
    () => FmsHero(
      title: 'Antrean selesai sebelum esnya cair',
      message: 'Kelola usaha dari satu layar.',
      primary: 'Coba 14 hari',
      onPrimary: () {},
      secondary: 'Lihat harga',
      onSecondary: () {},
      items: const [
        FmsHeroItem('Kartu nama', 24000),
        FmsHeroItem('Amplop', 8000),
        FmsHeroItem('Jilid buku', 15000),
        FmsHeroItem('Pulpen gel', 12000),
      ],
    ),
  ),
  Demo(
    'Tata letak',
    'Kartu harga',
    'Pilih Tahunan',
    () => FmsPricing(
      onPick: (FmsPlan plan, bool yearly) {},
      plans: const [
        FmsPlan(
          name: 'Dasar',
          note: 'Satu pengguna, satu perangkat.',
          month: 0,
          year: 0,
          features: ['200 pesanan per bulan', 'Bon lewat WhatsApp'],
          action: 'Mulai gratis',
        ),
        FmsPlan(
          name: 'Bisnis',
          note: 'Untuk tim yang mulai besar.',
          month: 99000,
          year: 82500,
          features: ['Pesanan tanpa batas', 'Laporan otomatis', 'Stok bahan'],
          action: 'Coba 14 hari',
          best: true,
        ),
      ],
    ),
  ),
  Demo(
    'Tata letak',
    'Bingkai perangkat',
    'Tekan yang di belakang',
    () => const FmsDevicePair(
      back: FmsDevice(
        kind: FmsDeviceKind.browser,
        url: 'contoh.id/admin',
        child: Center(child: Text('Omzet Rp 1.284.000')),
      ),
      front: FmsDevice(
        kind: FmsDeviceKind.phone,
        child: Center(child: Text('8 menit lagi')),
      ),
    ),
  ),
];
