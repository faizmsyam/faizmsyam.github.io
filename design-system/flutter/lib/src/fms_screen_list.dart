import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu baris di [FmsListScreen].
@immutable
class FmsCustomer {
  const FmsCustomer({
    required this.name,
    required this.phone,
    this.group = '',
    this.last = '',
    this.facts = const {},
    this.orders = const {},
  });

  final String name;
  final String phone;
  final String group;

  /// Kapan terakhir datang, di kanan barisnya.
  final String last;

  /// Angka singkat di rincian.
  final Map<String, String> facts;

  /// Tanggal dan jumlah pesanan terakhir.
  final Map<String, String> orders;
}

/// Daftar dengan pencarian, saringan, dan rincian.
///
/// Mulai 660 px rinciannya di samping daftar. Di bawah itu menggeser
/// menutupinya.
class FmsListScreen extends StatefulWidget {
  const FmsListScreen({
    super.key,
    required this.title,
    required this.people,
    this.groups = const [],
    this.onAdd,
    this.onChat,
  });

  final String title;
  final List<FmsCustomer> people;

  /// Nama kelompok untuk saringan.
  final List<String> groups;
  final VoidCallback? onAdd;
  final ValueChanged<FmsCustomer>? onChat;

  @override
  State<FmsListScreen> createState() => _FmsListScreenState();
}

class _FmsListScreenState extends State<FmsListScreen> {
  final TextEditingController _find = TextEditingController();
  String _group = '';
  bool _open = false;
  late FmsCustomer? _chosen = widget.people.firstOrNull;

  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return ColoredBox(
      color: c.surface,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final Widget list = _list(context);
            if (box.maxWidth >= 660) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(color: c.outlineVariant),
                        ),
                      ),
                      child: list,
                    ),
                  ),
                  Expanded(flex: 3, child: _page(context, wide: true)),
                ],
              );
            }
            return PopScope(
              canPop: !_open,
              onPopInvokedWithResult: (bool did, Object? _) {
                if (!did) setState(() => _open = false);
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ExcludeFocus(excluding: _open, child: list),
                  // The person slides over the list.
                  AnimatedSlide(
                    duration: fms.time(300),
                    curve: Curves.easeOutCubic,
                    offset: Offset(_open ? 0 : 1, 0),
                    child: ExcludeFocus(
                      excluding: !_open,
                      child: ExcludeSemantics(
                        excluding: !_open,
                        child: _page(context, wide: false),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _face(BuildContext context, FmsCustomer p, double size) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final int n = fms.corporate ? 2 : p.name.length % 3;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: [c.primary, c.onSurface, c.primaryContainer][n],
        borderRadius: BorderRadius.circular(fms.radius * 0.9),
      ),
      child: ExcludeSemantics(
        child: Text(
          p.name.split(' ').map((String w) => w[0]).take(2).join(),
          style: TextStyle(
            color: [c.onPrimary, c.surface, c.onPrimaryContainer][n],
            fontSize: size * 0.36,
            fontWeight: fms.bold,
          ),
        ),
      ),
    );
  }

  Widget _list(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final String q = _find.text.trim().toLowerCase();
    final String digits = q.replaceAll(RegExp(r'\D'), '');
    final List<FmsCustomer> hits = [
      for (final FmsCustomer p in widget.people)
        if ((_group.isEmpty || p.group == _group) &&
            (q.isEmpty ||
                p.name.toLowerCase().contains(q) ||
                (digits.isNotEmpty &&
                    p.phone.replaceAll(RegExp(r'\D'), '').contains(digits))))
          p,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      color: c.onSurface,
                      fontSize: fms.text * fms.by(1.55, 1.3),
                      letterSpacing: -0.4,
                      fontWeight: fms.by(fms.heavy, fms.semi),
                    ),
                  ),
                ),
              ),
              if (widget.onAdd != null)
                FilledButton(
                  onPressed: widget.onAdd,
                  child: Text(fms.say('Tambah', 'Add')),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FmsFindField(
            controller: _find,
            hint: fms.say('Cari nama atau nomor', 'Find a name or number'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Row(
            spacing: 6,
            children: [
              for (final String g in ['', ...widget.groups])
                Semantics(
                  selected: g == _group,
                  child: Material(
                    color: g == _group
                        ? fms.by(c.onSurface, c.primaryContainer)
                        : fms.by(c.surfaceContainerHighest, c.surface),
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(fms.buttonRadius),
                      side: fms.corporate
                          ? BorderSide(
                              color: g == _group
                                  ? c.onPrimaryContainer
                                  : c.outlineVariant,
                            )
                          : BorderSide.none,
                    ),
                    child: InkWell(
                      onTap: () => setState(() => _group = g),
                      child: Container(
                        height: fms.chipHeight - fms.by(6, 0),
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        child: Center(
                          child: Text(
                            g.isEmpty ? fms.say('Semua', 'All') : g,
                            style: TextStyle(
                              color: g == _group
                                  ? fms.by(c.surface, c.onPrimaryContainer)
                                  : c.onSurface,
                              fontSize: fms.text - fms.by(1, 2),
                              fontWeight: fms.semi,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: hits.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    q.isEmpty
                        ? fms.say(
                            'Belum ada di kelompok ini.',
                            'Nobody in this group yet.',
                          )
                        : fms.say(
                            'Tidak ada pelanggan bernama "${_find.text.trim()}".',
                            'No customer matches "${_find.text.trim()}".',
                          ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: fms.text,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                  children: [
                    for (final FmsCustomer p in hits) _row(context, p),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, FmsCustomer p) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextStyle soft = TextStyle(
      color: c.onSurfaceVariant,
      fontSize: fms.text - 2,
      height: 1.5,
    );
    return Semantics(
      selected: p == _chosen,
      child: Material(
        color: p == _chosen ? c.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(fms.buttonRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() {
            _chosen = p;
            _open = true;
          }),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              spacing: 12,
              children: [
                _face(context, p, fms.by(44, 36)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: fms.by(fms.text, fms.text - 1),
                          fontWeight: fms.bold,
                        ),
                      ),
                      Text(p.phone, style: soft),
                    ],
                  ),
                ),
                Text(p.last, style: soft),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, {required bool wide}) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsCustomer? p = _chosen;
    if (p == null) return ColoredBox(color: c.surface);
    final TextStyle body = TextStyle(
      color: c.onSurface,
      fontSize: fms.by(fms.text, fms.text - 1),
    );
    return ColoredBox(
      color: c.surface,
      child: ListView(
        padding: EdgeInsets.all(wide ? 28 : 16),
        children: [
          if (!wide)
            Align(
              alignment: Alignment.centerLeft,
              child: FmsTextTap(
                fms.say('Kembali ke daftar', 'Back to the list'),
                onTap: () => setState(() => _open = false),
              ),
            ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: _face(context, p, fms.by(72, 56)),
          ),
          const SizedBox(height: 12),
          Text(
            p.name,
            style: TextStyle(
              color: c.onSurface,
              fontSize: fms.text * fms.by(1.45, 1.25),
              fontWeight: fms.by(fms.heavy, fms.semi),
            ),
          ),
          Text(p.phone, style: body.copyWith(color: c.onSurfaceVariant)),
          const SizedBox(height: 16),
          Row(
            spacing: 8,
            children: [
              for (final MapEntry<String, String> f in p.facts.entries)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: fms.by(c.surfaceContainerHighest, c.surface),
                      borderRadius: BorderRadius.circular(fms.radius),
                      border: fms.corporate
                          ? Border.all(color: c.outlineVariant)
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          f.key,
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: fms.text - 3,
                          ),
                        ),
                        Text(
                          f.value,
                          style: body.copyWith(fontWeight: fms.bold),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            fms.say('Pesanan terakhir', 'Latest orders'),
            style: body.copyWith(fontWeight: fms.bold),
          ),
          for (final MapEntry<String, String> o in p.orders.entries)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: c.outlineVariant)),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(o.key, style: body)),
                  Text(o.value, style: body.copyWith(fontWeight: fms.semi)),
                ],
              ),
            ),
          if (widget.onChat != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  onPressed: () => widget.onChat!(p),
                  child: Text(fms.say('Kirim WhatsApp', 'Send WhatsApp')),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
