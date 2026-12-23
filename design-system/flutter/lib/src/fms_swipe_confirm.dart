import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Slide the handle to the end to confirm a payment or another big step.
class FmsSwipeConfirm extends StatefulWidget {
  const FmsSwipeConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.doneLabel = 'Berhasil',
    this.radius = 14,
  });

  final String label;
  final VoidCallback onConfirmed;
  final String doneLabel;
  final double radius;

  @override
  State<FmsSwipeConfirm> createState() => _FmsSwipeConfirmState();
}

class _FmsSwipeConfirmState extends State<FmsSwipeConfirm>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Color _success = Color(0xFF16794A);
  static const double _height = 68;
  static const double _thumb = 56;
  static const double _gap = 6;

  late final AnimationController _back = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  double _x = 0;
  double _from = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _back.addListener(() {
      final double t = _spring.transform(_back.value);
      setState(() => _x = (_from * (1 - t)).clamp(0.0, double.infinity));
    });
  }

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _finish(double limit) {
    HapticFeedback.mediumImpact();
    setState(() {
      _x = limit;
      _done = true;
    });
    widget.onConfirmed();
  }

  void _release(double limit) {
    if (_done) return;
    if (_x > limit * 0.82) {
      _finish(limit);
    } else {
      _from = _x;
      _back.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final BorderRadius outer = BorderRadius.circular(widget.radius + _gap);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double limit = box.maxWidth - _thumb - _gap * 2;
        final double progress = (_x / limit).clamp(0.0, 1.0);

        return Semantics(
          button: true,
          label: _done ? widget.doneLabel : widget.label,
          excludeSemantics: true,
          onTap: _done ? null : () => _finish(limit),
          child: Container(
            height: _height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.primaryContainer,
              borderRadius: outer,
            ),
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: Duration(milliseconds: _done ? 250 : 0),
                  width: _x + _thumb + _gap * 2,
                  decoration: BoxDecoration(
                    color: _done ? _success : c.primary,
                    borderRadius: outer,
                  ),
                ),
                Center(
                  child: Opacity(
                    opacity: _done ? 1 : (1 - progress * 1.7).clamp(0.0, 1.0),
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: _done ? 0 : _thumb,
                        right: _done ? _thumb : 0,
                      ),
                      child: Text(
                        _done ? widget.doneLabel : widget.label,
                        style: TextStyle(
                          color: _done ? Colors.white : c.onPrimaryContainer,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: _gap + _x,
                  top: _gap,
                  child: GestureDetector(
                    onHorizontalDragUpdate: (DragUpdateDetails d) {
                      if (_done) return;
                      _back.stop();
                      setState(() {
                        _x = (_x + d.delta.dx).clamp(0.0, limit);
                      });
                    },
                    onHorizontalDragEnd: (_) => _release(limit),
                    onHorizontalDragCancel: () => _release(limit),
                    child: Container(
                      width: _thumb,
                      height: _thumb,
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(widget.radius),
                      ),
                      child: Icon(
                        _done
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        color: _done ? _success : c.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
