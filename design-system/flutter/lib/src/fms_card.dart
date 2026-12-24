import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

import 'package:flutter/services.dart';

/// Product card that tilts toward the pointer and counts what was added.
class FmsProductCard extends StatefulWidget {
  const FmsProductCard({
    super.key,
    required this.title,
    required this.price,
    this.art,
    this.onAdd,
    this.width = 260,
    this.radius,
  });

  final String title;
  final String price;

  /// Picture at the top. Defaults to a simple cup.
  final Widget? art;
  final ValueChanged<int>? onAdd;
  final double width;
  final double? radius;

  @override
  State<FmsProductCard> createState() => _FmsProductCardState();
}

class _FmsProductCardState extends State<FmsProductCard> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  Offset _tilt = Offset.zero;
  bool _live = false;
  int _count = 0;

  void _lean(Offset local, Size size) {
    setState(() {
      _live = true;
      _tilt = Offset(
        (local.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
        (local.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
      );
    });
  }

  void _rest() {
    setState(() {
      _live = false;
      _tilt = Offset.zero;
    });
  }

  void _add() {
    HapticFeedback.lightImpact();
    setState(() => _count++);
    widget.onAdd?.call(_count);
  }

  Widget _button(ColorScheme c) {
    return Semantics(
      button: true,
      label: _count == 0
          ? 'Tambah ${widget.title}'
          : 'Tambah ${widget.title}, sudah $_count',
      excludeSemantics: true,
      onTap: _add,
      child: Material(
        color: c.primary,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius * 1.4),
          side: BorderSide(color: c.surface, width: 4),
        ),
        child: InkWell(
          onTap: _add,
          child: SizedBox.square(
            dimension: _fms.by(56, _fms.buttonHeight),
            child: Center(
              child: AnimatedSwitcher(
                duration: _fms.time(380),
                switchInCurve: _fms.spring,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (Widget child, Animation<double> a) =>
                    ScaleTransition(scale: a, child: child),
                child: _count == 0
                    ? Icon(
                        Icons.add_rounded,
                        size: _fms.by(28, 20),
                        color: c.onPrimary,
                      )
                    : Text(
                        '$_count',
                        key: ValueKey<int>(_count),
                        style: TextStyle(
                          color: c.onPrimary,
                          fontSize: _fms.font(20),
                          fontWeight: _fms.heavy,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _picture(ColorScheme c) {
    final Widget? art = widget.art;
    if (art != null) return art;

    // Two layers move by different amounts, which reads as depth.
    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.translate(
          offset: Offset(56 - _tilt.dx * 10, -12 - _tilt.dy * 8),
          child: CircleAvatar(radius: 42, backgroundColor: c.primary),
        ),
        Transform.translate(
          offset: Offset(_tilt.dx * 12, _tilt.dy * 8),
          child: Icon(Icons.coffee_rounded, size: 100, color: c.onSurface),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    const double artHeight = 162;
    final Size size = Size(widget.width, artHeight + 78);

    return MouseRegion(
      onHover: (e) => _lean(e.localPosition, size),
      onExit: (_) => _rest(),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(end: _tilt),
        duration: Duration(milliseconds: _live ? 90 : 450),
        curve: _live ? Curves.linear : _fms.spring,
        builder: (BuildContext context, Offset t, Widget? child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..rotateX(t.dy * -0.12)
            ..rotateY(t.dx * 0.16),
          child: child,
        ),
        child: SizedBox(
          width: size.width,
          child: Stack(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(_radius * 1.5),
                  border: Border.all(color: c.outlineVariant, width: _fms.line),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(_radius * 1.5),
                      ),
                      child: ColoredBox(
                        color: c.primaryContainer,
                        child: SizedBox(height: artHeight, child: _picture(c)),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        _fms.boxPad,
                        _fms.by(14, 12),
                        _fms.boxPad,
                        _fms.by(16, 14),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.onSurface,
                              fontSize: _fms.font(17),
                              fontWeight: _fms.bold,
                            ),
                          ),
                          Text(
                            widget.price,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: _fms.text,
                              fontWeight: _fms.semi,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(right: 14, top: artHeight - 28, child: _button(c)),
            ],
          ),
        ),
      ),
    );
  }
}
