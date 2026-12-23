import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Destructive action that only runs after a full press-and-hold.
class FmsHoldConfirm extends StatefulWidget {
  const FmsHoldConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.doneLabel = 'Terhapus',
    this.hold = const Duration(milliseconds: 1100),
    this.width = 236,
    this.radius = 14,
  });

  final String label;
  final VoidCallback onConfirmed;
  final String doneLabel;
  final Duration hold;
  final double width;
  final double radius;

  @override
  State<FmsHoldConfirm> createState() => _FmsHoldConfirmState();
}

class _FmsHoldConfirmState extends State<FmsHoldConfirm>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  late final AnimationController _fill = AnimationController(
    vsync: this,
    duration: widget.hold,
    reverseDuration: const Duration(milliseconds: 350),
  )..addStatusListener(_onStatus);

  bool _down = false;
  bool _done = false;

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _down = false;
      _done = true;
    });
    widget.onConfirmed();
  }

  void _press() {
    if (_done) return;
    setState(() => _down = true);
    _fill.forward();
  }

  void _release() {
    if (_done) return;
    setState(() => _down = false);
    _fill.reverse();
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  Widget _layer(Color background, Color ink) {
    return Container(
      height: 60,
      width: widget.width,
      color: background,
      alignment: Alignment.center,
      child: Text(
        _done ? widget.doneLabel : widget.label,
        style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color rest = Color.alphaBlend(
      c.error.withValues(alpha: 0.14),
      c.surface,
    );

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        button: true,
        label: _done ? widget.doneLabel : widget.label,
        excludeSemantics: true,
        onLongPress: _press,
        child: GestureDetector(
          onTapDown: (_) => _press(),
          onTapUp: (_) => _release(),
          onTapCancel: _release,
          child: AnimatedScale(
            scale: _down ? 0.96 : 1,
            duration: const Duration(milliseconds: 450),
            curve: _spring,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.radius),
              child: Stack(
                children: [
                  _layer(rest, c.error),
                  AnimatedBuilder(
                    animation: _fill,
                    builder: (BuildContext context, Widget? child) => ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: _fill.value,
                        heightFactor: 1,
                        child: child,
                      ),
                    ),
                    child: _layer(c.error, c.onError),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
