import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

import 'package:flutter/services.dart';

/// Like button with a popping heart, a burst and a rolling counter.
class FmsLikeButton extends StatefulWidget {
  const FmsLikeButton({
    super.key,
    required this.count,
    this.liked = false,
    this.onChanged,
    this.radius,
  });

  final int count;
  final bool liked;
  final ValueChanged<bool>? onChanged;
  final double? radius;

  @override
  State<FmsLikeButton> createState() => _FmsLikeButtonState();
}

class _FmsLikeButtonState extends State<FmsLikeButton>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
    value: 1,
  );
  late bool _liked = widget.liked;
  late int _count = widget.count;

  void _toggle() {
    HapticFeedback.selectionClick();
    setState(() {
      _liked = !_liked;
      _count += _liked ? 1 : -1;
    });
    if (_liked) _burst.forward(from: 0);
    widget.onChanged?.call(_liked);
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        button: true,
        toggled: _liked,
        label: 'Suka, $_count',
        excludeSemantics: true,
        onTap: _toggle,
        child: GestureDetector(
          onTap: _toggle,
          child: Container(
            height: _fms.buttonHeight + _fms.by(16, 0),
            padding: EdgeInsets.fromLTRB(
              _fms.by(20, 14),
              0,
              _fms.by(26, 16),
              0,
            ),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(_radius + 6),
              border: Border.all(color: c.outlineVariant, width: _fms.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _burst,
                  builder: (BuildContext context, Widget? child) {
                    final double pop = _fms.spring.transform(_burst.value);
                    return CustomPaint(
                      painter: _LikeBurstPainter(
                        progress: _burst.value,
                        colors: [c.error, c.onPrimaryContainer, c.onSurface],
                      ),
                      child: Transform.scale(
                        scale: _liked ? 0.3 + 0.7 * pop : 1,
                        child: child,
                      ),
                    );
                  },
                  child: Icon(
                    _liked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: _fms.by(34, 20),
                    color: _liked ? c.error : c.onSurface,
                  ),
                ),
                SizedBox(width: _fms.by(12, 8)),
                ClipRect(
                  child: AnimatedSwitcher(
                    duration: _fms.time(320),
                    transitionBuilder: (Widget child, Animation<double> a) {
                      final bool incoming = child.key == ValueKey<int>(_count);
                      final double from = incoming == _liked ? 1 : -1;
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: Offset(0, from),
                          end: Offset.zero,
                        ).animate(a),
                        child: child,
                      );
                    },
                    child: Text(
                      '$_count',
                      key: ValueKey<int>(_count),
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: _fms.font(20),
                        fontWeight: _fms.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LikeBurstPainter extends CustomPainter {
  const _LikeBurstPainter({required this.progress, required this.colors});

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final Offset center = size.center(Offset.zero);
    final double spread = Curves.easeOutCubic.transform(progress);
    final double fade = 1 - Curves.easeInCubic.transform(progress);
    for (int i = 0; i < 12; i++) {
      final double angle = i / 12 * math.pi * 2;
      final double reach = (i.isOdd ? 46 : 32) * spread;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * reach,
        4 * fade,
        Paint()..color = colors[i % colors.length],
      );
    }
  }

  @override
  bool shouldRepaint(_LikeBurstPainter old) => old.progress != progress;
}
