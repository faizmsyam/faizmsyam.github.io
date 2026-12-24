import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

import 'package:flutter/services.dart';

class FmsPosItem {
  const FmsPosItem(this.name, this.price);

  final String name;
  final int price;
}

/// Cashier screen. The bottom bar grows into the "Lunas" screen after paying.
class FmsPosScreen extends StatefulWidget {
  const FmsPosScreen({
    super.key,
    required this.title,
    required this.cashier,
    required this.items,
    required this.onPaid,
    this.radius,
  });

  final String title;
  final String cashier;
  final List<FmsPosItem> items;
  final void Function(int total, Map<FmsPosItem, int> cart) onPaid;
  final double? radius;

  @override
  State<FmsPosScreen> createState() => _FmsPosScreenState();
}

class _FmsPosScreenState extends State<FmsPosScreen> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const Color _success = Color(0xFF16794A);
  static const Duration _grow = Duration(milliseconds: 550);

  final Map<FmsPosItem, int> _cart = {};
  bool _paid = false;

  int get _count => _cart.values.fold(0, (int a, int b) => a + b);
  int get _total => _cart.entries.fold(
    0,
    (int sum, MapEntry<FmsPosItem, int> e) => sum + e.key.price * e.value,
  );

  /// 1250000 becomes "1.250.000".
  String _rupiah(int value) => value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (Match _) => '.',
  );

  void _add(FmsPosItem item) {
    HapticFeedback.selectionClick();
    setState(() => _cart[item] = (_cart[item] ?? 0) + 1);
  }

  void _pay() {
    HapticFeedback.mediumImpact();
    setState(() => _paid = true);
    widget.onPaid(_total, {..._cart});
  }

  void _restart() {
    setState(() {
      _cart.clear();
      _paid = false;
    });
  }

  Widget _tile(FmsPosItem item, ColorScheme c) {
    final int count = _cart[item] ?? 0;
    final bool on = count > 0;
    final Color ink = on ? _fms.by(c.onPrimary, c.onSurface) : c.onSurface;

    return AnimatedContainer(
      duration: _fms.time(200),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: on ? _fms.pick(c) : c.surface,
        borderRadius: BorderRadius.circular(_radius * 1.2),
        border: _fms.corporate
            ? Border.all(
                color: on ? c.primary : c.outlineVariant,
                width: _fms.line,
              )
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _add(item),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  style: TextStyle(
                    color: ink,
                    fontSize: _fms.text,
                    height: 1.25,
                    fontWeight: _fms.bold,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _rupiah(item.price),
                        style: TextStyle(
                          color: on ? ink : c.onSurfaceVariant,
                          fontSize: _fms.text,
                        ),
                      ),
                    ),
                    if (on)
                      TweenAnimationBuilder<double>(
                        key: ValueKey<int>(count),
                        tween: Tween<double>(begin: 0.3, end: 1),
                        duration: _fms.time(400),
                        curve: _fms.spring,
                        builder: (
                          BuildContext context,
                          double t,
                          Widget? child,
                        ) => Transform.scale(scale: t, child: child),
                        child: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _fms.by(c.onPrimary, c.primary),
                            borderRadius: BorderRadius.circular(_radius),
                          ),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              color: _fms.by(c.primary, c.onPrimary),
                              fontSize: _fms.font(17),
                              fontWeight: _fms.heavy,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 38),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ButtonStyle _style(Color fill, Color ink) => FilledButton.styleFrom(
    minimumSize: Size(96, _fms.buttonHeight + _fms.by(6, 0)),
    backgroundColor: fill,
    foregroundColor: ink,
    disabledBackgroundColor: fill.withValues(alpha: 0.4),
    disabledForegroundColor: ink,
    textStyle: TextStyle(fontSize: _fms.text, fontWeight: _fms.heavy),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius)),
  );

  Widget _bar(ColorScheme c, double inset) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 0, 16, inset),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _count == 0 ? 'Belum ada barang' : '$_count barang',
                  style: TextStyle(
                    color: _fms.by(c.surface, c.onSurfaceVariant),
                    fontSize: _fms.font(14),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  key: ValueKey<int>(_count),
                  tween: Tween<double>(begin: 1.16, end: 1),
                  duration: _fms.time(400),
                  curve: _fms.spring,
                  builder: (BuildContext context, double t, Widget? child) =>
                      Transform.scale(
                        alignment: Alignment.centerLeft,
                        scale: t,
                        child: child,
                      ),
                  child: Text(
                    'Rp ${_rupiah(_total)}',
                    style: TextStyle(
                      color: _fms.by(c.surface, c.onSurface),
                      fontSize: _fms.font(24),
                      fontWeight: _fms.heavy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: _count == 0 ? null : _pay,
            style: _style(c.primary, c.onPrimary),
            child: const Text('Bayar'),
          ),
        ],
      ),
    );
  }

  Widget _receipt() {
    return SafeArea(
      minimum: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: _fms.time(700),
            curve: _fms.spring,
            builder: (BuildContext context, double t, Widget? child) =>
                Transform.scale(scale: t, child: child),
            child: const Icon(
              Icons.check_rounded,
              size: 128,
              color: Colors.white,
            ),
          ),
          Text(
            'Lunas',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: _fms.font(40),
              fontWeight: _fms.heavy,
            ),
          ),
          Text(
            'Rp ${_rupiah(_total)}, $_count barang',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: _fms.font(17)),
          ),
          const Spacer(),
          FilledButton(
            onPressed: _restart,
            style: _style(Colors.white, _success),
            child: const Text('Transaksi baru'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double inset = MediaQuery.paddingOf(context).bottom;
    final double low = 88 + inset;

    return Material(
      color: c.surfaceContainerHighest,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) => Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SafeArea(
                  bottom: false,
                  minimum: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: _fms.font(28),
                            fontWeight: _fms.heavy,
                          ),
                        ),
                      ),
                      Text(
                        'Kasir ${widget.cashier}',
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: _fms.text,
                          fontWeight: _fms.semi,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.3,
                    padding: EdgeInsets.fromLTRB(14, 0, 14, low + 16),
                    children: [
                      for (final FmsPosItem item in widget.items)
                        _tile(item, c),
                    ],
                  ),
                ),
              ],
            ),
            // The bar itself grows into the confirmation.
            AnimatedPositioned(
              duration: _grow,
              curve: Curves.easeInOutCubic,
              left: 0,
              right: 0,
              bottom: 0,
              height: _paid ? box.maxHeight : low,
              child: AnimatedContainer(
                duration: _grow,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _paid ? _success : _fms.by(c.onSurface, c.surface),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(_paid ? 0 : _radius * _fms.by(1.8, 0)),
                  ),
                  border: _fms.corporate && !_paid
                      ? Border(
                          top: BorderSide(
                            color: c.outlineVariant,
                            width: _fms.line,
                          ),
                        )
                      : null,
                ),
                child: AnimatedSwitcher(
                  duration: _fms.time(260),
                  // Each face keeps its own height while the bar is moving.
                  child: OverflowBox(
                    key: ValueKey<bool>(_paid),
                    alignment: Alignment.bottomCenter,
                    minHeight: _paid ? box.maxHeight : low,
                    maxHeight: _paid ? box.maxHeight : low,
                    child: _paid ? _receipt() : _bar(c, inset),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
