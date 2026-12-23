import 'package:material_ui/material_ui.dart';

/// Dropdown whose list unfolds over the field itself.
class FmsDropdown extends StatefulWidget {
  const FmsDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    this.radius = 14,
  });

  final String label;
  final List<String> items;
  final String value;
  final ValueChanged<String> onChanged;
  final double radius;

  @override
  State<FmsDropdown> createState() => _FmsDropdownState();
}

class _FmsDropdownState extends State<FmsDropdown>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _row = 46;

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
          color: on ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(widget.radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              widget.onChanged(item);
              _hide();
            },
            child: Container(
              height: _row,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                item,
                style: TextStyle(
                  color: on ? c.onPrimary : c.onSurface,
                  fontSize: 16,
                  fontWeight: on ? FontWeight.w700 : FontWeight.w600,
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
            0.4 + 0.6 * _spring.transform(_open.value),
            1,
          ),
          child: child,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(widget.radius + 6),
            border: Border.all(color: c.outlineVariant, width: 2),
            boxShadow: [
              BoxShadow(
                color: c.shadow.withValues(alpha: 0.16),
                blurRadius: 40,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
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
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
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
                    color: c.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(widget.radius),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _show,
                      child: Container(
                        height: 56,
                        padding: const EdgeInsets.fromLTRB(17, 0, 14, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.value,
                                style: TextStyle(
                                  color: c.onSurface,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(Icons.expand_more_rounded, color: c.onSurface),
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
