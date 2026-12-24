import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Teks atau widget yang membuka kartu kecil berpanah.
class FmsPopoverCard extends StatefulWidget {
  const FmsPopoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width = 290,
  });

  final Widget child;
  final WidgetBuilder content;
  final double width;

  @override
  State<FmsPopoverCard> createState() => _FmsPopoverCardState();
}

class _FmsPopoverCardState extends State<FmsPopoverCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return FmsPopover(
      open: _open,
      onClose: () => setState(() => _open = false),
      arrow: true,
      width: widget.width.clamp(0, MediaQuery.sizeOf(context).width - 20),
      padding: EdgeInsets.all(fms.boxPad - fms.by(0, 2)),
      panel: (BuildContext context) => DefaultTextStyle.merge(
        style: TextStyle(color: c.onSurface, fontSize: fms.text),
        child: widget.content(context),
      ),
      child: Semantics(
        button: true,
        expanded: _open,
        child: InkWell(
          onTap: () => setState(() => _open = !_open),
          borderRadius: BorderRadius.circular(fms.smallRadius),
          child: AnimatedContainer(
            duration: fms.time(160),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            decoration: BoxDecoration(
              color: _open
                  ? c.primaryContainer
                  : c.primaryContainer.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(fms.smallRadius),
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(
                color: c.onPrimaryContainer,
                fontSize: fms.text,
                fontWeight: fms.by(fms.bold, fms.semi),
                decoration: _open
                    ? TextDecoration.none
                    : TextDecoration.underline,
                decorationColor: c.onPrimaryContainer,
                decorationThickness: fms.by(2, 1),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
