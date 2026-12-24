import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Kotak serbaguna dengan judul, isi bebas, dan baris aksi.
class FmsPanel extends StatelessWidget {
  const FmsPanel({
    super.key,
    this.title,
    this.caption,
    this.action,
    required this.child,
    this.actions = const [],
    this.onTap,
    this.radius,
  });

  final String? title;
  final String? caption;

  /// Widget kecil di pojok kanan atas.
  final Widget? action;
  final Widget child;

  /// Tombol di baris bawah.
  final List<Widget> actions;

  /// Membuat seluruh kartu bisa ditekan.
  final VoidCallback? onTap;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      button: onTap != null ? true : null,
      child: Material(
        color: c.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            radius ?? fms.by(fms.boxRadius, fms.radius + 2),
          ),
          side: BorderSide(color: c.outlineVariant, width: fms.line),
        ),
        child: InkWell(
          onTap: onTap,
          canRequestFocus: onTap != null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    fms.boxPad,
                    fms.boxPad,
                    fms.boxPad,
                    0,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                title!,
                                style: TextStyle(
                                  color: c.onSurface,
                                  fontSize: fms.by(fms.text + 2, fms.text),
                                  height: 1.3,
                                  fontWeight: fms.by(fms.heavy, fms.semi),
                                ),
                              ),
                            ),
                            if (caption != null)
                              Text(
                                caption!,
                                style: TextStyle(
                                  color: c.onSurfaceVariant,
                                  fontSize: fms.by(fms.text - 1, fms.text - 2),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (action != null) action!,
                    ],
                  ),
                ),
              Padding(
                padding: EdgeInsets.all(fms.boxPad),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: c.onSurface, fontSize: fms.text),
                  child: child,
                ),
              ),
              if (actions.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: fms.boxPad,
                    vertical: fms.boxPad - 5,
                  ),
                  decoration: BoxDecoration(
                    color: fms.by(null, c.surfaceContainerHighest),
                    border: Border(
                      top: BorderSide(color: c.outlineVariant, width: fms.line),
                    ),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: fms.gap,
                    runSpacing: fms.gap,
                    children: actions,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
