import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

class FmsFabAction {
  const FmsFabAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// Floating action button that fans its actions out in an arc.
class FmsFabMenu extends StatefulWidget {
  const FmsFabMenu({
    super.key,
    required this.actions,
    this.label = 'Buat baru',
    this.reach = 104,
    this.radius,
  });

  final List<FmsFabAction> actions;
  final String label;
  final double reach;
  final double? radius;

  @override
  State<FmsFabMenu> createState() => _FmsFabMenuState();
}

class _FmsFabMenuState extends State<FmsFabMenu>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    reverseDuration: const Duration(milliseconds: 220),
  );

  bool get _isOpen =>
      _open.status == AnimationStatus.forward ||
      _open.status == AnimationStatus.completed;

  void _toggle() {
    setState(() {
      _isOpen ? _open.reverse() : _open.forward();
    });
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  Widget _item(FmsFabAction action, int index, ColorScheme c) {
    final int last = math.max(1, widget.actions.length - 1);
    final double angle = (200 + 140 * index / last) * math.pi / 180;
    final double delay = index * 0.08;
    final Curve enter = Interval(
      delay,
      math.min(1.0, delay + 0.7),
      curve: _fms.spring,
    );

    return AnimatedBuilder(
      animation: _open,
      builder: (BuildContext context, Widget? child) {
        final double t = _open.status == AnimationStatus.reverse
            ? _open.value
            : enter.transform(_open.value);
        return Transform.translate(
          offset: Offset(math.cos(angle), math.sin(angle)) * widget.reach * t,
          child: Transform.scale(
            scale: math.max(0.0, 0.2 + 0.8 * t),
            child: Visibility(visible: _open.value > 0, child: child!),
          ),
        );
      },
      child: Tooltip(
        message: action.label,
        child: Material(
          color: c.surface,
          elevation: 2,
          borderRadius: BorderRadius.circular(_radius * 1.3),
          child: InkWell(
            borderRadius: BorderRadius.circular(_radius * 1.3),
            onTap: () {
              _toggle();
              action.onPressed();
            },
            child: SizedBox.square(
              dimension: _fms.by(54, 42),
              child: Icon(action.icon, color: c.onSurface),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    // The box is as large as the open fan, so every action stays tappable.
    return SizedBox(
      width: widget.reach * 2 + 60,
      height: widget.reach + 96,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          for (final (int i, FmsFabAction action) in widget.actions.indexed)
            _item(action, i, c),
          Semantics(
            button: true,
            expanded: _isOpen,
            label: widget.label,
            child: AnimatedBuilder(
              animation: _open,
              builder: (BuildContext context, Widget? child) {
                final double t = _fms.spring.transform(_open.value);
                return Material(
                  color: c.primary,
                  borderRadius: BorderRadius.circular(
                    _radius * 1.6 + (34 - _radius * 1.6) * _open.value,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _toggle,
                    child: SizedBox.square(
                      dimension: _fms.by(68, 48),
                      child: Transform.rotate(
                        angle: t * math.pi * 0.75,
                        child: child,
                      ),
                    ),
                  ),
                );
              },
              child: Icon(
                Icons.add_rounded,
                size: _fms.by(32, 22),
                color: c.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
