// FMS Design System | MIT License | (c) 2026 FMS Projects
import 'package:material_ui/material_ui.dart';
import 'package:fms_ui/fms_ui.dart';

void main() => runApp(const CatalogApp());

/// Every widget of the design system on one screen.
class CatalogApp extends StatefulWidget {
  const CatalogApp({super.key});

  @override
  State<CatalogApp> createState() => _CatalogAppState();
}

class _CatalogAppState extends State<CatalogApp> {
  bool _dark = false;
  bool _corporate = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FMS Design System',
      debugShowCheckedModeBanner: false,
      theme: _corporate ? FmsTheme.corporate() : FmsTheme.light(),
      darkTheme: _corporate
          ? FmsTheme.corporate(Brightness.dark)
          : FmsTheme.dark(),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: CatalogPage(
        onToggleDark: () => setState(() => _dark = !_dark),
        onToggleStyle: () => setState(() => _corporate = !_corporate),
      ),
    );
  }
}

class CatalogPage extends StatefulWidget {
  const CatalogPage({
    super.key,
    required this.onToggleDark,
    required this.onToggleStyle,
  });

  final VoidCallback onToggleDark;
  final VoidCallback onToggleStyle;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String _group = _groups.first;

  void _pick(String group, BuildContext tab) {
    setState(() => _group = group);
    Scrollable.ensureVisible(
      tab,
      alignment: 0.5,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsTokens fms = FmsTokens.of(context);
    final Color bar = fms.by(c.primary, c.surface);
    final Color ink = fms.by(c.onPrimary, c.onSurface);
    final List<Demo> shown = [
      for (final Demo demo in demos)
        if (demo.group == _group) demo,
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: bar,
        foregroundColor: ink,
        title: Text(
          'FMS Design System',
          style: TextStyle(fontWeight: fms.heavy),
        ),
        actions: [
          TextButton(
            onPressed: widget.onToggleStyle,
            style: TextButton.styleFrom(foregroundColor: ink),
            child: Text(fms.corporate ? 'Corporate' : 'Global'),
          ),
          IconButton(
            tooltip: 'Ganti terang atau gelap',
            onPressed: widget.onToggleDark,
            icon: const Icon(Icons.contrast_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Material(
            color: bar,
            child: SizedBox(
              height: 60,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                itemCount: _groups.length,
                separatorBuilder: (BuildContext context, int i) =>
                    const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int i) {
                  final bool on = _groups[i] == _group;
                  return Builder(
                    builder: (BuildContext tab) => TextButton(
                      onPressed: () => _pick(_groups[i], tab),
                      style: TextButton.styleFrom(
                        backgroundColor: on
                            ? fms.by(c.onPrimary, c.primaryContainer)
                            : Colors.transparent,
                        foregroundColor: on
                            ? fms.by(c.primary, c.onPrimaryContainer)
                            : ink,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(fms.radius),
                        ),
                      ),
                      child: Text(_groups[i]),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              key: PageStorageKey<String>(_group),
              padding: EdgeInsets.fromLTRB(
                20,
                24,
                20,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: shown.length,
              separatorBuilder: (BuildContext context, int i) =>
                  const Divider(height: 56),
              itemBuilder: (BuildContext context, int i) =>
                  _DemoTile(demo: shown[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoTile extends StatelessWidget {
  const _DemoTile({required this.demo});

  final Demo demo;

  void _openScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => Scaffold(body: demo.build()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          demo.name,
          style: TextStyle(
            color: c.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(demo.hint, style: TextStyle(color: c.onSurfaceVariant)),
        const SizedBox(height: 20),
        if (demo.isScreen)
          FmsButton(
            label: 'Buka layar penuh',
            onPressed: () => _openScreen(context),
          )
        else
          Center(child: demo.build()),
      ],
    );
  }
}

class Demo {
  const Demo(
    this.group,
    this.name,
    this.hint,
    this.build, {
    this.isScreen = false,
  });

  final String group;
  final String name;
  final String hint;
  final Widget Function() build;
  final bool isScreen;
}

const List<String> _groups = [
  'Aksi',
  'Form',
  'Navigasi',
  'Umpan balik',
  'Tampilan data',
  'Layar',
];

/// State of the examples. Lives outside the list, so it survives scrolling.
int _demoSegment = 0;
bool _demoSwitch = true;
int _demoPlan = 1;
double _demoSlide = 12;
String _demoPay = 'QRIS';
Set<String> _demoChips = {'Kopi', 'Dingin'};
int _demoNav = 0;
int _demoStep = 1;
int _demoPage = 3;
int _demoSide = 0;
int _demoBell = 2;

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
    () => FmsHoldConfirm(label: 'Tahan untuk hapus', onConfirmed: () {}),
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
    () => FmsPasswordField(label: 'Kata sandi baru', onChanged: (String v) {}),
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
      builder: (BuildContext context, StateSetter setState) => FmsSwitch(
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
      title: 'Tutup kasir',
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
      builder: (BuildContext context, StateSetter setState) => FmsRadioCards(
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
      builder: (BuildContext context, StateSetter setState) => FmsSlider(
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
      builder: (BuildContext context, StateSetter setState) => FmsDropdown(
        label: 'Metode bayar',
        items: const ['QRIS', 'Tunai', 'Kartu debit', 'Transfer bank'],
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
      builder: (BuildContext context, StateSetter setState) => FmsFilterChips(
        items: const ['Kopi', 'Teh', 'Tanpa gula', 'Dingin', 'Roti', 'Promo'],
        selected: _demoChips,
        onChanged: (Set<String> v) => setState(() => _demoChips = v),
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
        'Kopi susu gula aren',
        'Kopi tubruk',
        'Teh tarik',
        'Roti bakar cokelat',
        'Pisang goreng keju',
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
        FmsUploadItem(name: 'bukti-transfer.jpg', size: '840 KB', progress: 1),
        FmsUploadItem(name: 'kontrak-sewa.pdf', size: '1,2 MB', progress: 0.6),
      ],
      onPick: () {},
      onRemove: (int i) {},
    ),
  ),
  Demo(
    'Navigasi',
    'Tabs',
    'Garis meregang, isi ikut arah',
    () => const FmsTabs(
      tabs: [
        FmsTab('Diproses', badge: '8', child: Text('8 pesanan sedang dikemas')),
        FmsTab('Dikirim', badge: '3', child: Text('3 pesanan di perjalanan')),
        FmsTab('Selesai', child: Text('41 pesanan selesai bulan ini')),
      ],
    ),
  ),
  Demo(
    'Navigasi',
    'Navigasi bawah',
    'Menu aktif melebar',
    () => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) => FmsBottomNav(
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
      builder: (BuildContext context, StateSetter setState) => GestureDetector(
        onTap: () => setState(() => _demoStep = (_demoStep + 1) % 4),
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
      builder: (BuildContext context, StateSetter setState) => FmsPagination(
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
      builder: (BuildContext context, StateSetter setState) => FmsSidebar(
        items: const [
          FmsSideItem(Icons.home_outlined, 'Ringkasan'),
          FmsSideItem(Icons.description_outlined, 'Dokumen', badge: '12'),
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
          IconButton(onPressed: () {}, icon: const Icon(Icons.tune_rounded)),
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
            FmsSheetAction(Icons.mail_outline_rounded, 'Kirim ke email'),
            FmsSheetAction(Icons.smartphone_rounded, 'Kirim ke nomor HP'),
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
        onRefresh: () => Future<void>.delayed(const Duration(seconds: 1)),
        child: ListView(
          children: const [
            ListTile(title: Text('Kopi tubruk')),
            ListTile(title: Text('Teh tarik')),
            ListTile(title: Text('Roti bakar cokelat')),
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
    'Tampilan data',
    'Kartu produk',
    'Miring mengikuti kursor',
    () => FmsProductCard(
      title: 'Kopi susu gula aren',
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
          FmsCell('Warung Bu Tini'),
          FmsCell('1.875.000', sort: 1875000),
        ],
        [
          FmsCell('INV-1041'),
          FmsCell('Kedai Tepi Kali'),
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
        FmsSwipeItem('Penawaran mesin kasir', 'Dewi Lestari, 08.40'),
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
        FmsSlide('Kopi kedua gratis', 'Setiap Senin, sampai pukul 11.00'),
        FmsSlide('Ongkir Rp 0', 'Belanja minimal Rp 75.000'),
        FmsSlide('Bawa gelas sendiri', 'Potongan Rp 3.000 per gelas'),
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
        FmsStackItem('Cuti tahunan', 'Sinta Maharani', '28 sampai 31 Desember'),
        FmsStackItem('Lembur', 'Yoga Saputra', 'Sabtu 26 Desember, 5 jam'),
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
      store: 'Kedai Tepi Kali',
      date: '23 Desember 2026, 14.52',
      lines: const [
        FmsReceiptLine('2 Kopi susu gula aren', '44.000'),
        FmsReceiptLine('1 Roti bakar cokelat', '18.000'),
        FmsReceiptLine('1 Pisang goreng keju', '24.000'),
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
    'Layar kasir',
    'Ketuk menu, lalu Bayar',
    () => FmsPosScreen(
      title: 'Meja 4',
      cashier: 'Rani',
      items: const [
        FmsPosItem('Kopi susu gula aren', 22000),
        FmsPosItem('Kopi tubruk', 15000),
        FmsPosItem('Roti bakar cokelat', 18000),
        FmsPosItem('Pisang goreng keju', 24000),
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
];
