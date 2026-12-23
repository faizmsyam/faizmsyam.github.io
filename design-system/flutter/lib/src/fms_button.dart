import 'package:material_ui/material_ui.dart';

enum FmsButtonVariant { primary, soft, outline, danger }

/// Button with a springy press. Pass a null [onPressed] to disable it.
class FmsButton extends StatefulWidget {
  const FmsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = FmsButtonVariant.primary,
    this.radius = 14,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final FmsButtonVariant variant;
  final double radius;

  @override
  State<FmsButton> createState() => _FmsButtonState();
}

class _FmsButtonState extends State<FmsButton> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool outline = widget.variant == FmsButtonVariant.outline;
    final (Color fill, Color ink) = switch (widget.variant) {
      FmsButtonVariant.primary => (c.primary, c.onPrimary),
      FmsButtonVariant.soft => (c.primaryContainer, c.onPrimaryContainer),
      FmsButtonVariant.outline => (Colors.transparent, c.onSurface),
      FmsButtonVariant.danger => (c.error, c.onError),
    };

    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      child: AnimatedOpacity(
        opacity: widget.onPressed == null ? 0.45 : 1,
        duration: const Duration(milliseconds: 200),
        child: AnimatedScale(
          scale: _down ? 0.93 : 1,
          duration: Duration(milliseconds: _down ? 90 : 450),
          curve: _down ? Curves.easeOut : _spring,
          child: Material(
            color: fill,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(widget.radius),
              side: outline
                  ? BorderSide(color: c.outlineVariant, width: 2)
                  : BorderSide.none,
            ),
            child: InkWell(
              onTap: widget.onPressed,
              onHighlightChanged: (bool down) => setState(() => _down = down),
              splashColor: ink.withValues(alpha: 0.18),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, size: 20, color: ink),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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
