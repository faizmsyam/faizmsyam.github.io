import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Batas bawah dan atas dalam satu rel, dengan grafik kecil di atasnya.
class FmsRangeSlider extends StatefulWidget {
  const FmsRangeSlider({
    super.key,
    required this.label,
    required this.values,
    required this.onChanged,
    this.min = 0,
    required this.max,
    this.step = 1,
    this.minGap = 0,
    this.format,
    this.bars = const [],
  });

  final String label;
  final RangeValues values;
  final ValueChanged<RangeValues> onChanged;
  final double min;
  final double max;
  final double step;

  /// Jarak terkecil antara kedua titik.
  final double minGap;

  /// Mengubah angka menjadi teks. Bawaannya rupiah.
  final String Function(double value)? format;

  /// Jumlah barang per bagian, dari kiri ke kanan.
  final List<double> bars;

  @override
  State<FmsRangeSlider> createState() => _FmsRangeSliderState();
}

class _FmsRangeSliderState extends State<FmsRangeSlider> {
  late RangeValues _value = widget.values;

  @override
  void didUpdateWidget(FmsRangeSlider old) {
    super.didUpdateWidget(old);
    if (widget.values != old.values) _value = widget.values;
  }

  void _set(RangeValues next) {
    // The dot that moves stops before it gets too close to the other one.
    if (next.end - next.start < widget.minGap) {
      next = next.start != _value.start
          ? RangeValues(_value.end - widget.minGap, _value.end)
          : RangeValues(_value.start, _value.start + widget.minGap);
    }
    if (next == _value) return;
    setState(() => _value = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final String Function(double) format =
        widget.format ?? (double v) => 'Rp ${fms.number(v)}';
    final double span = widget.max - widget.min;
    final double top = widget.bars.isEmpty
        ? 1
        : widget.bars.reduce((double a, double b) => a > b ? a : b);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: TextStyle(
                  fontSize: fms.text,
                  fontWeight: fms.by(fms.bold, fms.semi),
                ),
              ),
            ),
            Text(
              '${format(_value.start)} \u2013 ${format(_value.end)}',
              style: TextStyle(
                color: fms.by(c.onSurface, c.onSurfaceVariant),
                fontSize: fms.text,
                fontWeight: fms.by(fms.bold, FontWeight.w400),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        SizedBox(
          height: widget.bars.isEmpty ? 40 : 84,
          child: Stack(
            children: [
              if (widget.bars.isNotEmpty)
                Positioned(
                  left: 12,
                  right: 12,
                  top: 12,
                  bottom: 20,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (int i = 0; i < widget.bars.length; i++)
                        Expanded(
                          child: _bar(
                            widget.bars[i] / top,
                            widget.min + span * (i + 0.5) / widget.bars.length,
                            fms,
                            c,
                          ),
                        ),
                    ],
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 40,
                child: SliderTheme(
                  data: SliderThemeData(
                    trackHeight: fms.by(6, 3),
                    activeTrackColor: c.primary,
                    inactiveTrackColor: c.outlineVariant,
                    overlayColor: c.primary.withValues(alpha: 0.12),
                    rangeTrackShape: const _FullTrack(),
                    rangeThumbShape: _RingThumb(
                      color: c.primary,
                      fill: c.surface,
                      size: fms.by(26, 20),
                      ring: fms.by(4, 2),
                    ),
                    activeTickMarkColor: Colors.transparent,
                    inactiveTickMarkColor: Colors.transparent,
                  ),
                  child: RangeSlider(
                    min: widget.min,
                    max: widget.max,
                    divisions: (span / widget.step).round(),
                    values: _value,
                    onChanged: _set,
                    semanticFormatterCallback: format,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bar(double height, double at, FmsTokens fms, ColorScheme c) {
    final bool inside = at >= _value.start && at <= _value.end;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: FractionallySizedBox(
        heightFactor: height,
        alignment: Alignment.bottomCenter,
        child: AnimatedContainer(
          duration: fms.time(220),
          decoration: BoxDecoration(
            color: inside
                ? c.primary.withValues(alpha: 0.55)
                : c.outlineVariant,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
          ),
        ),
      ),
    );
  }
}

/// Rel yang membentang penuh, supaya segaris dengan grafiknya.
class _FullTrack extends RoundedRectRangeSliderTrackShape {
  const _FullTrack();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double height = sliderTheme.trackHeight ?? 4;
    return Rect.fromLTWH(
      offset.dx + 12,
      offset.dy + (parentBox.size.height - height) / 2,
      parentBox.size.width - 24,
      height,
    );
  }
}

class _RingThumb extends RangeSliderThumbShape {
  const _RingThumb({
    required this.color,
    required this.fill,
    required this.size,
    required this.ring,
  });

  final Color color;
  final Color fill;
  final double size;
  final double ring;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => Size.square(size);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    required SliderThemeData sliderTheme,
    TextDirection? textDirection,
    Thumb? thumb,
    bool? isPressed,
  }) {
    final double r = size / 2 + 2 * activationAnimation.value;
    context.canvas
      ..drawCircle(center, r, Paint()..color = color)
      ..drawCircle(center, r - ring, Paint()..color = fill);
  }
}
