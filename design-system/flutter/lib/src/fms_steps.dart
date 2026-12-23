import 'package:material_ui/material_ui.dart';

/// Horizontal steps. The line fills before the next number turns active.
class FmsSteps extends StatelessWidget {
  const FmsSteps({
    super.key,
    required this.labels,
    required this.current,
    this.radius = 14,
  });

  final List<String> labels;
  final int current;
  final double radius;

  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  Widget _line(bool visible, bool filled, ColorScheme c) {
    if (!visible) return const Expanded(child: SizedBox.shrink());
    return Expanded(
      child: ColoredBox(
        color: c.outlineVariant,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: filled ? 1 : 0),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
          builder: (BuildContext context, double t, Widget? child) =>
              Transform.scale(
                alignment: Alignment.centerLeft,
                scaleX: t,
                child: child,
              ),
          child: Container(height: 4, color: c.primary),
        ),
      ),
    );
  }

  Widget _step(int i, ColorScheme c) {
    final bool finished = current >= labels.length - 1;
    final bool done = i < current || finished;
    final bool active = i == current && !done;

    return Expanded(
      child: Semantics(
        label: 'Langkah ${i + 1}, ${labels[i]}',
        selected: active,
        excludeSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _line(i > 0, i <= current, c),
                AnimatedScale(
                  scale: active ? 1.2 : 1,
                  duration: const Duration(milliseconds: 450),
                  curve: _spring,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: done ? c.primary : c.surface,
                      border: Border.all(
                        width: 3,
                        color: done || active ? c.primary : c.outlineVariant,
                      ),
                      borderRadius: BorderRadius.circular(
                        (radius * 1.2).clamp(6.0, 19.0),
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      transitionBuilder: (Widget child, Animation<double> a) =>
                          ScaleTransition(scale: a, child: child),
                      child: done
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<String>('check'),
                              size: 22,
                              color: c.onPrimary,
                            )
                          : Text(
                              '${i + 1}',
                              key: const ValueKey<String>('number'),
                              style: TextStyle(
                                color: active
                                    ? c.onSurface
                                    : c.onSurfaceVariant,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ),
                _line(i < labels.length - 1, i < current, c),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              labels[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: done || active ? c.onSurface : c.onSurfaceVariant,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Row(children: [for (int i = 0; i < labels.length; i++) _step(i, c)]);
  }
}
