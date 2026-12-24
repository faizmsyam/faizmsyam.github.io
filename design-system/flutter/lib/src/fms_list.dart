import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Kotak berisi beberapa [FmsListTile] dengan garis di antaranya.
class FmsList extends StatelessWidget {
  const FmsList({super.key, required this.children, this.radius});

  final List<Widget> children;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          radius ?? fms.by(fms.boxRadius, fms.radius + 2),
        ),
        side: BorderSide(color: c.outlineVariant, width: fms.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (int i, Widget child) in children.indexed) ...[
            if (i > 0)
              Divider(
                height: fms.line,
                thickness: fms.line,
                color: c.outlineVariant,
              ),
            child,
          ],
        ],
      ),
    );
  }
}

/// Satu baris: ikon, judul, keterangan, dan sesuatu di kanan.
class FmsListTile extends StatelessWidget {
  const FmsListTile({
    super.key,
    required this.title,
    this.caption,
    this.icon,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? caption;
  final IconData? icon;

  /// Mengganti [icon], misalnya dengan avatar.
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double side = fms.by(42, 32);
    return MergeSemantics(
      child: Semantics(
        button: onTap != null ? true : null,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: fms.cellHeight + 8),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: fms.cellPad,
                vertical: fms.by(10, 8),
              ),
              child: Row(
                spacing: fms.by(14, 11),
                children: [
                  if (leading != null)
                    leading!
                  else if (icon != null)
                    Container(
                      width: side,
                      height: side,
                      decoration: BoxDecoration(
                        color: c.primaryContainer,
                        borderRadius: BorderRadius.circular(fms.buttonRadius),
                      ),
                      child: Icon(
                        icon,
                        size: fms.by(22, 18),
                        color: c.onPrimaryContainer,
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: fms.text,
                            height: 1.35,
                            fontWeight: fms.by(fms.bold, fms.semi),
                          ),
                        ),
                        if (caption != null)
                          Text(
                            caption!,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: fms.text - 2,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null)
                    DefaultTextStyle.merge(
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: fms.text,
                        fontWeight: fms.by(fms.bold, FontWeight.w400),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      child: trailing!,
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
