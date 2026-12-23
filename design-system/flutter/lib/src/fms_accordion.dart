import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class FmsAccordionItem {
  const FmsAccordionItem(this.title, this.body);

  final String title;
  final String body;
}

/// Accordion that keeps one row open. The plus turns into a minus.
class FmsAccordion extends StatefulWidget {
  const FmsAccordion({
    super.key,
    required this.items,
    this.initial = 0,
    this.radius = 14,
  });

  final List<FmsAccordionItem> items;

  /// Row that starts open. Pass null to start with every row closed.
  final int? initial;
  final double radius;

  @override
  State<FmsAccordion> createState() => _FmsAccordionState();
}

class _FmsAccordionState extends State<FmsAccordion> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  late int? _open = widget.initial;

  Widget _sign(bool open, Color color) {
    return SizedBox.square(
      dimension: 18,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: open ? 1 : 0),
        duration: const Duration(milliseconds: 450),
        curve: _spring,
        builder: (BuildContext context, double t, _) => Stack(
          alignment: Alignment.center,
          children: [
            for (final double start in const [0.0, 0.5])
              Transform.rotate(
                angle: math.pi * (start + (1 - start) * t),
                child: Container(
                  width: 17,
                  height: 3,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(int i, ColorScheme c) {
    final FmsAccordionItem item = widget.items[i];
    final bool open = i == _open;

    return Padding(
      padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
      child: Material(
        color: c.primaryContainer,
        borderRadius: BorderRadius.circular(widget.radius),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: open,
              child: InkWell(
                onTap: () => setState(() => _open = open ? null : i),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(17, 15, 19, 15),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _sign(open, c.onPrimaryContainer),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 360),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: open
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(17, 0, 17, 17),
                      child: Text(
                        item.body,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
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
      children: [for (int i = 0; i < widget.items.length; i++) _row(i, c)],
    );
  }
}
