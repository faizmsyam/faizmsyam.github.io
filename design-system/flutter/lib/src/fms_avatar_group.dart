import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Overlapping initials that spread out when the last one is tapped.
class FmsAvatarGroup extends StatefulWidget {
  const FmsAvatarGroup({
    super.key,
    required this.names,
    this.visible = 4,
    this.size,
    this.radius,
  });

  final List<String> names;
  final int visible;
  final double? size;
  final double? radius;

  @override
  State<FmsAvatarGroup> createState() => _FmsAvatarGroupState();
}

class _FmsAvatarGroupState extends State<FmsAvatarGroup> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _size => widget.size ?? _fms.by(60, 36);
  double get _radius => widget.radius ?? _fms.radius;

  static const Duration _time = Duration(milliseconds: 450);
  bool _open = false;

  /// "Rani Wijaya" becomes "RW".
  String _initials(String name) => name
      .split(' ')
      .where((String part) => part.isNotEmpty)
      .take(2)
      .map((String part) => part[0].toUpperCase())
      .join();

  Widget _face(String text, Color fill, Color ink, ColorScheme c) {
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: c.surface, width: _fms.by(4, 2)),
        borderRadius: BorderRadius.circular(
          _fms.by((_radius * 1.5).clamp(12.0, 30.0), 99),
        ),
      ),
      child: Text(
        text,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          color: ink,
          fontSize: _size * 0.3,
          fontWeight: _fms.heavy,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<(Color, Color)> colors = [
      (c.primary, c.onPrimary),
      (c.onSurface, c.surface),
      (c.primaryContainer, c.onPrimaryContainer),
      (c.onPrimaryContainer, c.surface),
    ];
    final int hidden = widget.names.length - widget.visible;
    final int shown = _open || hidden <= 0
        ? widget.names.length
        : widget.visible;
    final int slots = shown + (hidden > 0 ? 1 : 0);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double step = _open ? _size + 6 : _size - _fms.by(16, 6);
        final int perRow = _open
            ? ((box.maxWidth + 6) / step).floor().clamp(1, slots)
            : slots;
        final int rows = (slots / perRow).ceil();

        Offset place(int i) =>
            Offset((i % perRow) * step, (i ~/ perRow) * (_size + 6));

        return AnimatedContainer(
          duration: _time,
          curve: Curves.easeOutQuint,
          width: (perRow - 1) * step + _size,
          height: rows * _size + (rows - 1) * 6,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (int i = 0; i < widget.names.length; i++)
                AnimatedPositioned(
                  key: ValueKey<String>(widget.names[i]),
                  duration: _time,
                  curve: _fms.spring,
                  left: place(i < shown ? i : shown).dx,
                  top: place(i < shown ? i : shown).dy,
                  child: AnimatedScale(
                    scale: i < shown ? 1 : 0,
                    duration: _time,
                    curve: _fms.spring,
                    child: Tooltip(
                      message: widget.names[i],
                      child: _face(
                        _initials(widget.names[i]),
                        colors[i % 4].$1,
                        colors[i % 4].$2,
                        c,
                      ),
                    ),
                  ),
                ),
              if (hidden > 0)
                AnimatedPositioned(
                  duration: _time,
                  curve: _fms.spring,
                  left: place(slots - 1).dx,
                  top: place(slots - 1).dy,
                  child: Semantics(
                    button: true,
                    expanded: _open,
                    label: _open ? 'Ciutkan' : 'Tampilkan $hidden orang lagi',
                    excludeSemantics: true,
                    onTap: () => setState(() => _open = !_open),
                    child: GestureDetector(
                      onTap: () => setState(() => _open = !_open),
                      child: _face(
                        _open ? '−' : '+$hidden',
                        c.onSurfaceVariant,
                        c.surface,
                        c,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
