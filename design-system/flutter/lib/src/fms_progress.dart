import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Progress ring. The percentage turns into a check mark at 100%.
class FmsProgressRing extends StatelessWidget {
  const FmsProgressRing({super.key, required this.value, this.size = 132});

  /// From 0 to 1.
  final double value;
  final double size;

  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Color _success = Color(0xFF16794A);

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double progress = value.clamp(0.0, 1.0);
    final bool done = progress >= 1;
    final String text = '${(progress * 100).round()}%';

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        label: 'Progres',
        value: text,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _RingPainter(
              progress: progress,
              track: c.outlineVariant,
              color: done ? _success : c.primary,
              width: size * 0.11,
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: _spring,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (Widget child, Animation<double> a) =>
                    ScaleTransition(scale: a, child: child),
                child: done
                    ? Icon(
                        Icons.check_rounded,
                        key: const ValueKey<bool>(true),
                        size: size * 0.52,
                        color: _success,
                      )
                    : Text(
                        text,
                        key: const ValueKey<bool>(false),
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: size * 0.21,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.color,
    required this.width,
  });

  final double progress;
  final Color track;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(width / 2);
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}
