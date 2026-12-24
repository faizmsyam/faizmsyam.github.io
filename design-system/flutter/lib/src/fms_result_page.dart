import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

enum FmsResultKind { notFound, error, offline, success }

/// Halaman galat atau hasil: gambar, judul, penjelasan, dan langkah berikutnya.
class FmsResult extends StatefulWidget {
  const FmsResult({
    super.key,
    required this.kind,
    required this.title,
    required this.message,
    this.actions = const [],
  });

  final FmsResultKind kind;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  State<FmsResult> createState() => _FmsResultState();
}

class _FmsResultState extends State<FmsResult>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.kind == FmsResultKind.error ? 9 : 1),
  );
  Offset _look = Offset.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _run.value = 1;
    } else if (widget.kind == FmsResultKind.error) {
      if (FmsTokens.of(context).lively) _run.repeat();
    } else if (_run.value == 0) {
      _run.forward();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  void _lookAt(Offset at, Size size) {
    if (!FmsTokens.of(context).lively) return;
    final Offset from = at - Offset(size.width / 2, 60);
    final double far = math.min(1, from.distance / 160);
    setState(() => _look = Offset.fromDirection(from.direction, far));
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final Size size = Size(box.maxWidth, 300);
          return Listener(
            onPointerHover: (PointerHoverEvent e) =>
                _lookAt(e.localPosition, size),
            onPointerMove: (PointerMoveEvent e) =>
                _lookAt(e.localPosition, size),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: AnimatedBuilder(
                      animation: _run,
                      builder: (BuildContext context, Widget? _) => CustomPaint(
                        size: Size(fms.by(300, 210), fms.by(120, 84)),
                        painter: _ResultPainter(
                          kind: widget.kind,
                          at: _run.value,
                          look: _look,
                          ink: fms.by(c.onSurface, c.onSurfaceVariant),
                          fill: fms.by(c.primary, c.primaryContainer),
                          ground: c.surface,
                          thick: fms.by(13, 9),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: fms.by(18, 12)),
                  Semantics(
                    header: true,
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: fms.by(fms.text + 9, fms.text + 5),
                        height: 1.25,
                        fontWeight: fms.by(fms.heavy, fms.semi),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: fms.by(fms.text, fms.text - 1),
                      height: 1.5,
                    ),
                  ),
                  if (widget.actions.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: fms.by(20, 16)),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: fms.gap,
                        runSpacing: fms.gap,
                        children: widget.actions,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Digambar di kanvas 300 x 120, lalu disesuaikan dengan ukurannya.
class _ResultPainter extends CustomPainter {
  const _ResultPainter({
    required this.kind,
    required this.at,
    required this.look,
    required this.ink,
    required this.fill,
    required this.ground,
    required this.thick,
  });

  final FmsResultKind kind;
  final double at;
  final Offset look;
  final Color ink;
  final Color fill;
  final Color ground;
  final double thick;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 300, size.height / 120);
    final Paint pen = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = thick
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint solid = Paint()..color = fill;
    const Offset middle = Offset(150, 60);
    void line(List<Offset> points) =>
        canvas.drawPath(Path()..addPolygon(points, false), pen);

    switch (kind) {
      case FmsResultKind.notFound:
        for (final double x in const [22, 216]) {
          line([Offset(x + 40, 14), Offset(x, 78), Offset(x + 62, 78)]);
          line([Offset(x + 44, 52), Offset(x + 44, 106)]);
        }
        final Rect eye = Rect.fromCenter(center: middle, width: 76, height: 92);
        canvas.drawOval(eye, Paint()..color = ground);
        canvas.drawOval(eye, pen);
        final Offset pupil = middle + Offset(look.dx * 13, look.dy * 19);
        canvas.drawCircle(pupil, 21, solid);
        canvas.drawCircle(pupil, 9.5, Paint()..color = ink);
      case FmsResultKind.error:
        canvas.drawPath(
          Path()
            ..moveTo(84, 14)
            ..lineTo(36, 14)
            ..lineTo(32, 56)
            ..cubicTo(40, 49, 50, 48, 58, 48)
            ..cubicTo(74, 48, 86, 60, 86, 76)
            ..cubicTo(86, 92, 73, 106, 56, 106)
            ..cubicTo(44, 106, 34, 101, 28, 92),
          pen,
        );
        for (final (Offset center, double turn) in <(Offset, double)>[
          (middle, at),
          (const Offset(244, 60), -at),
        ]) {
          final Paint tooth = Paint()
            ..color = ink
            ..strokeWidth = thick * 0.54
            ..strokeCap = StrokeCap.round;
          for (int i = 0; i < 8; i++) {
            final Offset way = Offset.fromDirection(
              (i / 8 + turn) * math.pi * 2,
            );
            canvas.drawLine(center + way * 35, center + way * 44, tooth);
          }
          canvas.drawCircle(center, 35, pen);
          canvas.drawCircle(center, 18, solid);
        }
      case FmsResultKind.offline:
        line(const [Offset(8, 60), Offset(52, 60)]);
        line(const [Offset(248, 60), Offset(292, 60)]);
        line(const [Offset(110, 46), Offset(126, 46)]);
        line(const [Offset(110, 74), Offset(126, 74)]);
        const Radius round = Radius.circular(28);
        for (final RRect half in <RRect>[
          RRect.fromLTRBAndCorners(
            52,
            32,
            110,
            88,
            topRight: round,
            bottomRight: round,
          ),
          RRect.fromLTRBAndCorners(
            184,
            32,
            248,
            88,
            topLeft: round,
            bottomLeft: round,
          ),
        ]) {
          canvas.drawRRect(half, solid);
          canvas.drawRRect(half, pen);
        }
      case FmsResultKind.success:
        final double ring = (at / 0.6).clamp(0, 1);
        canvas.drawCircle(middle, 52, solid);
        canvas.drawArc(
          Rect.fromCircle(center: middle, radius: 52),
          -math.pi / 2,
          math.pi * 2 * Curves.easeInOut.transform(ring),
          false,
          pen,
        );
        final double tick = ((at - 0.6) / 0.4).clamp(0, 1);
        if (tick == 0) return;
        final PathMetric way =
            (Path()
                  ..moveTo(127, 62)
                  ..lineTo(143, 78)
                  ..lineTo(174, 45))
                .computeMetrics()
                .first;
        canvas.drawPath(way.extractPath(0, way.length * tick), pen);
    }
  }

  @override
  bool shouldRepaint(_ResultPainter old) =>
      old.at != at || old.look != look || old.ink != ink || old.fill != fill;
}
