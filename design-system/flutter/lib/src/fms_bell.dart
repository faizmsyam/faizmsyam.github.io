import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Notification bell. It rings every time [count] goes up.
class FmsBell extends StatefulWidget {
  const FmsBell({
    super.key,
    required this.count,
    required this.onPressed,
    this.radius = 14,
  });

  final int count;
  final VoidCallback onPressed;
  final double radius;

  @override
  State<FmsBell> createState() => _FmsBellState();
}

class _FmsBellState extends State<FmsBell> with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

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
          dimension: 104,
          child: Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(widget.radius * 2),
              side: BorderSide(color: c.outlineVariant, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onPressed,
              child: Stack(
                children: [
                  Center(
                    child: SizedBox.square(
                      dimension: 60,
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
                    right: 12,
                    top: 10,
                    child: AnimatedScale(
                      scale: count == 0 ? 0 : 1,
                      duration: const Duration(milliseconds: 350),
                      curve: _spring,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 32),
                        height: 32,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: c.error,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: c.surface, width: 3),
                        ),
                        child: Text(
                          count > 99 ? '99+' : '$count',
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            color: c.onError,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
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
