import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu potongan di [FmsDonutChart].
@immutable
class FmsSlice {
  const FmsSlice(this.label, this.value);

  final String label;
  final double value;
}

/// Pembagian dari satu total. Potongan yang ditunjuk membesar.
class FmsDonutChart extends StatefulWidget {
  const FmsDonutChart({
    super.key,
    required this.title,
    required this.slices,
    this.unit = '',
    this.size = 160,
  });

  final String title;

  /// Paling banyak lima, diurutkan dari yang terbesar.
  final List<FmsSlice> slices;
  final String unit;
  final double size;

  @override
  State<FmsDonutChart> createState() => _FmsDonutChartState();
}

class _FmsDonutChartState extends State<FmsDonutChart>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);

  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  int? _kept; // stays until it is tapped again
  int? _over;

  double get _total =>
      widget.slices.fold(0, (double sum, FmsSlice s) => sum + s.value);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_draw.isAnimating || _draw.isCompleted) return;
    MediaQuery.disableAnimationsOf(context) ? _draw.value = 1 : _draw.forward();
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  List<Color> _colors(ColorScheme c) {
    Color mix(Color a, double t) => Color.lerp(c.surface, a, t)!;
    final Color rest = mix(c.onSurfaceVariant, 0.55);
    return _fms.corporate
        ? [
            c.primary,
            mix(c.primary, 0.62),
            mix(c.primary, 0.32),
            rest,
            mix(c.onSurface, 0.75),
          ]
        : [
            c.primary,
            c.onSurface,
            c.onPrimaryContainer,
            rest,
            mix(c.onPrimaryContainer, 0.45),
          ];
  }

  int? _hit(Offset at) {
    final Offset from = at - Offset(widget.size / 2, widget.size / 2);
    final double r = from.distance / (widget.size / 2);
    if (r < 0.6 || r > 1.05) return null;
    double turn =
        (from.direction + math.pi / 2) % (2 * math.pi) / (2 * math.pi);
    for (final (int i, FmsSlice slice) in widget.slices.indexed) {
      turn -= slice.value / _total;
      if (turn < 0) return i;
    }
    return null;
  }

  void _keep(int? i) => setState(() => _kept = _kept == i ? null : i);

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<Color> colors = _colors(c);
    final int? on = _over ?? _kept;
    String percent(FmsSlice s) => '${(s.value / _total * 100).round()}%';

    final Widget ring = MouseRegion(
      onHover: (event) => setState(() => _over = _hit(event.localPosition)),
      onExit: (_) => setState(() => _over = null),
      child: GestureDetector(
        onTapUp: (TapUpDetails d) => _keep(_hit(d.localPosition)),
        child: SizedBox.square(
          dimension: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ExcludeSemantics(
                child: AnimatedBuilder(
                  animation: _draw,
                  builder: (BuildContext context, Widget? child) =>
                      TweenAnimationBuilder<double>(
                        key: ValueKey<int?>(on),
                        tween: Tween<double>(begin: 0, end: 1),
                        duration: _fms.duration,
                        curve: _fms.spring,
                        builder:
                            (BuildContext context, double t, Widget? child) =>
                                CustomPaint(
                                  size: Size.square(widget.size),
                                  painter: _DonutPainter(
                                    parts: [
                                      for (final FmsSlice s in widget.slices)
                                        s.value / _total,
                                    ],
                                    colors: colors,
                                    drawn: _draw.value,
                                    on: on,
                                    swell: _fms.by(0.1 * t, 0),
                                    width: _fms.by(0.3, 0.22),
                                  ),
                                ),
                      ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    on == null
                        ? _fms.number(_total)
                        : percent(widget.slices[on]),
                    style: TextStyle(
                      color: c.onSurface,
                      fontSize: _fms.font(28),
                      height: 1.1,
                      fontWeight: _fms.by(_fms.heavy, _fms.semi),
                    ),
                  ),
                  Text(
                    on == null ? widget.unit : widget.slices[on].label,
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.text - 3,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    final Widget list = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (int i, FmsSlice slice) in widget.slices.indexed)
          MouseRegion(
            onEnter: (_) => setState(() => _over = i),
            onExit: (_) => setState(() => _over = null),
            child: MergeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: i == on ? c.surfaceContainerHighest : null,
                  borderRadius: BorderRadius.circular(_fms.buttonRadius),
                ),
                child: FmsRow(
                  height: _fms.buttonHeight - 10,
                  onTap: () => _keep(i),
                  leading: Container(
                    width: _fms.by(13, 10),
                    height: _fms.by(13, 10),
                    decoration: BoxDecoration(
                      color: colors[i % colors.length],
                      borderRadius: BorderRadius.circular(_fms.by(4, 2)),
                    ),
                  ),
                  trailing: Text(
                    percent(slice),
                    style: TextStyle(fontWeight: _fms.by(_fms.bold, _fms.semi)),
                  ),
                  child: Text(
                    slice.label,
                    style: const TextStyle(fontWeight: FontWeight.w400),
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) => Column(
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
          const SizedBox(height: 10),
          if (box.maxWidth < widget.size + 180) ...[
            Center(child: ring),
            const SizedBox(height: 10),
            list,
          ] else
            Row(
              spacing: 24,
              children: [
                ring,
                Expanded(child: list),
              ],
            ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.parts,
    required this.colors,
    required this.drawn,
    required this.on,
    required this.swell,
    required this.width,
  });

  final List<double> parts;
  final List<Color> colors;
  final double drawn;
  final int? on;
  final double swell;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final double half = size.width / 2;
    final double thick = half * width;
    final double r = half - thick / 2 - half * 0.04;
    const double gap = 0.035;
    double from = 0;
    for (final (int i, double part) in parts.indexed) {
      final double shown = ((drawn - from) / part).clamp(0, 1) * part;
      if (shown > 0) {
        canvas.drawArc(
          Rect.fromCircle(center: Offset(half, half), radius: r),
          (from * 2 - 0.5) * math.pi + gap / 2,
          math.max(0.01, shown * 2 * math.pi - gap),
          false,
          Paint()
            ..color = colors[i % colors.length].withValues(
              alpha: on == null || on == i ? 1 : 0.38,
            )
            ..style = PaintingStyle.stroke
            ..strokeWidth = thick + (on == i ? half * swell : 0),
        );
      }
      from += part;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.drawn != drawn || old.on != on || old.swell != swell;
}
