import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu hal di tengah layar, dengan kepala di atas dan catatan di dasar.
///
/// Kalau layarnya pendek, isinya bisa digulir dan tidak terpotong.
class FmsCenter extends StatelessWidget {
  const FmsCenter({
    super.key,
    required this.child,
    this.header,
    this.footer,
    this.maxWidth = 300,
  });

  final Widget child;
  final Widget? header;
  final Widget? footer;

  /// Lebar terbesar isi di tengah.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final Widget body = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );
    return ColoredBox(
      color: fms.by(c.surface, c.surfaceContainerHighest),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) =>
            SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: box.maxHeight.isFinite ? box.maxHeight : 0,
                  minWidth: box.maxWidth,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: fms.by(fms.text + 2, fms.text),
                          fontWeight: fms.heavy,
                        ),
                        child: header ?? const SizedBox(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: fms.corporate
                          ? Container(
                              padding: EdgeInsets.all(fms.boxPad * 1.5),
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius: BorderRadius.circular(
                                  fms.boxRadius,
                                ),
                                border: Border.all(color: c.outlineVariant),
                              ),
                              child: body,
                            )
                          : body,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: DefaultTextStyle.merge(
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: fms.by(fms.text - 1, fms.text - 2),
                        ),
                        child: footer ?? const SizedBox(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ),
    );
  }
}
