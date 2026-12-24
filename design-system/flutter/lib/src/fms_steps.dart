import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Horizontal steps. The line fills before the next number turns active.
class FmsSteps extends StatelessWidget {
  const FmsSteps({
    super.key,
    required this.labels,
    required this.current,
    this.radius,
  });

  final List<String> labels;
  final int current;
  final double? radius;

  Widget _line(bool visible, bool filled, ColorScheme c, FmsTokens fms) {
    if (!visible) return const Expanded(child: SizedBox.shrink());
    return Expanded(
      child: ColoredBox(
        color: c.outlineVariant,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: filled ? 1 : 0),
          duration: fms.time(400),
          curve: Curves.easeOut,
          builder: (BuildContext context, double t, Widget? child) =>
              Transform.scale(
                alignment: Alignment.centerLeft,
                scaleX: t,
                child: child,
              ),
          child: Container(height: fms.by(4, 2), color: c.primary),
        ),
      ),
    );
  }

  Widget _step(int i, ColorScheme c, FmsTokens fms) {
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
                _line(i > 0, i <= current, c, fms),
                AnimatedScale(
                  scale: active ? fms.by(1.2, 1) : 1,
                  duration: fms.duration,
                  curve: fms.spring,
                  child: AnimatedContainer(
                    duration: fms.time(250),
                    width: fms.by(38, 28),
                    height: fms.by(38, 28),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: done ? c.primary : c.surface,
                      border: Border.all(
                        width: fms.by(3, 1.5),
                        color: done || active ? c.primary : c.outlineVariant,
                      ),
                      borderRadius: BorderRadius.circular(
                        fms.by(
                          ((radius ?? fms.radius) * 1.2).clamp(6.0, 19.0),
                          99,
                        ),
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: fms.time(260),
                      transitionBuilder: (Widget child, Animation<double> a) =>
                          ScaleTransition(scale: a, child: child),
                      child: done
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<String>('check'),
                              size: fms.by(22, 16),
                              color: c.onPrimary,
                            )
                          : Text(
                              '${i + 1}',
                              key: const ValueKey<String>('number'),
                              style: TextStyle(
                                color: active
                                    ? c.onSurface
                                    : c.onSurfaceVariant,
                                fontSize: fms.by(fms.font(15), fms.text - 2),
                                fontWeight: fms.heavy,
                              ),
                            ),
                    ),
                  ),
                ),
                _line(i < labels.length - 1, i < current, c, fms),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              labels[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: done || active ? c.onSurface : c.onSurfaceVariant,
                fontSize: fms.font(14),
                fontWeight: fms.semi,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;

    return Row(
      children: [for (int i = 0; i < labels.length; i++) _step(i, c, fms)],
    );
  }
}
