import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Dropdown whose list unfolds over the field itself.
class FmsDropdown extends StatefulWidget {
  const FmsDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    this.radius,
  });

  final String label;
  final List<String> items;
  final String value;
  final ValueChanged<String> onChanged;
  final double? radius;

  @override
  State<FmsDropdown> createState() => _FmsDropdownState();
}

class _FmsDropdownState extends State<FmsDropdown>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.fieldRadius;

  double get _row => _fms.by(46, _fms.cellHeight - 4);

  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    reverseDuration: const Duration(milliseconds: 160),
  );

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  void _show() {
    _portal.show();
    _open.forward(from: 0);
  }

  Future<void> _hide() async {
    await _open.reverse();
    if (mounted) _portal.hide();
  }

  Widget _option(int i, ColorScheme c) {
    final String item = widget.items[i];
    final bool on = item == widget.value;
    final double start = (i * 0.07).clamp(0.0, 0.5);

    return AnimatedBuilder(
      animation: _open,
      builder: (BuildContext context, Widget? child) {
        final double t = Interval(
          start,
          start + 0.5,
          curve: Curves.easeOutCubic,
        ).transform(_open.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, -12 * (1 - t)),
            child: child,
          ),
        );
      },
      child: Semantics(
        selected: on,
        child: Material(
          color: on ? _fms.pick(c) : c.surface,
          borderRadius: BorderRadius.circular(_radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              widget.onChanged(item);
              _hide();
            },
            child: Container(
              height: _row,
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.symmetric(horizontal: _fms.by(12, 10)),
              child: Text(
                item,
                style: TextStyle(
                  color: on ? _fms.onPick(c) : c.onSurface,
                  fontSize: _fms.text,
                  fontWeight: on ? _fms.bold : _fms.semi,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _menu(ColorScheme c) {
    return TapRegion(
      onTapOutside: (_) => _hide(),
      child: AnimatedBuilder(
        animation: _open,
        builder: (BuildContext context, Widget? child) => Transform(
          alignment: Alignment.topCenter,
          transform: Matrix4.diagonal3Values(
            1,
            0.4 + 0.6 * _fms.spring.transform(_open.value),
            1,
          ),
          child: child,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(_radius + _fms.by(6, 4)),
            border: Border.all(color: c.outlineVariant, width: _fms.line),
            boxShadow: _fms.lift(),
          ),
          child: Padding(
            padding: EdgeInsets.all(_fms.by(6, 4)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < widget.items.length; i++) _option(i, c),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: TextStyle(
              color: c.onSurface,
              fontSize: _fms.text,
              fontWeight: _fms.bold,
            ),
          ),
        ),
        SizedBox(height: _fms.by(8, 6)),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            return OverlayPortal(
              controller: _portal,
              overlayChildBuilder: (BuildContext context) => Positioned(
                width: box.maxWidth,
                child: CompositedTransformFollower(
                  link: _link,
                  showWhenUnlinked: false,
                  child: _menu(c),
                ),
              ),
              child: CompositedTransformTarget(
                link: _link,
                child: Semantics(
                  button: true,
                  label: widget.label,
                  child: Material(
                    color: _fms.field(c),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_radius),
                      side: _fms.fieldSide(
                        c,
                        active: _fms.outlined && _portal.isShowing,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _show,
                      child: Container(
                        height: _fms.fieldHeight,
                        padding: EdgeInsets.fromLTRB(
                          _fms.fieldPad,
                          0,
                          _fms.fieldPad - 3,
                          0,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.value,
                                style: TextStyle(
                                  color: c.onSurface,
                                  fontSize: _fms.text,
                                  fontWeight: _fms.by(
                                    _fms.bold,
                                    FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                            Icon(
                              Icons.expand_more_rounded,
                              size: _fms.by(24, 20),
                              color: c.onSurface,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
