import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu baris di [FmsMenuButton].
@immutable
class FmsMenuItem {
  const FmsMenuItem(
    this.label, {
    this.icon,
    this.shortcut,
    this.danger = false,
    this.onTap,
    this.children = const [],
  });

  /// Garis pemisah.
  const FmsMenuItem.line()
    : label = '',
      icon = null,
      shortcut = null,
      danger = false,
      onTap = null,
      children = const [];

  final String label;
  final IconData? icon;

  /// Teks pintasan di kanan, misalnya "Ctrl E".
  final String? shortcut;
  final bool danger;
  final VoidCallback? onTap;

  /// Menu di dalam menu.
  final List<FmsMenuItem> children;
}

/// Tombol yang membuka daftar aksi. Menu di dalam menu bergeser di panel yang sama.
class FmsMenuButton extends StatefulWidget {
  const FmsMenuButton({
    super.key,
    required this.label,
    required this.items,
    this.icon,
    this.width,
    this.radius,
  });

  /// Teks tombolnya, atau namanya saja kalau [icon] diisi.
  final String label;
  final List<FmsMenuItem> items;
  final IconData? icon;
  final double? width;
  final double? radius;

  @override
  State<FmsMenuButton> createState() => _FmsMenuButtonState();
}

class _FmsMenuButtonState extends State<FmsMenuButton> {
  FmsTokens get _fms => FmsTokens.of(context);

  final FocusScopeNode _scope = FocusScopeNode();
  bool _open = false;
  FmsMenuItem? _inside; // the row whose children are on screen

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  void _toggle(bool open) {
    setState(() {
      _open = open;
      _inside = null;
    });
    if (open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scope.requestFocus();
      });
    }
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _scope.nextFocus();
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _scope.previousFocus();
    } else if (key == LogicalKeyboardKey.arrowLeft && _inside != null) {
      setState(() => _inside = null);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _row(FmsMenuItem item) {
    final ColorScheme c = Theme.of(context).colorScheme;
    if (item.label.isEmpty) {
      return Divider(
        height: _fms.by(13, 11),
        thickness: _fms.line,
        color: c.outlineVariant,
      );
    }
    final Color ink = item.danger ? c.error : c.onSurface;
    return FmsRow(
      onTap: () {
        if (item.children.isNotEmpty) return setState(() => _inside = item);
        _toggle(false);
        item.onTap?.call();
      },
      leading: item.icon == null
          ? null
          : Icon(item.icon, size: _fms.by(20, 17), color: ink),
      trailing: item.children.isNotEmpty
          ? Icon(
              Icons.chevron_right_rounded,
              size: _fms.by(21, 18),
              color: c.onSurfaceVariant,
            )
          : item.shortcut == null
          ? null
          : Text(
              item.shortcut!,
              style: TextStyle(
                color: c.onSurfaceVariant,
                fontSize: _fms.text - 3,
                fontWeight: FontWeight.w400,
              ),
            ),
      child: Text(item.label, style: TextStyle(color: ink)),
    );
  }

  Widget _panel(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsMenuItem? inside = _inside;
    return FocusScope(
      node: _scope,
      onKeyEvent: _key,
      child: ClipRect(
        child: AnimatedSize(
          duration: _fms.time(300),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: _fms.time(260),
            layoutBuilder: (Widget? now, List<Widget> old) =>
                now ?? const SizedBox.shrink(),
            transitionBuilder: (Widget child, Animation<double> a) =>
                FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(
                        _fms.by(0.3, 0.06) * (inside == null ? -1 : 1),
                        0,
                      ),
                      end: Offset.zero,
                    ).animate(a),
                    child: child,
                  ),
                ),
            child: Column(
              key: ValueKey<FmsMenuItem?>(inside),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (inside != null)
                  FmsRow(
                    onTap: () => setState(() => _inside = null),
                    leading: Icon(
                      Icons.chevron_left_rounded,
                      size: _fms.by(21, 18),
                      color: c.onSurfaceVariant,
                    ),
                    child: Text(
                      inside.label,
                      style: TextStyle(color: c.onSurfaceVariant),
                    ),
                  ),
                for (final FmsMenuItem item in inside?.children ?? widget.items)
                  _row(item),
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
    return FmsPopover(
      open: _open,
      width: widget.width ?? _fms.by(236, 212),
      onClose: () => _toggle(false),
      panel: _panel,
      child: Semantics(
        button: true,
        expanded: _open,
        label: widget.icon == null ? null : widget.label,
        child: Material(
          color: c.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              widget.radius ?? _fms.buttonRadius,
            ),
            side: BorderSide(color: c.outlineVariant, width: _fms.line),
          ),
          child: InkWell(
            onTap: () => _toggle(!_open),
            child: widget.icon != null
                ? SizedBox.square(
                    dimension: _fms.buttonHeight,
                    child: Icon(widget.icon, size: _fms.by(24, 20)),
                  )
                : Container(
                    height: _fms.buttonHeight,
                    padding: EdgeInsetsDirectional.only(
                      start: _fms.buttonPad - 2,
                      end: _fms.buttonPad - 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        Text(
                          widget.label,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: _fms.text,
                            fontWeight: _fms.by(_fms.bold, _fms.semi),
                          ),
                        ),
                        AnimatedRotation(
                          turns: _open ? 0.5 : 0,
                          duration: _fms.duration,
                          curve: _fms.spring,
                          child: Icon(
                            Icons.expand_more_rounded,
                            size: _fms.by(22, 18),
                            color: c.onSurface,
                          ),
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
