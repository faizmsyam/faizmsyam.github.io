import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Grafik garis dengan pembanding periode lalu. Geser untuk membaca angkanya.
class FmsLineChart extends StatefulWidget {
  const FmsLineChart({
    super.key,
    required this.title,
    required this.labels,
    required this.values,
    this.compare,
    this.names = const ['', ''],
    this.format,
    this.height = 210,
  });

  final String title;
  final List<String> labels;
  final List<double> values;

  /// Garis pembanding, sepanjang [values].
  final List<double>? compare;

  /// Nama garis utama dan pembandingnya.
  final List<String> names;
  final String Function(double value)? format;
  final double height;

  @override
  State<FmsLineChart> createState() => _FmsLineChartState();
}

class _FmsLineChartState extends State<FmsLineChart>
    with TickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);

  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  late final AnimationController _move = AnimationController.unbounded(
    vsync: this,
    value: widget.values.length - 1,
  );
  final FocusNode _focus = FocusNode();
  late int _at = widget.values.length - 1;
  bool _reading = false;

  String _text(double v) => widget.format?.call(v) ?? _fms.number(v);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_draw.isAnimating || _draw.isCompleted) return;
    MediaQuery.disableAnimationsOf(context) ? _draw.value = 1 : _draw.forward();
  }

  @override
  void dispose() {
    _draw.dispose();
    _move.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _read(int i, {bool reading = true}) {
    final int to = i.clamp(0, widget.values.length - 1);
    if (to == _at && reading == _reading) return;
    setState(() {
      _at = to;
      _reading = reading;
    });
    _move.animateTo(
      to.toDouble(),
      duration: _fms.lively ? _fms.time(260) : const Duration(milliseconds: 1),
      curve: _fms.spring,
    );
  }

  void _touch(double x, double width) => _read(
    ((x - _ChartPainter.left) /
            (width - _ChartPainter.left - _ChartPainter.right) *
            (widget.values.length - 1))
        .round(),
  );

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final int step = event.logicalKey == LogicalKeyboardKey.arrowRight
        ? 1
        : event.logicalKey == LogicalKeyboardKey.arrowLeft
        ? -1
        : 0;
    if (step == 0) return KeyEventResult.ignored;
    _read(_at + step);
    return KeyEventResult.handled;
  }

  Widget _legend(String name, String value, {required bool main}) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 7,
      children: [
        CustomPaint(
          size: const Size(18, 3),
          painter: _KeyPainter(
            main ? _fms.by(c.onSurface, c.primary) : c.onSurfaceVariant,
            main ? _fms.by(3, 2) : 2,
            dashed: !main,
          ),
        ),
        Text(name, style: TextStyle(color: c.onSurfaceVariant)),
        Text(
          value,
          style: TextStyle(
            color: c.onSurface,
            fontWeight: _fms.by(_fms.bold, _fms.semi),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double value = widget.values[_at];
    final double? past = widget.compare?[_at];
    final double change = past == null || past == 0
        ? 0
        : (value / past - 1) * 100;
    String said(int i) {
      final int n = i.clamp(0, widget.values.length - 1);
      return [
        widget.labels[n],
        '${widget.names.first} ${_text(widget.values[n])}',
        if (widget.compare != null)
          '${widget.names.last} ${_text(widget.compare![n])}',
      ].join(', ');
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: TextStyle(
            color: c.onSurface,
            fontSize: _fms.by(_fms.text + 2, _fms.text),
            fontWeight: _fms.by(_fms.heavy, _fms.semi),
          ),
        ),
        const SizedBox(height: 4),
        DefaultTextStyle.merge(
          style: TextStyle(fontSize: _fms.text - 2),
          child: Wrap(
            spacing: 18,
            children: [
              _legend(widget.names.first, _text(value), main: true),
              if (past != null)
                _legend(widget.names.last, _text(past), main: false),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Semantics(
          slider: true,
          label: widget.title,
          value: said(_at),
          increasedValue: said(_at + 1),
          decreasedValue: said(_at - 1),
          onIncrease: () => _read(_at + 1),
          onDecrease: () => _read(_at - 1),
          child: ExcludeSemantics(
            child: Focus(
              focusNode: _focus,
              onKeyEvent: _key,
              onFocusChange: (bool on) => setState(() => _reading = on),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints box) {
                  final double width = box.maxWidth;
                  return MouseRegion(
                    onHover: (PointerHoverEvent e) =>
                        _touch(e.localPosition.dx, width),
                    onExit: (_) =>
                        _read(widget.values.length - 1, reading: false),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (TapDownDetails d) =>
                          _touch(d.localPosition.dx, width),
                      onHorizontalDragUpdate: (DragUpdateDetails d) =>
                          _touch(d.localPosition.dx, width),
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_draw, _move]),
                        builder: (BuildContext context, Widget? child) =>
                            CustomPaint(
                              size: Size(width, widget.height),
                              painter: _ChartPainter(
                                labels: widget.labels,
                                values: widget.values,
                                compare: widget.compare,
                                fms: _fms,
                                colors: c,
                                drawn: Curves.easeInOut.transform(_draw.value),
                                at: _move.value,
                                note: _reading
                                    ? [
                                        '${widget.labels[_at]}, ${_text(value)}',
                                        if (past != null)
                                          '${change < 0 ? '\u2212' : '+'}${_fms.number(change.abs(), decimals: 1)}% ${_fms.say('dari', 'from')} ${widget.names.last}',
                                      ]
                                    : const [],
                                font: DefaultTextStyle.of(context)
                                    .style
                                    .fontFamily,
                              ),
                            ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _KeyPainter extends CustomPainter {
  const _KeyPainter(this.color, this.width, {required this.dashed});

  final Color color;
  final double width;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint pen = Paint()
      ..color = color
      ..strokeWidth = width;
    final double y = size.height / 2;
    if (!dashed) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
      return;
    }
    for (double x = 0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, y), Offset(x + 4, y), pen);
    }
  }

  @override
  bool shouldRepaint(_KeyPainter old) => old.color != color;
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter({
    required this.labels,
    required this.values,
    required this.compare,
    required this.fms,
    required this.colors,
    required this.drawn,
    required this.at,
    required this.note,
    required this.font,
  });

  static const double left = 40;
  static const double right = 12;
  static const double top = 10;
  static const double bottom = 26;

  final List<String> labels;
  final List<double> values;
  final List<double>? compare;
  final FmsTokens fms;
  final ColorScheme colors;

  /// How much of the main line is on screen, from 0 to 1.
  final double drawn;

  /// Position of the marker. It rests between two points while it moves.
  final double at;
  final List<String> note;
  final String? font;

  /// Round steps for the axis: 1, 2, 2.5 or 5 times a power of ten.
  double get _step {
    final double most = [...values, ...?compare].reduce(math.max);
    final double rough = math.max(most, 1e-9) / 4;
    final double power = math
        .pow(10, (math.log(rough) / math.ln10).floor())
        .toDouble();
    return [
      1,
      2,
      2.5,
      5,
      10,
    ].map((num n) => n * power).firstWhere((double n) => n >= rough);
  }

  /// A curve that never swings past its own points (monotone cubic).
  Path _curve(List<Offset> p) {
    final List<double> slope = [
      for (int i = 1; i < p.length; i++)
        (p[i].dy - p[i - 1].dy) / (p[i].dx - p[i - 1].dx),
    ];
    double lean(int i) {
      if (i == 0) return slope.first;
      if (i == p.length - 1) return slope.last;
      final double a = slope[i - 1];
      final double b = slope[i];
      return a * b <= 0 ? 0 : 2 * a * b / (a + b);
    }

    final Path path = Path()..moveTo(p.first.dx, p.first.dy);
    for (int i = 1; i < p.length; i++) {
      final double third = (p[i].dx - p[i - 1].dx) / 3;
      path.cubicTo(
        p[i - 1].dx + third,
        p[i - 1].dy + lean(i - 1) * third,
        p[i].dx - third,
        p[i].dy - lean(i) * third,
        p[i].dx,
        p[i].dy,
      );
    }
    return path;
  }

  TextPainter _write(
    String text,
    Color color, {
    double? size,
    FontWeight? bold,
  }) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        color: color,
        fontFamily: font,
        fontSize: size ?? fms.text - 4,
        fontWeight: bold,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final double step = _step;
    final double most = [...values, ...?compare].reduce(math.max);
    final double high = (most / step).ceil() * step;
    final double floor = size.height - bottom;
    double x(double i) =>
        left + i / math.max(1, values.length - 1) * (size.width - left - right);
    double y(double v) => floor - v / high * (floor - top);

    final Paint grid = Paint()
      ..color = colors.outlineVariant
      ..strokeWidth = 1;
    for (double mark = 0; mark <= high + step / 2; mark += step) {
      canvas.drawLine(
        Offset(left, y(mark)),
        Offset(size.width - right, y(mark)),
        grid,
      );
      final TextPainter text = _write(
        fms.number(mark, decimals: step < 1 ? 1 : 0),
        colors.onSurfaceVariant,
      );
      text.paint(
        canvas,
        Offset(left - 9 - text.width, y(mark) - text.height / 2),
      );
    }
    final int every = math.max(
      1,
      (labels.length / math.max(1, (size.width - left) ~/ 42)).ceil(),
    );
    for (int i = labels.length - 1; i >= 0; i -= every) {
      final TextPainter text = _write(labels[i], colors.onSurfaceVariant);
      text.paint(
        canvas,
        Offset(x(i.toDouble()) - text.width / 2, size.height - text.height),
      );
    }

    List<Offset> points(List<double> list) => [
      for (int i = 0; i < list.length; i++) Offset(x(i.toDouble()), y(list[i])),
    ];
    final Color ink = fms.by(colors.onSurface, colors.primary);
    final Path line = _curve(points(values));
    canvas.drawPath(
      Path.from(line)
        ..lineTo(size.width - right, floor)
        ..lineTo(left, floor)
        ..close(),
      Paint()
        ..color = colors.primary.withValues(alpha: fms.by(0.24, 0.1) * drawn),
    );
    if (compare != null) {
      final Paint pen = Paint()
        ..color = colors.onSurfaceVariant
        ..style = PaintingStyle.stroke
        ..strokeWidth = fms.by(2, 1.5)
        ..strokeCap = fms.by(StrokeCap.round, StrokeCap.butt);
      for (final metric in _curve(points(compare!)).computeMetrics()) {
        for (double d = 0; d < metric.length; d += fms.by(6, 8)) {
          canvas.drawPath(metric.extractPath(d, d + fms.by(1, 4)), pen);
        }
      }
    }
    for (final metric in line.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * drawn),
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = fms.by(3, 2)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    if (drawn < 1) return;

    // The marker, and while reading also a rule with the numbers.
    final double spot = at.clamp(0, values.length - 1);
    double between(List<double> list) {
      final int a = spot.floor();
      final int b = math.min(a + 1, list.length - 1);
      return list[a] + (list[b] - list[a]) * (spot - a);
    }

    final Offset p = Offset(x(spot), y(between(values)));
    if (note.isNotEmpty) {
      canvas.drawLine(
        Offset(p.dx, top),
        Offset(p.dx, floor),
        Paint()..color = colors.onSurface.withValues(alpha: 0.5),
      );
      if (compare != null) {
        final Offset q = Offset(p.dx, y(between(compare!)));
        canvas
          ..drawCircle(q, 5, Paint()..color = colors.onSurfaceVariant)
          ..drawCircle(q, 3, Paint()..color = colors.surface);
      }
    }
    final double r = fms.by(7.5, 5);
    canvas
      ..drawCircle(p, r, Paint()..color = ink)
      ..drawCircle(
        p,
        r - fms.by(3, 2),
        Paint()..color = fms.by(colors.primary, colors.surface),
      );
    if (note.isEmpty) return;
    final List<TextPainter> lines = [
      for (final (int i, String text) in note.indexed)
        _write(
          text,
          colors.surface.withValues(alpha: i == 0 ? 1 : 0.78),
          size: fms.text - 2,
          bold: i == 0 ? fms.bold : null,
        ),
    ];
    final double w =
        lines.map((TextPainter t) => t.width).reduce(math.max) + 24;
    final double h = lines.fold<double>(
      16,
      (double sum, TextPainter t) => sum + t.height,
    );
    // Beside the point, on the side with more room.
    final Offset box = Offset(
      p.dx > size.width / 2 ? p.dx - w - 16 : p.dx + 16,
      math.max(0, p.dy - h - 6),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        box & Size(w, h),
        Radius.circular(fms.by(fms.buttonRadius, 4)),
      ),
      Paint()..color = colors.onSurface,
    );
    double down = box.dy + 8;
    for (final TextPainter text in lines) {
      text.paint(canvas, Offset(box.dx + 12, down));
      down += text.height;
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) => true;
}
