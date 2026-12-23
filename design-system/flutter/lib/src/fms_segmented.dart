import 'package:material_ui/material_ui.dart';

/// Segmented control whose pill stretches while it travels.
class FmsSegmented extends StatefulWidget {
  const FmsSegmented({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.radius = 14,
  });

  final List<String> items;
  final int selected;
  final ValueChanged<int> onChanged;
  final double radius;

  @override
  State<FmsSegmented> createState() => _FmsSegmentedState();
}

class _FmsSegmentedState extends State<FmsSegmented> {
  static const Duration _fast = Duration(milliseconds: 260);
  static const Duration _slow = Duration(milliseconds: 480);
  bool _forward = true;

  @override
  void didUpdateWidget(FmsSegmented old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) {
      _forward = widget.selected > old.selected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double slot = (box.maxWidth - 10) / widget.items.length;
        final double left = slot * widget.selected;

        return Container(
          height: 56,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: c.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(widget.radius + 5),
          ),
          child: Stack(
            children: [
              // Each edge has its own speed: the leading one runs ahead.
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: left),
                duration: _forward ? _slow : _fast,
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double start, _) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: left + slot),
                    duration: _forward ? _fast : _slow,
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext context, double end, _) {
                      return Positioned(
                        left: start,
                        width: end - start,
                        top: 0,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.onSurface,
                            borderRadius: BorderRadius.circular(widget.radius),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              Row(
                children: [
                  for (final (int i, String item) in widget.items.indexed)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == widget.selected,
                        inMutuallyExclusiveGroup: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => widget.onChanged(i),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 250),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: i == widget.selected
                                    ? c.surface
                                    : c.onSurfaceVariant,
                              ),
                              child: Text(item, maxLines: 1),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
