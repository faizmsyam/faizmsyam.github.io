import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu tombol di [FmsButtonGroup]. Tanpa [onTap] berarti teks biasa.
@immutable
class FmsGroupButton {
  const FmsGroupButton({
    this.icon,
    this.label,
    this.onTap,
    this.selected = false,
    this.tooltip,
  });

  final IconData? icon;
  final String? label;
  final VoidCallback? onTap;
  final bool selected;

  /// Nama untuk tombol yang hanya berisi ikon.
  final String? tooltip;
}

/// Beberapa tombol yang menyatu. Yang ditekan mendesak tetangganya.
class FmsButtonGroup extends StatefulWidget {
  const FmsButtonGroup({
    super.key,
    required this.children,
    this.vertical = false,
    this.radius,
  });

  final List<FmsGroupButton> children;
  final bool vertical;
  final double? radius;

  @override
  State<FmsButtonGroup> createState() => _FmsButtonGroupState();
}

class _FmsButtonGroupState extends State<FmsButtonGroup> {
  int? _down;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final BorderSide line = BorderSide(
      color: c.outlineVariant,
      width: fms.line,
    );

    Widget part(int i) {
      final FmsGroupButton item = widget.children[i];
      final bool next = _down != null && (i - _down!).abs() == 1;
      final double pad =
          fms.buttonPad -
          5 +
          (!fms.lively || widget.vertical
              ? 0
              : _down == i
              ? 6
              : next
              ? -6
              : 0);
      final Color ink = item.selected
          ? fms.onPick(c)
          : item.onTap == null
          ? c.onSurfaceVariant
          : c.onSurface;
      return Semantics(
        button: item.onTap != null,
        selected: item.selected ? true : null,
        label: item.label == null ? item.tooltip : null,
        child: InkWell(
          onTap: item.onTap,
          onTapDown: (_) => setState(() => _down = i),
          onTapUp: (_) => setState(() => _down = null),
          onTapCancel: () => setState(() => _down = null),
          child: AnimatedContainer(
            duration: _down == null ? fms.duration : fms.time(90),
            curve: _down == null ? fms.spring : Curves.easeOut,
            height: fms.buttonHeight,
            padding: EdgeInsets.symmetric(horizontal: pad),
            decoration: BoxDecoration(
              color: item.selected ? fms.pick(c) : null,
              border: i == 0
                  ? null
                  : widget.vertical
                  ? Border(top: line)
                  : BorderDirectional(start: line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (item.icon != null)
                  Icon(item.icon, size: fms.by(20, 17), color: ink),
                if (item.label != null)
                  Text(
                    item.label!,
                    style: TextStyle(
                      color: ink,
                      fontSize: fms.text,
                      fontWeight: item.onTap == null
                          ? fms.by(fms.semi, FontWeight.w400)
                          : fms.by(fms.bold, fms.semi),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    final List<Widget> parts = [
      for (int i = 0; i < widget.children.length; i++) part(i),
    ];
    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(widget.radius ?? fms.buttonRadius),
        side: line,
      ),
      child: widget.vertical
          ? IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: parts,
              ),
            )
          // Shrinks a little instead of spilling over on a narrow phone.
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: parts),
            ),
    );
  }
}
