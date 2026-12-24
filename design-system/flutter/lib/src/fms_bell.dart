import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Notification bell. It rings every time [count] goes up.
class FmsBell extends StatefulWidget {
  const FmsBell({
    super.key,
    required this.count,
    required this.onPressed,
    this.radius,
  });

  final int count;
  final VoidCallback onPressed;
  final double? radius;

  @override
  State<FmsBell> createState() => _FmsBellState();
}

class _FmsBellState extends State<FmsBell> with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
    value: 1,
  );

  @override
  void didUpdateWidget(FmsBell old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count) _ring.forward(from: 0);
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int count = widget.count;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        button: true,
        liveRegion: true,
        label: count == 0
            ? 'Notifikasi, semua sudah dibaca'
            : 'Notifikasi, $count belum dibaca',
        excludeSemantics: true,
        onTap: widget.onPressed,
        child: SizedBox.square(
          dimension: _fms.by(104, 44),
          child: Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_radius * 2),
              side: BorderSide(color: c.outlineVariant, width: _fms.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onPressed,
              child: Stack(
                children: [
                  Center(
                    child: SizedBox.square(
                      dimension: _fms.by(60, 26),
                      child: CustomPaint(
                        painter: _BellPainter(
                          ring: _ring,
                          fill: c.primary,
                          ink: c.onSurface,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: _fms.by(12, 2),
                    top: _fms.by(10, 2),
                    child: AnimatedScale(
                      scale: count == 0 ? 0 : 1,
                      duration: _fms.time(350),
                      curve: _fms.spring,
                      child: Container(
                        constraints: BoxConstraints(minWidth: _fms.by(32, 18)),
                        height: _fms.by(32, 18),
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(
                          horizontal: _fms.by(6, 4),
                        ),
                        decoration: BoxDecoration(
                          color: c.error,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: c.surface,
                            width: _fms.by(3, 2),
                          ),
                        ),
                        child: Text(
                          count > 99 ? '99+' : '$count',
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            color: c.onError,
                            fontSize: _fms.by(_fms.font(14), 10),
                            fontWeight: _fms.heavy,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BellPainter extends CustomPainter {
  _BellPainter({required this.ring, required this.fill, required this.ink})
    : super(repaint: ring);

  final Animation<double> ring;
  final Color fill;
  final Color ink;

  /// A swing that loses height over time.
  double _angle(double t) => math.sin(t * math.pi * 6) * 0.3 * (1 - t);

  void _swing(Canvas canvas, double angle, VoidCallback draw) {
    canvas
      ..save()
      ..translate(24, 6)
      ..rotate(angle)
      ..translate(-24, -6);
    draw();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    final double t = ring.value;
    final Paint line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    final Path body = Path()
      ..moveTo(12, 19)
      ..arcToPoint(const Offset(36, 19), radius: const Radius.circular(12))
      ..lineTo(36, 29)
      ..lineTo(40, 35)
      ..lineTo(8, 35)
      ..lineTo(12, 29)
      ..close();

    // The clapper follows a moment later than the bell.
    _swing(canvas, _angle(math.max(0, t - 0.06)) * 1.4, () {
      canvas.drawArc(
        const Rect.fromLTRB(19, 33, 29, 43),
        0,
        math.pi,
        true,
        Paint()..color = ink,
      );
    });
    _swing(canvas, _angle(t), () {
      canvas
        ..drawPath(body, Paint()..color = fill)
        ..drawPath(body, line);
    });
  }

  @override
  bool shouldRepaint(_BellPainter old) => old.fill != fill || old.ink != ink;
}
