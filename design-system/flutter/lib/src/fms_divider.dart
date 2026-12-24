import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Garis pemisah polos, dengan teks, atau tegak.
///
/// Di gaya Global garisnya bergetar seperti senar saat disentuh.
class FmsDivider extends StatelessWidget {
  const FmsDivider({
    super.key,
    this.label,
    this.align = TextAlign.center,
    this.dashed = false,
    this.vertical = false,
    this.height = 20,
  });

  final String? label;

  /// Letak [label]: start, center, atau end.
  final TextAlign align;
  final bool dashed;
  final bool vertical;

  /// Tinggi garis tegak.
  final double height;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    if (vertical) {
      return Container(
        width: fms.line,
        height: height,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: c.outlineVariant,
          borderRadius: BorderRadius.circular(9),
        ),
      );
    }
    Widget line(bool short) => short
        ? SizedBox(width: 24, child: _FmsString(dashed: dashed))
        : Expanded(child: _FmsString(dashed: dashed));
    return Row(
      spacing: fms.by(14, 12),
      children: [
        line(label != null && align == TextAlign.start),
        if (label != null) ...[
          Text(
            label!,
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: fms.by(fms.text - 1, fms.text - 2),
              fontWeight: fms.by(fms.semi, FontWeight.w400),
            ),
          ),
          line(align == TextAlign.end),
        ],
      ],
    );
  }
}

class _FmsString extends StatefulWidget {
  const _FmsString({required this.dashed});

  final bool dashed;

  @override
  State<_FmsString> createState() => _FmsStringState();
}

class _FmsStringState extends State<_FmsString>
    with SingleTickerProviderStateMixin {
  static const double _middle = 22;
  late final AnimationController _swing = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  double _at = 0;
  double _pull = 0;
  double? _last;
  bool _held = false;

  @override
  void dispose() {
    _swing.dispose();
    super.dispose();
  }

  /// Let go and it swings back: a cosine that dies out.
  double get _y {
    if (_held) return _pull;
    if (!_swing.isAnimating) return 0;
    final double t = _swing.value * 1.4;
    return _pull * math.cos(t * 46) * math.exp(-t * 4.6);
  }

  void _release() {
    if (!_held) return;
    _held = false;
    _swing.forward(from: 0);
  }

  void _move(Offset p, double width) {
    final double y = p.dy - _middle;
    final bool crossed = _last != null && y.sign != _last!.sign;
    _last = y;
    if (!_held && (crossed || y.abs() < 4)) {
      _held = true;
      _swing.stop();
    }
    if (!_held) return;
    setState(() {
      _at = p.dx.clamp(width * 0.15, width * 0.85);
      _pull = y;
    });
    if (y.abs() > 15) _release();
  }

  void _leave() {
    _last = null;
    _release();
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final Widget line = AnimatedBuilder(
      animation: _swing,
      builder: (BuildContext context, Widget? _) => CustomPaint(
        size: const Size(double.infinity, _middle * 2),
        painter: _StringPainter(
          at: _at,
          y: _y,
          color: c.outlineVariant,
          width: fms.line,
          dashed: widget.dashed,
        ),
      ),
    );
    if (!fms.lively || MediaQuery.disableAnimationsOf(context)) return line;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) => MouseRegion(
        onExit: (_) => _leave(),
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerHover: (PointerHoverEvent e) =>
              _move(e.localPosition, box.maxWidth),
          onPointerMove: (PointerMoveEvent e) =>
              _move(e.localPosition, box.maxWidth),
          onPointerUp: (_) => _leave(),
          onPointerCancel: (_) => _leave(),
          child: line,
        ),
      ),
    );
  }
}

class _StringPainter extends CustomPainter {
  const _StringPainter({
    required this.at,
    required this.y,
    required this.color,
    required this.width,
    required this.dashed,
  });

  final double at;
  final double y;
  final Color color;
  final double width;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final double m = size.height / 2;
    final Path path = Path()
      ..moveTo(0, m)
      ..quadraticBezierTo(at, m + y * 2, size.width, m);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    if (!dashed) return canvas.drawPath(path, paint);
    for (final PathMetric metric in path.computeMetrics()) {
      for (double x = 0; x < metric.length; x += 15) {
        canvas.drawPath(metric.extractPath(x, x + 7), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_StringPainter old) =>
      old.y != y || old.at != at || old.color != color || old.width != width;
}
