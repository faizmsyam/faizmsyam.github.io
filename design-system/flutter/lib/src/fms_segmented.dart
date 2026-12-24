import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Segmented control whose pill stretches while it travels.
class FmsSegmented extends StatefulWidget {
  const FmsSegmented({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.radius,
  });

  final List<String> items;
  final int selected;
  final ValueChanged<int> onChanged;
  final double? radius;

  @override
  State<FmsSegmented> createState() => _FmsSegmentedState();
}

class _FmsSegmentedState extends State<FmsSegmented> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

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
        final double slot =
            (box.maxWidth - _fms.by(10, 6)) / widget.items.length;
        final double left = slot * widget.selected;

        return Container(
          height: _fms.buttonHeight + _fms.by(8, 0),
          padding: EdgeInsets.all(_fms.by(5, 3)),
          decoration: BoxDecoration(
            color: c.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(_radius + _fms.by(5, 3)),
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
                            color: _fms.by(c.onSurface, c.surface),
                            borderRadius: BorderRadius.circular(_radius),
                            border: _fms.corporate
                                ? Border.all(color: c.outlineVariant)
                                : null,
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
                              duration: _fms.time(250),
                              style: TextStyle(
                                fontSize: _fms.font(15),
                                fontWeight: _fms.bold,
                                color: i == widget.selected
                                    ? _fms.by(c.surface, c.onSurface)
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
