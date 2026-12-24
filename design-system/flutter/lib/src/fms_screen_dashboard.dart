import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu angka di [FmsDashRange].
@immutable
class FmsDashFigure {
  const FmsDashFigure(
    this.label,
    this.value,
    this.change, {
    this.money = false,
    this.lowIsGood = false,
  });

  final String label;
  final int value;

  /// Naik atau turun dalam persen.
  final int change;
  final bool money;

  /// Lebih baik kalau turun, misalnya waktu tunggu.
  final bool lowIsGood;
}

/// Isi dashboard untuk satu rentang waktu.
@immutable
class FmsDashRange {
  const FmsDashRange({
    required this.label,
    required this.figures,
    required this.times,
    required this.now,
    required this.before,
    this.top = const {},
  });

  final String label;
  final List<FmsDashFigure> figures;

  /// Nama tiap titik di grafik.
  final List<String> times;
  final List<double> now;

  /// Rentang yang sama sebelumnya.
  final List<double> before;

  /// Produk terlaris dan jumlahnya.
  final Map<String, int> top;
}

/// Omzet, pesanan, grafik, dan hal yang perlu dilihat dalam satu layar.
class FmsDashboardScreen extends StatefulWidget {
  const FmsDashboardScreen({
    super.key,
    required this.title,
    required this.ranges,
    this.subtitle = '',
    this.alerts = const {},
    this.onAlert,
  });

  final String title;
  final String subtitle;
  final List<FmsDashRange> ranges;

  /// Judul dan penjelasannya.
  final Map<String, String> alerts;
  final ValueChanged<String>? onAlert;

  @override
  State<FmsDashboardScreen> createState() => _FmsDashboardScreenState();
}

class _FmsDashboardScreenState extends State<FmsDashboardScreen> {
  int _at = 0;
  int? _hover;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return ColoredBox(
      color: fms.by(c.surfaceContainerHighest, c.surface),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final bool wide = box.maxWidth >= 640;
            final double gap = wide ? 14 : 12;
            final Widget chart = _box(
              context,
              fms.say('Omzet', 'Revenue'),
              _chart(context, wide ? 250 : 170),
            );
            final Widget top = _box(
              context,
              fms.say('Produk terlaris', 'Best sellers'),
              _top(context),
            );
            final Widget todo = _box(
              context,
              fms.say('Perlu dilihat', 'Needs a look'),
              _todo(context),
            );
            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: box.maxWidth,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(wide ? 24 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap,
                    children: [
                      _head(context, wide),
                      _figures(context, wide),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: gap,
                          children: [
                            Expanded(flex: 3, child: chart),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: gap,
                                children: [
                                  top,
                                  if (widget.alerts.isNotEmpty) todo,
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        chart,
                        top,
                        if (widget.alerts.isNotEmpty) todo,
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _box(BuildContext context, String title, Widget child) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(fms.by(16, 14)),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(fms.boxRadius),
        border: fms.corporate ? Border.all(color: c.outlineVariant) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: TextStyle(
                color: c.onSurface,
                fontSize: fms.text + fms.by(1, 0),
                fontWeight: fms.bold,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _head(BuildContext context, bool wide) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final Widget title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            widget.title,
            style: TextStyle(
              color: c.onSurface,
              fontSize: fms.text * fms.by(1.6, 1.35),
              height: 1.2,
              letterSpacing: -0.4,
              fontWeight: fms.by(fms.heavy, fms.semi),
            ),
          ),
        ),
        if (widget.subtitle.isNotEmpty)
          Text(
            widget.subtitle,
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: fms.by(fms.text, fms.text - 1),
              height: 1.5,
            ),
          ),
      ],
    );
    final Widget choice = Container(
      padding: EdgeInsets.all(fms.by(4, 3)),
      decoration: BoxDecoration(
        color: fms.by(c.surface, c.surfaceContainerHighest),
        borderRadius: BorderRadius.circular(fms.buttonRadius + 4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < widget.ranges.length; i++)
            Semantics(
              inMutuallyExclusiveGroup: true,
              checked: i == _at,
              child: InkWell(
                onTap: () => setState(() {
                  _at = i;
                  _hover = null;
                }),
                borderRadius: BorderRadius.circular(fms.buttonRadius),
                child: AnimatedContainer(
                  duration: fms.time(200),
                  height: fms.buttonHeight - fms.by(8, 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: i == _at
                        ? fms.by(c.onSurface, c.surface)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(fms.buttonRadius),
                    border: i == _at && fms.corporate
                        ? Border.all(color: c.outlineVariant)
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      widget.ranges[i].label,
                      style: TextStyle(
                        color: i == _at
                            ? fms.by(c.surface, c.onSurface)
                            : c.onSurfaceVariant,
                        fontSize: fms.text - 1,
                        fontWeight: fms.semi,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 20,
      runSpacing: 12,
      children: [title, choice],
    );
  }

  Widget _figures(BuildContext context, bool wide) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<FmsDashFigure> figures = widget.ranges[_at].figures;
    Widget cell(int i) {
      final FmsDashFigure f = figures[i];
      final bool loud = i == 0 && !fms.corporate;
      final bool up = f.change > 0;
      final bool good = f.lowIsGood ? !up : up;
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: fms.by(16, 14),
          vertical: fms.by(14, 12),
        ),
        decoration: BoxDecoration(
          color: loud ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(fms.boxRadius),
          border: fms.corporate ? Border.all(color: c.outlineVariant) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              f.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: loud ? c.onPrimary : c.onSurfaceVariant,
                fontSize: fms.text - fms.by(1, 2),
              ),
            ),
            // One height for every card, also when a long amount shrinks.
            SizedBox(
              height: fms.by(34, 29),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: f.value.toDouble()),
                  duration: fms.time(520),
                  curve: Curves.easeOutCubic,
                  builder: (BuildContext context, double v, Widget? _) => Text(
                    '${f.money ? fms.say('Rp ', 'IDR ') : ''}'
                    '${fms.number(v.round())}',
                    style: TextStyle(
                      color: loud ? c.onPrimary : c.onSurface,
                      fontSize: fms.by(25, 21),
                      height: 1.35,
                      letterSpacing: -0.4,
                      fontWeight: fms.by(fms.heavy, fms.semi),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
            Text(
              '${up ? fms.say('Naik', 'Up') : fms.say('Turun', 'Down')} '
              '${f.change.abs()}%',
              style: TextStyle(
                color: loud
                    ? c.onPrimary
                    : (good ? FmsTone.ok : FmsTone.bad).of(c),
                fontSize: fms.text - 3,
                fontWeight: fms.by(fms.semi, FontWeight.w400),
              ),
            ),
          ],
        ),
      );
    }

    Widget row(int from, int to) => Row(
      spacing: 10,
      children: [
        for (int i = from; i < to; i++)
          i < figures.length
              ? Expanded(flex: wide && i == 0 ? 4 : 3, child: cell(i))
              : const Spacer(),
      ],
    );
    return wide
        ? row(0, figures.length)
        : Column(
            spacing: 10,
            children: [
              for (int i = 0; i < figures.length; i += 2) row(i, i + 2),
            ],
          );
  }

  Widget _chart(BuildContext context, double height) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsDashRange range = widget.ranges[_at];
    final double most = [...range.now, ...range.before].reduce(math.max);
    final int peak = range.now.indexOf(range.now.reduce(math.max));
    String said(int i) =>
        '${range.times[i]}, ${fms.say('Rp', 'IDR')} '
        '${fms.number(range.now[i])}';
    final int steps = (range.times.length / 6).ceil();
    return Semantics(
      image: true,
      label: '${fms.say('Paling ramai', 'Busiest')}: ${said(peak)}',
      excludeSemantics: true,
      child: Column(
        spacing: 6,
        children: [
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) {
              void at(double x) => setState(
                () => _hover = (x / box.maxWidth * (range.now.length - 1))
                    .round()
                    .clamp(0, range.now.length - 1),
              );
              return MouseRegion(
                onHover: (PointerHoverEvent e) => at(e.localPosition.dx),
                onExit: (_) => setState(() => _hover = null),
                child: GestureDetector(
                  onHorizontalDragUpdate: (DragUpdateDetails d) =>
                      at(d.localPosition.dx),
                  onHorizontalDragEnd: (_) => setState(() => _hover = null),
                  onTapDown: (TapDownDetails d) => at(d.localPosition.dx),
                  // Both curves bend into their new shape.
                  child: TweenAnimationBuilder<_Curves>(
                    tween: _CurvesTween(
                      end: _Curves(
                        _Curves.spread([
                          for (final double v in range.now) v / most,
                        ]),
                        _Curves.spread([
                          for (final double v in range.before) v / most,
                        ]),
                      ),
                    ),
                    duration: fms.time(520),
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext context, _Curves v, Widget? _) =>
                        CustomPaint(
                          size: Size(box.maxWidth, height),
                          painter: _DashChartPainter(
                            curves: v,
                            line: c.primary,
                            area: c.primaryContainer,
                            before: fms.edge(c),
                            ink: c.onSurface,
                            back: c.surface,
                            width: fms.by(4, 2),
                            at: _hover == null
                                ? null
                                : _hover! / (range.now.length - 1),
                            tip: _hover == null ? '' : said(_hover!),
                          ),
                        ),
                  ),
                ),
              );
            },
          ),
          // Each word sits at its own time; the first starts at the edge.
          SizedBox(
            height: 18,
            width: double.infinity,
            child: Stack(
              children: [
                for (int i = 0; i < range.times.length; i += steps)
                  Align(
                    alignment: Alignment(
                      2 * i / math.max(1, range.times.length - 1) - 1,
                      0,
                    ),
                    child: Text(
                      range.times[i],
                      style: TextStyle(color: c.onSurfaceVariant, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _top(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final Map<String, int> top = widget.ranges[_at].top;
    final int most = top.values.fold(1, math.max);
    final TextStyle text = TextStyle(
      color: c.onSurface,
      fontSize: fms.by(fms.text, fms.text - 1),
      height: 1.5,
    );
    return Column(
      spacing: fms.by(11, 9),
      children: [
        for (final MapEntry<String, int> e in top.entries)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Row(
                children: [
                  Expanded(child: Text(e.key, style: text)),
                  Text(
                    fms.number(e.value),
                    style: text.copyWith(fontWeight: fms.bold),
                  ),
                ],
              ),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: e.value / most),
                duration: fms.time(520),
                curve: fms.spring,
                builder: (BuildContext context, double v, Widget? _) =>
                    FractionallySizedBox(
                      widthFactor: v.clamp(0, 1),
                      child: Container(
                        height: fms.by(8, 5),
                        decoration: BoxDecoration(
                          color: c.primary,
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _todo(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<MapEntry<String, String>> list = widget.alerts.entries.toList();
    return Column(
      children: [
        for (int i = 0; i < list.length; i++)
          InkWell(
            onTap: () => widget.onAlert?.call(list[i].key),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: i == 0 ? 0 : 10,
                bottom: i == list.length - 1 ? 0 : 10,
              ),
              decoration: BoxDecoration(
                border: i == 0
                    ? null
                    : Border(top: BorderSide(color: c.outlineVariant)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    list[i].key,
                    style: TextStyle(
                      color: c.onSurface,
                      fontSize: fms.by(fms.text, fms.text - 1),
                      fontWeight: fms.bold,
                    ),
                  ),
                  Text(
                    list[i].value,
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: fms.text - fms.by(1, 2),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Dua garis dengan jumlah titik yang sama, supaya bisa berubah bentuk.
@immutable
class _Curves {
  const _Curves(this.now, this.before);

  final List<double> now;
  final List<double> before;

  static const int steps = 132;

  /// A smooth curve that never rises above or dips below the numbers.
  static List<double> spread(List<double> list) {
    final int last = list.length - 1;
    double rise(int i) => list[i + 1] - list[i];
    final List<double> lean = [
      for (int i = 0; i <= last; i++)
        _lean(rise(math.max(0, i - 1)), rise(math.min(last - 1, i))),
    ];
    return [
      for (int n = 0; n <= steps; n++)
        _at(
          list,
          lean,
          n / steps * last,
          math.min(last - 1, n * last ~/ steps),
        ),
    ];
  }

  static double _lean(double a, double b) =>
      a * b > 0 ? 2 * a * b / (a + b) : 0;

  static double _at(List<double> list, List<double> lean, double at, int i) {
    final double t = at - i;
    final double t2 = t * t;
    final double t3 = t2 * t;
    return (2 * t3 - 3 * t2 + 1) * list[i] +
        (t3 - 2 * t2 + t) * lean[i] +
        (3 * t2 - 2 * t3) * list[i + 1] +
        (t3 - t2) * lean[i + 1];
  }
}

class _CurvesTween extends Tween<_Curves> {
  _CurvesTween({super.end});

  @override
  _Curves lerp(double t) {
    List<double> mix(List<double> a, List<double> b) => [
      for (int i = 0; i < b.length; i++) a[i] + (b[i] - a[i]) * t,
    ];
    return _Curves(mix(begin!.now, end!.now), mix(begin!.before, end!.before));
  }
}

class _DashChartPainter extends CustomPainter {
  const _DashChartPainter({
    required this.curves,
    required this.line,
    required this.area,
    required this.before,
    required this.ink,
    required this.back,
    required this.width,
    required this.at,
    required this.tip,
  });

  final _Curves curves;
  final Color line;
  final Color area;
  final Color before;
  final Color ink;
  final Color back;
  final double width;
  final double? at;
  final String tip;

  @override
  void paint(Canvas canvas, Size size) {
    double y(double v) => size.height * (0.97 - v * 0.88);
    Path path(List<double> list) {
      final Path p = Path()..moveTo(0, y(list.first));
      for (int i = 1; i < list.length; i++) {
        p.lineTo(size.width * i / (list.length - 1), y(list[i]));
      }
      return p;
    }

    final Path now = path(curves.now);
    canvas.drawPath(
      Path.from(now)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = area,
    );
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final PathMetric m in path(curves.before).computeMetrics()) {
      for (double x = 0; x < m.length; x += 8) {
        canvas.drawPath(
          m.extractPath(x, x + 3),
          stroke
            ..color = before
            ..strokeWidth = 1.5,
        );
      }
    }
    canvas.drawPath(
      now,
      stroke
        ..color = line
        ..strokeWidth = width,
    );
    if (at == null) return;
    final double x = size.width * at!;
    final double dot = y(curves.now[(at! * _Curves.steps).round()]);
    canvas
      ..drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        Paint()
          ..color = before
          ..strokeWidth = 2,
      )
      ..drawCircle(Offset(x, dot), 8, Paint()..color = back)
      ..drawCircle(Offset(x, dot), 5, Paint()..color = ink);
    final TextPainter text = TextPainter(
      text: TextSpan(
        text: tip,
        style: TextStyle(
          color: back,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final double left = (x - text.width / 2 - 10).clamp(
      0,
      math.max(0, size.width - text.width - 20),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, -6, text.width + 20, text.height + 10),
        const Radius.circular(7),
      ),
      Paint()..color = ink,
    );
    text
      ..paint(canvas, Offset(left + 10, -1))
      ..dispose();
  }

  @override
  bool shouldRepaint(_DashChartPainter old) =>
      old.curves != curves || old.at != at || old.line != line;
}
