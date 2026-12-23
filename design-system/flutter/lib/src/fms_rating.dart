import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Star rating. Stars pop one after another and the meaning is spelled out.
class FmsRating extends StatefulWidget {
  const FmsRating({
    super.key,
    required this.title,
    this.value = 0,
    this.onChanged,
  });

  final String title;
  final int value;
  final ValueChanged<int>? onChanged;

  @override
  State<FmsRating> createState() => _FmsRatingState();
}

class _FmsRatingState extends State<FmsRating>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const List<String> _words = [
    'Ketuk bintangnya',
    'Kecewa',
    'Kurang',
    'Cukup',
    'Puas',
    'Sangat puas',
  ];

  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
    value: 1,
  );
  late int _value = widget.value;

  void _pick(int value) {
    HapticFeedback.selectionClick();
    setState(() => _value = value);
    _pop.forward(from: 0);
    widget.onChanged?.call(value);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  Widget _star(int i, ColorScheme c) {
    final bool on = i <= _value;
    final double start = (i - 1) * 0.08;

    return Semantics(
      button: true,
      selected: i == _value,
      label: '$i bintang, ${_words[i].toLowerCase()}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _pick(i),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: AnimatedBuilder(
            animation: _pop,
            builder: (BuildContext context, Widget? child) {
              final double t = on
                  ? Interval(
                      start,
                      start + 0.6,
                      curve: _spring,
                    ).transform(_pop.value)
                  : 1;
              return Transform.rotate(
                angle: (1 - t) * -1.2,
                child: Transform.scale(scale: 0.2 + 0.8 * t, child: child),
              );
            },
            child: Icon(
              Icons.star_rounded,
              size: 48,
              color: on ? c.primary : c.outlineVariant,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.title,
          style: TextStyle(
            color: c.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [for (int i = 1; i <= 5; i++) _star(i, c)],
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Text(
            _words[_value],
            key: ValueKey<int>(_value),
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
