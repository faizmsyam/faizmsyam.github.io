import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu angka di antara batas aman dan batas bahaya.
class FmsGauge extends StatefulWidget {
  const FmsGauge({
    super.key,
    required this.title,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.unit = '',
    this.zones = const [],
    this.labels = const [],
    this.width,
  });

  final String title;
  final double value;
  final double min;
  final double max;
  final String unit;

  /// Batas antar zona, misalnya `[50, 80]`.
  final List<double> zones;

  /// Nama tiap zona.
  final List<String> labels;
  final double? width;

  @override
  State<FmsGauge> createState() => _FmsGaugeState();
}

class _FmsGaugeState extends State<FmsGauge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _at = AnimationController.unbounded(
    vsync: this,
    value: widget.min,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _go();
  }

  @override
  void didUpdateWidget(FmsGauge old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _go();
  }

  /// The needle is a spring: it shoots past, comes back, and settles.
  void _go() {
    final double value = widget.value.clamp(widget.min, widget.max);
    if (MediaQuery.disableAnimationsOf(context)) {
      _at.value = value;
      return;
    }
    _at.animateWith(
      SpringSimulation(
        SpringDescription(
          mass: 1,
          stiffness: 120,
          damping: FmsTokens.of(context).lively ? 9 : 24,
        ),
        _at.value,
        value,
        _at.velocity,
      ),
    );
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<double> stops = [widget.min, ...widget.zones, widget.max];
    final double value = widget.value.clamp(widget.min, widget.max);
    int zone = 0;
    for (int i = 0; i < stops.length - 1; i++) {
      if (value >= stops[i]) zone = i;
    }
    final String name = zone < widget.labels.length ? widget.labels[zone] : '';
    final double width = widget.width ?? fms.by(290, 230);
    double share(double v) =>
        ((v - widget.min) / (widget.max - widget.min)).clamp(0, 1);
    return Semantics(
      label: widget.title,
      value:
          '${fms.number(value)}${widget.unit}'
          '${name.isEmpty ? '' : ', $name'}',
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        child: AnimatedBuilder(
          animation: _at,
          builder: (BuildContext context, Widget? caption) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                size: Size(width, width * 0.57),
                painter: _GaugePainter(
                  at: (_at.value - widget.min) / (widget.max - widget.min),
                  stops: [for (final double s in stops) share(s)],
                  zone: zone,
                  colors: [
                    FmsTone.ok.of(c),
                    if (stops.length != 3) c.primary,
                    c.error,
                  ],
                  ink: c.onSurface,
                  back: c.surface,
                  thick: fms.by(20, 9),
                  round: !fms.corporate,
                ),
              ),
              Text.rich(
                TextSpan(
                  text: fms.number(
                    _at.value.clamp(widget.min, widget.max).round(),
                  ),
                  children: [
                    TextSpan(
                      text: widget.unit,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ],
                ),
                style: TextStyle(
                  color: c.onSurface,
                  fontSize: fms.text * fms.by(2.5, 1.8),
                  height: 1.15,
                  letterSpacing: -0.8,
                  fontWeight: fms.by(fms.heavy, fms.semi),
                ),
              ),
              caption!,
            ],
          ),
          child: Text.rich(
            TextSpan(
              text: name.isEmpty ? widget.title : '${widget.title}: ',
              children: [
                TextSpan(
                  text: name,
                  style: TextStyle(color: c.onSurface, fontWeight: fms.bold),
                ),
              ],
            ),
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: fms.by(fms.text, fms.text - 1),
            ),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.at,
    required this.stops,
    required this.zone,
    required this.colors,
    required this.ink,
    required this.back,
    required this.thick,
    required this.round,
  });

  final double at;
  final List<double> stops;
  final int zone;
  final List<Color> colors;
  final Color ink;
  final Color back;
  final double thick;
  final bool round;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 200;
    canvas.scale(s);
    const Offset middle = Offset(100, 100);
    final Rect ring = Rect.fromCircle(center: middle, radius: 80);
    final double gap = round ? 0.052 : 0.006;
    for (int i = 0; i < stops.length - 1; i++) {
      final double from = stops[i] + (i == 0 ? 0 : gap);
      final double to = stops[i + 1] - (i == stops.length - 2 ? 0 : gap);
      final Color color = colors[i.clamp(0, colors.length - 1)];
      canvas.drawArc(
        ring,
        math.pi * (1 + from),
        math.pi * math.max(0, to - from),
        false,
        Paint()
          ..color = i == zone ? color : color.withValues(alpha: 0.26)
          ..style = PaintingStyle.stroke
          ..strokeWidth = thick
          ..strokeCap = round ? StrokeCap.round : StrokeCap.butt,
      );
    }
    canvas
      ..save()
      ..translate(100, 100)
      ..rotate(math.pi * (at.clamp(-0.03, 1.03) - 0.5))
      ..drawPath(
        Path()
          ..moveTo(-3.5, 0)
          ..lineTo(-0.8, -62)
          ..lineTo(0.8, -62)
          ..lineTo(3.5, 0)
          ..close(),
        Paint()..color = ink,
      )
      ..restore()
      ..drawCircle(middle, 12, Paint()..color = back)
      ..drawCircle(middle, 9, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.at != at || old.zone != zone || old.ink != ink;
}
