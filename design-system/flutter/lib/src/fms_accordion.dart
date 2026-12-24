import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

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
    this.radius,
  });

  final List<FmsAccordionItem> items;

  /// Row that starts open. Pass null to start with every row closed.
  final int? initial;
  final double? radius;

  @override
  State<FmsAccordion> createState() => _FmsAccordionState();
}

class _FmsAccordionState extends State<FmsAccordion> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  late int? _open = widget.initial;

  Widget _sign(bool open, Color color) {
    return SizedBox.square(
      dimension: 18,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: open ? 1 : 0),
        duration: _fms.duration,
        curve: _fms.spring,
        builder: (BuildContext context, double t, _) => Stack(
          alignment: Alignment.center,
          children: [
            for (final double start in const [0.0, 0.5])
              Transform.rotate(
                angle: math.pi * (start + (1 - start) * t),
                child: Container(
                  width: _fms.by(17, 13),
                  height: _fms.by(3, 1.6),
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
      padding: EdgeInsets.only(top: i == 0 ? 0 : _fms.by(8, 0)),
      child: Material(
        color: _fms.by(c.primaryContainer, Colors.transparent),
        shape: _fms.corporate
            ? Border(
                bottom: BorderSide(color: c.outlineVariant, width: _fms.line),
              )
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_radius),
              ),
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
                  padding: _fms.by(
                    const EdgeInsets.fromLTRB(17, 15, 19, 15),
                    const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: _fms.text,
                            fontWeight: _fms.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _sign(
                        open,
                        _fms.by(c.onPrimaryContainer, c.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: _fms.time(360),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: open
                  ? Padding(
                      padding: _fms.by(
                        const EdgeInsets.fromLTRB(17, 0, 17, 17),
                        const EdgeInsets.only(bottom: 14),
                      ),
                      child: Text(
                        item.body,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: _fms.by(_fms.text, _fms.text - 1),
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
