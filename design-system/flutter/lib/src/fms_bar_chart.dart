import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Bar chart with one highlighted bar and its value written large.
class FmsBarChart extends StatefulWidget {
  const FmsBarChart({
    super.key,
    required this.title,
    required this.values,
    required this.labels,
    this.unit = '',
    this.max,
    this.height = 170,
    this.radius = 14,
  });

  final String title;
  final List<double> values;
  final List<String> labels;
  final String unit;

  /// Top of the scale. Set it when two charts must share one scale.
  final double? max;
  final double height;
  final double radius;

  @override
  State<FmsBarChart> createState() => _FmsBarChartState();
}

class _FmsBarChartState extends State<FmsBarChart> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  late int _picked = widget.values.indexOf(widget.values.reduce(math.max));

  String _write(int i) {
    final double value = widget.values[i];
    final String number = value == value.roundToDouble()
        ? '${value.round()}'
        : '$value';
    return '$number ${widget.unit}'.trim();
  }

  Widget _bar(int i, double top, ColorScheme c) {
    final bool on = i == _picked;
    final double target = (widget.values[i] / top).clamp(0.0, 1.0);

    // The whole column is the hit area; the bar itself stays slim.
    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        label: '${widget.labels[i]}, ${_write(i)}',
        excludeSemantics: true,
        onTap: () => setState(() => _picked = i),
        child: MouseRegion(
          onEnter: (_) => setState(() => _picked = i),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _picked = i),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: widget.height,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: target),
                      duration: Duration(milliseconds: 450 + i * 45),
                      curve: _spring,
                      builder: (BuildContext context, double t, _) =>
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 30,
                            height: math.max(0, widget.height * 0.92 * t),
                            decoration: BoxDecoration(
                              color: on
                                  ? c.primary
                                  : Color.alphaBlend(
                                      c.onPrimaryContainer.withValues(
                                        alpha: 0.32,
                                      ),
                                      c.surface,
                                    ),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(
                                  math.min(8, widget.radius),
                                ),
                              ),
                            ),
                          ),
                    ),
                  ),
                ),
                Container(height: 2, color: c.outlineVariant),
                const SizedBox(height: 8),
                Text(
                  widget.labels[i],
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.2),
                  style: TextStyle(
                    color: on ? c.onSurface : c.onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.values.length == widget.labels.length);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double top = widget.max ?? widget.values.reduce(math.max);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: TextStyle(
            color: c.onSurfaceVariant,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          '${_write(_picked)}, ${widget.labels[_picked]}',
          style: TextStyle(
            color: c.onSurface,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (int i = 0; i < widget.values.length; i++) _bar(i, top, c),
          ],
        ),
      ],
    );
  }
}
