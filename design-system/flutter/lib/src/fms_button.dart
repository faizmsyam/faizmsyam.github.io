import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

enum FmsButtonVariant { primary, soft, outline, danger }

/// Button with a springy press. Pass a null [onPressed] to disable it.
class FmsButton extends StatefulWidget {
  const FmsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = FmsButtonVariant.primary,
    this.radius,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final FmsButtonVariant variant;
  final double? radius;

  @override
  State<FmsButton> createState() => _FmsButtonState();
}

class _FmsButtonState extends State<FmsButton> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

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
        duration: _fms.time(200),
        child: AnimatedScale(
          scale: _down ? _fms.press(0.93) : 1,
          duration: Duration(milliseconds: _down ? 90 : 450),
          curve: _down ? Curves.easeOut : _fms.spring,
          child: Material(
            color: fill,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_radius),
              side: outline
                  ? BorderSide(color: c.outlineVariant, width: _fms.line)
                  : BorderSide.none,
            ),
            child: InkWell(
              onTap: widget.onPressed,
              onHighlightChanged: (bool down) => setState(() => _down = down),
              splashColor: ink.withValues(alpha: 0.18),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: _fms.buttonHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: _fms.buttonPad),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, size: _fms.by(20, 18), color: ink),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: ink,
                          fontSize: _fms.font(15),
                          fontWeight: _fms.bold,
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
