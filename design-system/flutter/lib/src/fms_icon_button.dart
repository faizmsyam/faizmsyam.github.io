import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Tombol berisi ikon, sekali tekan atau menyala dan mati.
class FmsIconButton extends StatefulWidget {
  const FmsIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.selected,
    this.onChanged,
    this.onTap,
    this.radius,
  });

  final IconData icon;

  /// Nama tombolnya, dibacakan dan muncul saat ditunjuk.
  final String label;
  final IconData? selectedIcon;

  /// null untuk aksi biasa, selain itu tombolnya menyala dan mati.
  final bool? selected;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onTap;
  final double? radius;

  @override
  State<FmsIconButton> createState() => _FmsIconButtonState();
}

class _FmsIconButtonState extends State<FmsIconButton> {
  late bool? _on = widget.selected;
  bool _down = false;

  @override
  void didUpdateWidget(FmsIconButton old) {
    super.didUpdateWidget(old);
    if (widget.selected != old.selected) _on = widget.selected;
  }

  void _tap() {
    widget.onTap?.call();
    if (_on == null) return;
    setState(() => _on = !_on!);
    widget.onChanged?.call(_on!);
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool on = _on ?? false;
    return Tooltip(
      message: widget.label,
      excludeFromSemantics: true,
      waitDuration: const Duration(milliseconds: 600),
      child: Semantics(
        button: true,
        toggled: _on,
        label: widget.label,
        child: AnimatedScale(
          scale: _down ? fms.press(0.86) : 1,
          duration: _down ? fms.time(90) : fms.duration,
          curve: _down ? Curves.easeOut : fms.spring,
          child: Material(
            color: on ? fms.pick(c) : fms.by(c.surface, Colors.transparent),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                widget.radius ?? fms.buttonRadius,
              ),
              side: on || fms.corporate
                  ? BorderSide.none
                  : BorderSide(color: c.outlineVariant, width: fms.line),
            ),
            child: InkWell(
              onTap: _tap,
              onTapDown: (_) => setState(() => _down = true),
              onTapUp: (_) => setState(() => _down = false),
              onTapCancel: () => setState(() => _down = false),
              child: SizedBox.square(
                dimension: fms.buttonHeight,
                child: AnimatedSwitcher(
                  duration: fms.duration,
                  switchInCurve: fms.spring,
                  switchOutCurve: const Threshold(0.99),
                  transitionBuilder: (Widget child, Animation<double> a) =>
                      ScaleTransition(
                        scale: Tween<double>(
                          begin: fms.by(0.3, 0.8),
                          end: 1,
                        ).animate(a),
                        child: FadeTransition(opacity: a, child: child),
                      ),
                  child: Icon(
                    on ? widget.selectedIcon ?? widget.icon : widget.icon,
                    key: ValueKey<bool>(on),
                    size: fms.by(24, 20),
                    color: on ? fms.onPick(c) : c.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
