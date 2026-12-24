import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

class FmsReceiptLine {
  const FmsReceiptLine(this.name, this.amount);

  final String name;
  final String amount;
}

/// Thermal printer. The old receipt tears off, the new one feeds line by line.
class FmsReceipt extends StatefulWidget {
  const FmsReceipt({
    super.key,
    required this.store,
    required this.date,
    required this.lines,
    required this.total,
    this.onPrint,
    this.width = 290,
    this.radius,
  });

  final String store;
  final String date;
  final List<FmsReceiptLine> lines;
  final String total;
  final VoidCallback? onPrint;
  final double width;
  final double? radius;

  @override
  State<FmsReceipt> createState() => _FmsReceiptState();
}

class _FmsReceiptState extends State<FmsReceipt> with TickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  late final AnimationController _tear = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final AnimationController _feed = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
    value: 1,
  );
  bool _busy = false;

  @override
  void dispose() {
    _tear.dispose();
    _feed.dispose();
    super.dispose();
  }

  Future<void> _print() async {
    if (_busy) return;
    setState(() => _busy = true);
    widget.onPrint?.call();
    await _tear.forward(from: 0);
    _tear.value = 0;
    await _feed.forward(from: 0);
    if (mounted) setState(() => _busy = false);
  }

  /// Moves in jumps, one line of paper at a time.
  double get _fed {
    final double steps = _feed.value * 13;
    final int whole = steps.floor();
    return (whole + Curves.easeOutQuart.transform(steps - whole)) / 13;
  }

  Widget _line(String name, String amount, {bool strong = false}) {
    final TextStyle style = TextStyle(
      color: const Color(0xFF1D1A17),
      fontFamily: 'monospace',
      fontSize: strong ? 16 : 14,
      height: 1.55,
      fontWeight: strong ? _fms.bold : FontWeight.w500,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(name, style: style)),
        const SizedBox(width: 10),
        Text(amount, style: style),
      ],
    );
  }

  Widget _paper() {
    const Color ink = Color(0xFF1D1A17);

    return PhysicalShape(
      clipper: const _TornEdge(),
      color: Colors.white,
      elevation: 1.5,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.store,
              style: TextStyle(
                color: ink,
                fontSize: _fms.font(17),
                fontWeight: _fms.heavy,
              ),
            ),
            Text(
              widget.date,
              style: TextStyle(color: ink, fontSize: _fms.font(13)),
            ),
            const Divider(height: 26, color: Color(0xFFB9B2AA)),
            for (final FmsReceiptLine line in widget.lines)
              _line(line.name, line.amount),
            const SizedBox(height: 6),
            _line('Total', widget.total, strong: true),
            const Divider(height: 26, color: Color(0xFFB9B2AA)),
            Text(
              'Terima kasih, sampai jumpa lagi',
              textAlign: TextAlign.center,
              style: TextStyle(color: ink, fontSize: _fms.font(13)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _printer(ColorScheme c) {
    return Container(
      height: 88,
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 9),
      decoration: BoxDecoration(
        color: _fms.by(c.onSurface, c.surfaceContainerHighest),
        borderRadius: BorderRadius.circular(_radius * 1.5),
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                FilledButton(
                  onPressed: _busy ? null : _print,
                  style: FilledButton.styleFrom(
                    minimumSize: Size(64, _fms.by(44, 36)),
                    backgroundColor: c.primary,
                    foregroundColor: c.onPrimary,
                    disabledBackgroundColor: c.primary.withValues(alpha: 0.5),
                    disabledForegroundColor: c.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_radius),
                    ),
                  ),
                  child: Text(_busy ? 'Mencetak' : 'Cetak struk'),
                ),
                const Spacer(),
                CircleAvatar(
                  radius: 6,
                  backgroundColor: _busy ? c.primary : const Color(0xFF16794A),
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
          Container(
            height: 7,
            decoration: BoxDecoration(
              color: _fms.by(
                c.surface.withValues(alpha: 0.28),
                c.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return SizedBox(
      width: widget.width,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 76, 24, 0),
            child: AnimatedBuilder(
              animation: Listenable.merge([_tear, _feed]),
              builder: (BuildContext context, Widget? child) {
                final double t = Curves.easeIn.transform(_tear.value);
                if (_tear.value > 0) {
                  return Opacity(
                    opacity: 1 - t,
                    child: Transform.translate(
                      offset: Offset(0, 260 * t),
                      child: Transform.rotate(angle: 0.22 * t, child: child),
                    ),
                  );
                }
                // The clip hides the part that is still inside the printer.
                return ClipRect(
                  child: FractionalTranslation(
                    translation: Offset(0, _fed - 1),
                    child: child,
                  ),
                );
              },
              child: _paper(),
            ),
          ),
          _printer(c),
        ],
      ),
    );
  }
}

/// Saw-tooth bottom edge, as if the paper was torn.
class _TornEdge extends CustomClipper<Path> {
  const _TornEdge();

  @override
  Path getClip(Size size) {
    const double tooth = 14;
    final int count = (size.width / tooth).ceil();
    final Path path = Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - 7);
    for (int i = count; i > 0; i--) {
      path
        ..lineTo((i - 0.5) * tooth, size.height)
        ..lineTo((i - 1) * tooth, size.height - 7);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_TornEdge old) => false;
}
