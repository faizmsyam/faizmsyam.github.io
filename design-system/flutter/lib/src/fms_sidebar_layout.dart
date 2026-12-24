import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Kolom samping berlebar tetap di sebelah isi yang mengambil sisanya.
///
/// Kalau isinya tersisa kurang dari 60%, kolomnya pindah ke atas.
class FmsSidebarLayout extends StatelessWidget {
  const FmsSidebarLayout({
    super.key,
    required this.side,
    required this.child,
    this.width = 190,
    this.end = false,
    this.visible = true,
  });

  final Widget side;
  final Widget child;

  /// Lebar kolom samping.
  final double width;

  /// Kolomnya di kanan.
  final bool end;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double gap = fms.gap * 2;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final bool stacked = (box.maxWidth - width - gap) < box.maxWidth * 0.6;
        final BorderSide line = BorderSide(color: c.outlineVariant);
        final Widget panel = Container(
          width: stacked ? double.infinity : width,
          padding: fms.corporate
              ? (stacked
                    ? const EdgeInsets.only(bottom: 12)
                    : EdgeInsets.only(
                        left: end ? gap : 0,
                        right: end ? 0 : gap,
                      ))
              : EdgeInsets.all(fms.boxPad),
          decoration: fms.corporate
              ? BoxDecoration(
                  border: stacked
                      ? Border(bottom: line)
                      : end
                      ? Border(left: line)
                      : Border(right: line),
                )
              : BoxDecoration(
                  color: c.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(fms.boxRadius),
                ),
          child: side,
        );
        final Widget folding = ExcludeFocus(
          excluding: !visible,
          child: ExcludeSemantics(
            excluding: !visible,
            child: AnimatedOpacity(
              duration: fms.time(200),
              opacity: visible ? 1 : 0,
              // The room it took is given back while it slides under the edge.
              child: ClipRect(
                child: AnimatedAlign(
                  duration: fms.time(320),
                  curve: Curves.easeOutCubic,
                  alignment: stacked
                      ? Alignment.bottomCenter
                      : end
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  widthFactor: stacked || visible ? 1 : 0,
                  heightFactor: !stacked || visible ? 1 : 0,
                  child: Padding(
                    padding: stacked
                        ? EdgeInsets.only(bottom: gap)
                        : EdgeInsets.only(
                            left: end ? gap : 0,
                            right: end ? 0 : gap,
                          ),
                    child: panel,
                  ),
                ),
              ),
            ),
          ),
        );
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [folding, child],
          );
        }
        final Widget content = Expanded(child: child);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: end ? [content, folding] : [folding, content],
        );
      },
    );
  }
}
