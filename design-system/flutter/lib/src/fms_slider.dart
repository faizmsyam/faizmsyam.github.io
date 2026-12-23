import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Slider with a value bubble that leans against the direction of travel.
class FmsSlider extends StatefulWidget {
  const FmsSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.unit = '',
    this.radius = 14,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final String unit;
  final double radius;

  @override
  State<FmsSlider> createState() => _FmsSliderState();
}

class _FmsSliderState extends State<FmsSlider> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _thumb = 34;

  Timer? _rest;
  double _tilt = 0;
  bool _down = false;

  @override
  void dispose() {
    _rest?.cancel();
    super.dispose();
  }

  void _moveTo(double dx, double width) {
    final double t = ((dx - _thumb / 2) / (width - _thumb)).clamp(0.0, 1.0);
    final double next = widget.min + (widget.max - widget.min) * t;
    final double range = widget.max - widget.min;
    setState(() {
      _tilt = ((widget.value - next) / range * 8).clamp(-1.0, 1.0) * 0.07;
    });
    _rest?.cancel();
    _rest = Timer(const Duration(milliseconds: 70), () {
      if (mounted) setState(() => _tilt = 0);
    });
    widget.onChanged(next);
  }

  double _nudged(int dir) {
    final double step = (widget.max - widget.min) / 20;
    return (widget.value + step * dir).clamp(widget.min, widget.max);
  }

  String _label(double value) => '${value.round()} ${widget.unit}'.trim();

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String text = _label(widget.value);
    final double t = ((widget.value - widget.min) / (widget.max - widget.min))
        .clamp(0.0, 1.0);

    return Semantics(
      slider: true,
      value: text,
      increasedValue: _label(_nudged(1)),
      decreasedValue: _label(_nudged(-1)),
      onIncrease: () => widget.onChanged(_nudged(1)),
      onDecrease: () => widget.onChanged(_nudged(-1)),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double width = box.maxWidth;
          final double center = _thumb / 2 + (width - _thumb) * t;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (DragStartDetails d) {
              setState(() => _down = true);
              _moveTo(d.localPosition.dx, width);
            },
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                _moveTo(d.localPosition.dx, width),
            onHorizontalDragEnd: (_) => setState(() => _down = false),
            onTapDown: (TapDownDetails d) => _moveTo(d.localPosition.dx, width),
            child: SizedBox(
              width: width,
              height: 96,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 66,
                    height: 14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.outlineVariant,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 66,
                    width: center,
                    height: 14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                  Positioned(
                    left: center - _thumb / 2,
                    top: 56,
                    child: AnimatedScale(
                      scale: _down ? 1.18 : 1,
                      duration: const Duration(milliseconds: 300),
                      curve: _spring,
                      child: Container(
                        width: _thumb,
                        height: _thumb,
                        decoration: BoxDecoration(
                          color: c.surface,
                          border: Border.all(color: c.primary, width: 5),
                          borderRadius: BorderRadius.circular(
                            (widget.radius * 1.2).clamp(7.0, 17.0),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: center,
                    top: 8,
                    child: FractionalTranslation(
                      translation: const Offset(-0.5, 0),
                      child: AnimatedRotation(
                        turns: _tilt,
                        alignment: const Alignment(0, 2),
                        duration: const Duration(milliseconds: 400),
                        curve: _spring,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: c.onSurface,
                            borderRadius: BorderRadius.circular(widget.radius),
                          ),
                          child: Text(
                            text,
                            style: TextStyle(
                              color: c.surface,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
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
