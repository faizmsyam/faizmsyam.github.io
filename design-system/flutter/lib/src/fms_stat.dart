import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Headline number with a trend line. Touch the line to read one point.
class FmsStatCard extends StatefulWidget {
  const FmsStatCard({
    super.key,
    required this.label,
    required this.values,
    required this.labels,
    required this.format,
    this.delta,
    this.radius,
  });

  final String label;
  final List<double> values;
  final List<String> labels;
  final String Function(double value) format;
  final String? delta;
  final double? radius;

  @override
  State<FmsStatCard> createState() => _FmsStatCardState();
}

class _FmsStatCardState extends State<FmsStatCard>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const Color _success = Color(0xFF16794A);

  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();
  int? _picked;

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  void _pick(double dx, double width) {
    final int last = widget.values.length - 1;
    final double t = ((dx - 20) / (width - 40)).clamp(0.0, 1.0);
    setState(() => _picked = (t * last).round());
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.values.length == widget.labels.length);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double total = widget.values.fold(0, (double a, double b) => a + b);
    final int? picked = _picked;
    final String? delta = widget.delta;
    final Color up = c.brightness == Brightness.dark
        ? const Color(0xFF5FD697)
        : _success;

    return Semantics(
      container: true,
      label: '${widget.label}, ${widget.format(total)}, ${delta ?? ''}',
      excludeSemantics: true,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(_radius + 8),
          border: Border.all(color: c.outlineVariant, width: _fms.line),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                _fms.boxPad + _fms.by(2, 0),
                _fms.boxPad,
                _fms.boxPad + _fms.by(2, 0),
                0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    picked == null ? widget.label : widget.labels[picked],
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.font(15),
                      fontWeight: _fms.semi,
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _draw,
                    builder: (BuildContext context, _) {
                      final double t = Curves.easeOutQuart.transform(
                        _draw.value,
                      );
                      return FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.format(
                            picked == null ? total * t : widget.values[picked],
                          ),
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: _fms.font(38),
                            fontWeight: _fms.heavy,
                            letterSpacing: -1.2,
                          ),
                        ),
                      );
                    },
                  ),
                  if (delta != null)
                    Row(
                      children: [
                        Icon(Icons.arrow_upward_rounded, size: 17, color: up),
                        const SizedBox(width: 4),
                        Text(
                          delta,
                          style: TextStyle(
                            color: up,
                            fontSize: _fms.font(15),
                            fontWeight: _fms.bold,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) {
                return MouseRegion(
                  onHover: (e) => _pick(e.localPosition.dx, box.maxWidth),
                  onExit: (_) => setState(() => _picked = null),
                  child: GestureDetector(
                    onHorizontalDragUpdate: (DragUpdateDetails d) =>
                        _pick(d.localPosition.dx, box.maxWidth),
                    onHorizontalDragEnd: (_) => setState(() => _picked = null),
                    onTapDown: (TapDownDetails d) =>
                        _pick(d.localPosition.dx, box.maxWidth),
                    onTapUp: (_) => setState(() => _picked = null),
                    child: CustomPaint(
                      size: Size(box.maxWidth, 100),
                      painter: _TrendPainter(
                        values: widget.values,
                        progress: _draw,
                        picked: picked ?? widget.values.length - 1,
                        line: c.onPrimaryContainer,
                        fill: c.primaryContainer,
                        ring: c.surface,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.values,
    required this.progress,
    required this.picked,
    required this.line,
    required this.fill,
    required this.ring,
  }) : super(repaint: progress);

  final List<double> values;
  final Animation<double> progress;
  final int picked;
  final Color line;
  final Color fill;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final double low = values.reduce(math.min) * 0.8;
    final double high = values.reduce(math.max);
    final double step = (size.width - 40) / (values.length - 1);
    Offset at(int i) => Offset(
      20 + step * i,
      size.height - 16 - (values[i] - low) / (high - low) * 68,
    );

    final Path trend = Path()..moveTo(at(0).dx, at(0).dy);
    for (int i = 1; i < values.length; i++) {
      final Offset a = at(i - 1);
      final Offset b = at(i);
      final double mid = (a.dx + b.dx) / 2;
      trend.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    final Path area = Path.from(trend)
      ..lineTo(size.width, at(values.length - 1).dy)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, at(0).dy)
      ..close();

    // Uncover the chart from left to right.
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTWH(
          0,
          0,
          size.width * Curves.easeInOutCubic.transform(progress.value),
          size.height,
        ),
      )
      ..drawPath(area, Paint()..color = fill)
      ..drawPath(
        trend,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
    if (progress.value < 1) return;
    canvas
      ..drawCircle(at(picked), 7.5, Paint()..color = ring)
      ..drawCircle(at(picked), 5, Paint()..color = line);
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.picked != picked || old.values != values || old.line != line;
}
