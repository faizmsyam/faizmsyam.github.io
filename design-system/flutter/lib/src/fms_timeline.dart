import 'package:material_ui/material_ui.dart';

class FmsTrackStep {
  const FmsTrackStep(this.title, this.caption);

  final String title;
  final String caption;
}

/// Tracking line that pours down to the current step and pulses there.
class FmsTimeline extends StatefulWidget {
  const FmsTimeline({
    super.key,
    required this.steps,
    required this.current,
    this.radius = 14,
  });

  final List<FmsTrackStep> steps;
  final int current;
  final double radius;

  @override
  State<FmsTimeline> createState() => _FmsTimelineState();
}

class _FmsTimelineState extends State<FmsTimeline>
    with TickerProviderStateMixin {
  late final AnimationController _pour = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 400 + widget.current * 400),
  )..forward();
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _pour.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Widget _node(int i, ColorScheme c) {
    final bool done = i < widget.current;
    final bool active = i == widget.current;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (BuildContext context, Widget? child) {
        final double t = _pulse.value;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius.clamp(5.0, 13.0)),
            boxShadow: [
              if (active)
                BoxShadow(
                  color: c.primary.withValues(alpha: 0.6 * (1 - t)),
                  spreadRadius: 16 * t,
                ),
            ],
          ),
          child: child,
        );
      },
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: done ? c.primary : c.surface,
          border: Border.all(
            color: done || active ? c.primary : c.outlineVariant,
            width: active ? 8 : 4,
          ),
          borderRadius: BorderRadius.circular(widget.radius.clamp(5.0, 13.0)),
        ),
        child: done
            ? Icon(Icons.check_rounded, size: 17, color: c.onPrimary)
            : null,
      ),
    );
  }

  Widget _row(int i, ColorScheme c) {
    final FmsTrackStep step = widget.steps[i];
    final bool last = i == widget.steps.length - 1;
    final bool active = i == widget.current;
    final bool reached = i <= widget.current;

    return Semantics(
      selected: active,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 26,
              child: Column(
                children: [
                  _node(i, c),
                  if (!last)
                    Expanded(
                      child: SizedBox(
                        width: 4,
                        child: ColoredBox(
                          color: c.outlineVariant,
                          child: AnimatedBuilder(
                            animation: _pour,
                            builder: (BuildContext context, _) {
                              // Each segment fills after the one above it.
                              final double all = _pour.value * widget.current;
                              return Transform.scale(
                                alignment: Alignment.topCenter,
                                scaleY: i < widget.current
                                    ? (all - i).clamp(0.0, 1.0)
                                    : 0,
                                child: ColoredBox(color: c.primary),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: last ? 0 : 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: TextStyle(
                        color: reached ? c.onSurface : c.onSurfaceVariant,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      step.caption,
                      style: TextStyle(
                        color: active
                            ? c.onPrimaryContainer
                            : c.onSurfaceVariant,
                        fontSize: 15,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [for (int i = 0; i < widget.steps.length; i++) _row(i, c)],
    );
  }
}
