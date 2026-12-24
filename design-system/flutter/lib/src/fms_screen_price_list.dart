import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu menu atau jasa di [FmsPriceListScreen].
@immutable
class FmsPriceItem {
  const FmsPriceItem(this.name, this.price, {this.note, this.soldOut = false});

  final String name;
  final int price;
  final String? note;

  /// Habis: tercoret dan tidak bisa ditambah.
  final bool soldOut;
}

/// Kelompok produk, dengan satu tombol di bar atas.
@immutable
class FmsPriceGroup {
  const FmsPriceGroup(this.name, this.items);

  final String name;
  final List<FmsPriceItem> items;
}

/// Daftar harga yang bisa langsung dipesan.
///
/// Pesanannya jadi bar di bawah untuk HP, dan kolom di samping mulai 760 px.
class FmsPriceListScreen extends StatefulWidget {
  const FmsPriceListScreen({
    super.key,
    required this.title,
    required this.groups,
    this.onOrder,
  });

  final String title;
  final List<FmsPriceGroup> groups;

  /// Kalau future-nya gagal, pesanannya tidak dikosongkan.
  final Future<void> Function(Map<FmsPriceItem, int> order)? onOrder;

  @override
  State<FmsPriceListScreen> createState() => _FmsPriceListScreenState();
}

class _FmsPriceListScreenState extends State<FmsPriceListScreen> {
  static const double _barHeight = 56;

  final TextEditingController _find = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final GlobalKey _stage = GlobalKey();
  final GlobalKey _view = GlobalKey();
  final GlobalKey _cartKey = GlobalKey();
  late List<GlobalKey> _groupKeys = _makeKeys();
  final Map<FmsPriceItem, int> _cart = {};
  final Map<int, (Offset, Offset)> _drops = {};
  int _dropId = 0;
  int _now = 0;
  int? _told;
  bool _open = false;
  bool _busy = false;
  bool? _sent;
  Timer? _hide;

  List<GlobalKey> _makeKeys() => [
    for (int i = 0; i < widget.groups.length; i++) GlobalKey(),
  ];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_mark);
  }

  @override
  void didUpdateWidget(FmsPriceListScreen old) {
    super.didUpdateWidget(old);
    if (old.groups.length != widget.groups.length) {
      _groupKeys = _makeKeys();
      _now = 0;
      _told = null;
    }
    // The kitchen ran out of something that was already picked.
    final Set<FmsPriceItem> left = {
      for (final FmsPriceGroup g in widget.groups)
        ...g.items.where((FmsPriceItem i) => !i.soldOut),
    };
    _cart.removeWhere((FmsPriceItem item, int _) => !left.contains(item));
  }

  @override
  void dispose() {
    _hide?.cancel();
    _find.dispose();
    _scroll.dispose();
    super.dispose();
  }

  int get _count => _cart.values.fold(0, (int a, int b) => a + b);
  int get _total => _cart.entries.fold(
    0,
    (int s, MapEntry<FmsPriceItem, int> e) => s + e.key.price * e.value,
  );

  bool _hit(FmsPriceItem item) {
    final String q = _find.text.trim().toLowerCase();
    return '${item.name} ${item.note ?? ''}'.toLowerCase().contains(q);
  }

  /// Which group is under the bar right now.
  void _mark() {
    if (_told != null) return;
    final RenderObject? view = _view.currentContext?.findRenderObject();
    int now = 0;
    for (final (int i, GlobalKey key) in _groupKeys.indexed) {
      final RenderObject? box = key.currentContext?.findRenderObject();
      if (box is! RenderBox || view == null || box.size.isEmpty) continue;
      final double top = box.localToGlobal(Offset.zero, ancestor: view).dy;
      if (top <= _barHeight + 24) now = i;
    }
    if (now != _now) setState(() => _now = now);
  }

  void _go(int i) {
    final RenderObject? box = _groupKeys[i].currentContext?.findRenderObject();
    final RenderObject? view = _view.currentContext?.findRenderObject();
    if (box is! RenderBox || view == null) return;
    final double top = box.localToGlobal(Offset.zero, ancestor: view).dy;
    final double to = (_scroll.offset + top - _barHeight).clamp(
      0,
      _scroll.position.maxScrollExtent,
    );
    setState(() {
      _told = i;
      _now = i;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(to);
    } else {
      _scroll.animateTo(
        to,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _change(FmsPriceItem item, int by, BuildContext from) {
    final int count = ((_cart[item] ?? 0) + by).clamp(0, 99);
    setState(() {
      if (count == 0) {
        _cart.remove(item);
      } else {
        _cart[item] = count;
      }
      if (_cart.isEmpty) _open = false;
    });
    if (by > 0) _fly(from);
  }

  /// What was picked jumps into the order.
  void _fly(BuildContext from) {
    final FmsTokens fms = FmsTokens.of(context);
    final RenderObject? stage = _stage.currentContext?.findRenderObject();
    final RenderObject? button = from.findRenderObject();
    final RenderObject? cart = _cartKey.currentContext?.findRenderObject();
    if (!fms.lively ||
        MediaQuery.disableAnimationsOf(context) ||
        stage is! RenderBox ||
        button is! RenderBox) {
      return;
    }
    final Offset start = button.localToGlobal(
      button.size.center(Offset.zero),
      ancestor: stage,
    );
    final Offset end = cart is RenderBox && cart.size.height > 20
        ? cart.localToGlobal(const Offset(32, 32), ancestor: stage)
        : Offset(32, stage.size.height - 40);
    setState(() => _drops[_dropId++] = (start, end));
  }

  Future<void> _order() async {
    if (_busy || _cart.isEmpty) return;
    setState(() => _busy = true);
    bool ok = true;
    try {
      await widget.onOrder?.call(Map<FmsPriceItem, int>.of(_cart));
    } on Object {
      ok = false;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _sent = ok;
      if (!ok) return;
      _cart.clear();
      _open = false;
    });
    _hide?.cancel();
    _hide = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) setState(() => _sent = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return ColoredBox(
      color: c.surface,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final bool wide = box.maxWidth >= 760;
            return Stack(
              key: _stage,
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _list(context, wide: true)),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 28, 32, 28),
                              child: SizedBox(
                                width: 280,
                                child: _side(context),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(child: _list(context, wide: false)),
                            _bar(context),
                          ],
                        ),
                ),
                for (final MapEntry<int, (Offset, Offset)> d in _drops.entries)
                  _drop(context, d.key, d.value.$1, d.value.$2),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _drop(BuildContext context, int id, Offset from, Offset to) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(id),
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 460),
      onEnd: () => setState(() => _drops.remove(id)),
      builder: (BuildContext context, double t, Widget? child) {
        final double top = math.min(from.dy, to.dy) - 44;
        // Up in an arc, then down into the order.
        final double y = t < 0.35
            ? from.dy +
                  (top - from.dy) * Curves.easeOutCubic.transform(t / 0.35)
            : top +
                  (to.dy - top) *
                      Curves.easeInQuad.transform((t - 0.35) / 0.65);
        return Positioned(
          left: from.dx + (to.dx - from.dx) * t - 9,
          top: y - 9,
          child: Transform.scale(scale: 1 - t * 0.5, child: child),
        );
      },
      child: IgnorePointer(
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c.primary,
            boxShadow: [BoxShadow(color: c.surface, spreadRadius: 3)],
          ),
        ),
      ),
    );
  }

  Widget _list(BuildContext context, {required bool wide}) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double side = wide ? 32 : 16;
    final bool none = !widget.groups.any(
      (FmsPriceGroup g) => g.items.any(_hit),
    );
    final Widget title = Semantics(
      header: true,
      child: Text(
        widget.title,
        style: TextStyle(
          color: c.onSurface,
          fontSize: fms.text * fms.by(1.6, 1.35),
          height: 1.2,
          letterSpacing: fms.by(-0.4, -0.2),
          fontWeight: fms.by(fms.heavy, fms.semi),
        ),
      ),
    );
    final Widget find = FmsFieldBox(
      minHeight: fms.by(fms.fieldHeight - 6, fms.fieldHeight),
      child: FmsPlainInput(
        controller: _find,
        label: fms.say('Cari produk', 'Search products'),
        hint: fms.say('Cari produk', 'Search products'),
        onChanged: (_) => setState(() => _told = null),
      ),
    );
    return NotificationListener<UserScrollNotification>(
      onNotification: (UserScrollNotification _) {
        _told = null;
        return false;
      },
      child: CustomScrollView(
        key: _view,
        controller: _scroll,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, wide ? 28 : 18, side, 0),
            sliver: SliverToBoxAdapter(
              child: wide
                  ? Row(
                      spacing: 20,
                      children: [
                        Expanded(flex: 2, child: title),
                        Flexible(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 240),
                            child: find,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [title, find],
                    ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _FmsPinned(
              height: _barHeight,
              child: _chips(context, side),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 0, side, 32),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (int i, FmsPriceGroup g) in widget.groups.indexed)
                    KeyedSubtree(key: _groupKeys[i], child: _group(context, g)),
                  if (none)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          fms.say(
                            'Tidak ada produk bernama "${_find.text.trim()}".',
                            'Nothing matches "${_find.text.trim()}".',
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: fms.text,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chips(BuildContext context, double side) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.outlineVariant)),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: side - 12, vertical: 9),
        children: [
          for (final (int i, FmsPriceGroup g) in widget.groups.indexed)
            if (g.items.any(_hit))
              Semantics(
                button: true,
                selected: i == _now,
                child: Material(
                  color: i == _now ? c.primaryContainer : Colors.transparent,
                  borderRadius: BorderRadius.circular(fms.buttonRadius),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _go(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Center(
                        child: Text(
                          g.name,
                          style: TextStyle(
                            color: i == _now
                                ? c.onPrimaryContainer
                                : c.onSurfaceVariant,
                            fontSize: fms.by(fms.text, fms.text - 1),
                            fontWeight: fms.by(
                              fms.semi,
                              i == _now ? fms.semi : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _group(BuildContext context, FmsPriceGroup group) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<FmsPriceItem> items = group.items.where(_hit).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 4),
          child: Semantics(
            header: true,
            child: Text(
              group.name,
              style: TextStyle(
                color: c.onSurface,
                fontSize: fms.by(fms.text + 3, fms.text),
                height: 1.4,
                fontWeight: fms.by(fms.heavy, fms.semi),
              ),
            ),
          ),
        ),
        for (final FmsPriceItem item in items) _row(context, item),
      ],
    );
  }

  /// A printed price list: name, a line of dots, price.
  Widget _row(BuildContext context, FmsPriceItem item) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextStyle main = TextStyle(
      color: item.soldOut ? c.onSurfaceVariant : c.onSurface,
      fontSize: fms.by(fms.text, fms.text - 1),
      height: 1.5,
      fontWeight: item.soldOut ? FontWeight.w400 : fms.by(fms.bold, fms.semi),
      decoration: item.soldOut ? TextDecoration.lineThrough : null,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Container(
      padding: EdgeInsets.symmetric(vertical: fms.by(10, 9)),
      decoration: BoxDecoration(
        border: fms.corporate
            ? Border(top: BorderSide(color: c.outlineVariant))
            : null,
      ),
      child: Row(
        spacing: 14,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(flex: 0, child: Text(item.name, style: main)),
                    Expanded(
                      child: fms.corporate
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                              child: CustomPaint(
                                size: const Size.fromHeight(3),
                                painter: _FmsLeaderPainter(c.outline),
                              ),
                            ),
                    ),
                    Text(
                      fms.number(item.price),
                      style: main.copyWith(
                        fontWeight: fms.corporate ? FontWeight.w400 : null,
                      ),
                    ),
                  ],
                ),
                if (item.note != null)
                  Text(
                    item.note!,
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: fms.text - 1,
                      height: 1.5,
                    ),
                  ),
              ],
            ),
          ),
          if (item.soldOut)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: c.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(fms.smallRadius),
              ),
              child: Text(
                fms.say('Habis', 'Sold out'),
                style: TextStyle(
                  color: c.onSurfaceVariant,
                  fontSize: fms.text - 2,
                  fontWeight: fms.by(fms.semi, FontWeight.w400),
                ),
              ),
            )
          else
            _stepper(context, item),
        ],
      ),
    );
  }

  Widget _stepper(BuildContext context, FmsPriceItem item) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final int count = _cart[item] ?? 0;
    final bool on = count > 0;
    final double size = fms.by(fms.buttonHeight - 10, fms.buttonHeight - 6);
    final BorderRadius round = BorderRadius.circular(fms.buttonRadius);
    Widget tap(int by) => Builder(
      builder: (BuildContext context) => Semantics(
        button: true,
        label:
            '${by > 0 ? fms.say('Tambah', 'Add') : fms.say('Kurangi', 'Fewer')} ${item.name}',
        child: Material(
          color: by > 0 && on && fms.lively ? c.primary : Colors.transparent,
          borderRadius: round,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _change(item, by, context),
            child: SizedBox.square(
              dimension: size,
              child: Icon(
                by > 0 ? Icons.add_rounded : Icons.remove_rounded,
                size: fms.by(20, 17),
                color: by > 0 && on
                    ? fms.by(c.onPrimary, c.onPrimaryContainer)
                    : c.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
    return AnimatedContainer(
      duration: fms.time(220),
      decoration: BoxDecoration(
        color: fms.by(
          on ? c.primaryContainer : c.surfaceContainerHighest,
          c.surface,
        ),
        borderRadius: round,
        border: fms.corporate ? Border.all(color: c.outlineVariant) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSize(
            duration: fms.time(300),
            curve: Curves.easeOutCubic,
            alignment: Alignment.centerRight,
            child: on
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      tap(-1),
                      Semantics(
                        liveRegion: true,
                        child: SizedBox(
                          width: 26,
                          child: Text(
                            '$count',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: c.onSurface,
                              fontSize: fms.by(fms.text, fms.text - 1),
                              fontWeight: fms.by(fms.heavy, fms.semi),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
          tap(1),
        ],
      ),
    );
  }

  List<Widget> _lines(Color color) {
    final FmsTokens fms = FmsTokens.of(context);
    final TextStyle text = TextStyle(
      color: color,
      fontSize: fms.by(fms.text, fms.text - 1),
      height: 1.5,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return [
      for (final MapEntry<FmsPriceItem, int> e in _cart.entries)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 36,
                child: Text(
                  '${e.value}×',
                  style: text.copyWith(fontWeight: fms.by(fms.bold, fms.semi)),
                ),
              ),
              Expanded(child: Text(e.key.name, style: text)),
              Text(fms.number(e.key.price * e.value), style: text),
            ],
          ),
        ),
    ];
  }

  Widget _sum(Color color) {
    final FmsTokens fms = FmsTokens.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: _total.toDouble()),
      duration: fms.lively ? fms.time(360) : Duration.zero,
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double value, Widget? _) => Text(
        '${fms.say('Rp', 'IDR')} ${fms.number(value.round())}',
        semanticsLabel: '${fms.say('Rp', 'IDR')} ${fms.number(_total)}',
        style: TextStyle(
          color: color,
          fontSize: fms.by(fms.text * 1.25, fms.text + 2),
          height: 1.3,
          fontWeight: fms.by(fms.heavy, fms.semi),
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  Widget _send() => FilledButton(
    onPressed: _cart.isEmpty || _busy ? null : _order,
    child: Text(FmsTokens.of(context).say('Pesan', 'Order')),
  );

  Widget _note(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Text(
        _sent ?? true
            ? fms.say('Pesanan terkirim', 'Order sent')
            : fms.say('Belum terkirim. Coba lagi.', 'Not sent yet. Try again.'),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: c.surface,
          fontSize: fms.text,
          fontWeight: fms.by(fms.bold, fms.semi),
        ),
      ),
    );
  }

  /// Phones: a bar at the bottom that unfolds into the whole order.
  Widget _bar(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double safe = MediaQuery.paddingOf(context).bottom;
    final bool shown = _cart.isNotEmpty || _sent != null;
    final FmsTone tone = _sent ?? true ? FmsTone.ok : FmsTone.bad;
    return AnimatedSize(
      key: _cartKey,
      duration: fms.time(320),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: !shown
          ? const SizedBox(width: double.infinity)
          : AnimatedContainer(
              duration: fms.time(220),
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + safe),
              decoration: BoxDecoration(
                color: _sent != null ? tone.of(c) : c.onSurface,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(fms.by(fms.boxRadius, 0)),
                ),
              ),
              child: _sent != null
                  ? SizedBox(
                      height: fms.buttonHeight,
                      child: Center(child: _note(context)),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_open) ..._lines(c.surface),
                        Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                button: true,
                                expanded: _open,
                                child: InkWell(
                                  onTap: () => setState(() => _open = !_open),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            fms.say(
                                              '$_count pilihan',
                                              _count == 1
                                                  ? '1 item'
                                                  : '$_count items',
                                            ),
                                            style: TextStyle(
                                              color: c.surface,
                                              fontSize: fms.text - 1,
                                              height: 1.4,
                                            ),
                                          ),
                                          AnimatedRotation(
                                            turns: _open ? 0 : 0.5,
                                            duration: fms.time(250),
                                            child: Icon(
                                              Icons.expand_more_rounded,
                                              size: 20,
                                              color: c.surface,
                                            ),
                                          ),
                                        ],
                                      ),
                                      _sum(c.surface),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            _send(),
                          ],
                        ),
                      ],
                    ),
            ),
    );
  }

  /// Wider screens: the order stays in view beside the list.
  Widget _side(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsTone tone = _sent ?? true ? FmsTone.ok : FmsTone.bad;
    return Container(
      key: _cartKey,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: fms.by(c.surfaceContainerHighest, c.surface),
        borderRadius: BorderRadius.circular(fms.boxRadius),
        border: fms.corporate ? Border.all(color: c.outlineVariant) : null,
      ),
      child: AnimatedSize(
        duration: fms.time(260),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                fms.say('Pesanan', 'Your order'),
                style: TextStyle(
                  color: c.onSurface,
                  fontSize: fms.by(fms.text + 3, fms.text),
                  height: 1.4,
                  fontWeight: fms.by(fms.heavy, fms.semi),
                ),
              ),
            ),
            const SizedBox(height: 6),
            if (_cart.isEmpty)
              Text(
                fms.say(
                  'Belum ada pilihan. Tekan tombol tambah di daftar.',
                  'Nothing picked yet. Press the plus buttons.',
                ),
                style: TextStyle(
                  color: c.onSurfaceVariant,
                  fontSize: fms.text - 1,
                  height: 1.5,
                ),
              )
            else ...[
              ..._lines(c.onSurface),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Divider(height: 1, color: c.outlineVariant),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      fms.say(
                        '$_count pilihan',
                        _count == 1 ? '1 item' : '$_count items',
                      ),
                      style: TextStyle(
                        color: c.onSurfaceVariant,
                        fontSize: fms.text - 1,
                      ),
                    ),
                  ),
                  _sum(c.onSurface),
                ],
              ),
            ],
            const SizedBox(height: 14),
            if (_sent != null)
              Container(
                height: fms.buttonHeight,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tone.of(c),
                  borderRadius: BorderRadius.circular(fms.buttonRadius),
                ),
                child: _note(context),
              )
            else
              _send(),
          ],
        ),
      ),
    );
  }
}

class _FmsPinned extends SliverPersistentHeaderDelegate {
  const _FmsPinned({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) =>
      SizedBox.expand(child: child);

  @override
  bool shouldRebuild(_FmsPinned old) => true;
}

class _FmsLeaderPainter extends CustomPainter {
  const _FmsLeaderPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    for (double x = 3; x < size.width; x += 7) {
      canvas.drawCircle(Offset(x, size.height / 2), 1.2, paint);
    }
  }

  @override
  bool shouldRepaint(_FmsLeaderPainter old) => old.color != color;
}
