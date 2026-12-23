import 'package:material_ui/material_ui.dart';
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
    this.radius = 14,
  });

  final String title;
  final String cashier;
  final List<FmsPosItem> items;
  final void Function(int total, Map<FmsPosItem, int> cart) onPaid;
  final double radius;

  @override
  State<FmsPosScreen> createState() => _FmsPosScreenState();
}

class _FmsPosScreenState extends State<FmsPosScreen> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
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
    final Color ink = on ? c.onPrimary : c.onSurface;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: on ? c.primary : c.surface,
        borderRadius: BorderRadius.circular(widget.radius * 1.2),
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
                    fontSize: 16,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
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
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (on)
                      TweenAnimationBuilder<double>(
                        key: ValueKey<int>(count),
                        tween: Tween<double>(begin: 0.3, end: 1),
                        duration: const Duration(milliseconds: 400),
                        curve: _spring,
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
                            color: c.onPrimary,
                            borderRadius: BorderRadius.circular(widget.radius),
                          ),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              color: c.primary,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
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
    minimumSize: const Size(96, 54),
    backgroundColor: fill,
    foregroundColor: ink,
    disabledBackgroundColor: fill.withValues(alpha: 0.4),
    disabledForegroundColor: ink,
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(widget.radius),
    ),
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
                  style: TextStyle(color: c.surface, fontSize: 14),
                ),
                TweenAnimationBuilder<double>(
                  key: ValueKey<int>(_count),
                  tween: Tween<double>(begin: 1.16, end: 1),
                  duration: const Duration(milliseconds: 400),
                  curve: _spring,
                  builder: (BuildContext context, double t, Widget? child) =>
                      Transform.scale(
                        alignment: Alignment.centerLeft,
                        scale: t,
                        child: child,
                      ),
                  child: Text(
                    'Rp ${_rupiah(_total)}',
                    style: TextStyle(
                      color: c.surface,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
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
            duration: const Duration(milliseconds: 700),
            curve: _spring,
            builder: (BuildContext context, double t, Widget? child) =>
                Transform.scale(scale: t, child: child),
            child: const Icon(
              Icons.check_rounded,
              size: 128,
              color: Colors.white,
            ),
          ),
          const Text(
            'Lunas',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'Rp ${_rupiah(_total)}, $_count barang',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 17),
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
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        'Kasir ${widget.cashier}',
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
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
                  color: _paid ? _success : c.onSurface,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(_paid ? 0 : widget.radius * 1.8),
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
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
