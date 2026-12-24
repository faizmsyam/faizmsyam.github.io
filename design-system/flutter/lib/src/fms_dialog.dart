import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Confirmation dialog that grows out of the widget that opened it.
/// Completes with true only when the main button is pressed.
Future<bool> showFmsDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batal',
  bool danger = false,
  double? radius,
}) async {
  final FmsTokens fms = FmsTokens.of(context);
  // Turn the opener's center into an alignment on the screen.
  final RenderBox? box = context.findRenderObject() as RenderBox?;
  final Size screen = MediaQuery.sizeOf(context);
  Alignment origin = Alignment.center;
  if (box != null && box.hasSize) {
    final Offset at = box.localToGlobal(box.size.center(Offset.zero));
    origin = Alignment(
      at.dx / screen.width * 2 - 1,
      at.dy / screen.height * 2 - 1,
    );
  }

  final bool? answer = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: cancelLabel,
    barrierColor: Colors.black.withValues(alpha: fms.by(0.55, 0.4)),
    transitionDuration: fms.time(420),
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> a,
          Animation<double> _,
          Widget child,
        ) {
          final double t = a.status == AnimationStatus.reverse
              ? a.value
              : fms.spring.transform(a.value);
          // Grows out of the opener in Global, only settles in Corporate.
          final double from = fms.lively ? 0.3 : 0.97;
          return Opacity(
            opacity: (a.value * 3).clamp(0.0, 1.0),
            child: Transform.scale(
              alignment: origin,
              scale: from + (1 - from) * t,
              child: child,
            ),
          );
        },
    pageBuilder:
        (
          BuildContext context,
          Animation<double> enter,
          Animation<double> exit,
        ) {
          final ColorScheme c = Theme.of(context).colorScheme;
          final RoundedRectangleBorder shape = RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fms.buttonRadius),
          );
          final Size button = Size(64, fms.buttonHeight);
          final EdgeInsets inset = EdgeInsets.symmetric(
            horizontal: fms.buttonPad - 2,
          );
          final TextStyle words = TextStyle(
            fontSize: fms.text,
            fontWeight: fms.bold,
          );

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: fms.by(422, 452)),
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      radius ?? fms.boxRadius,
                    ),
                    boxShadow: fms.lift(),
                  ),
                  child: Material(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(
                      radius ?? fms.boxRadius,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(fms.boxPad + fms.by(8, 4)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: TextStyle(
                                color: c.onSurface,
                                fontSize: fms.font(24),
                                height: 1.2,
                                fontWeight: fms.by(fms.heavy, fms.bold),
                              ),
                            ),
                          ),
                          SizedBox(height: fms.by(8, 6)),
                          Text(
                            message,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: fms.by(fms.text, fms.text - 1),
                              height: 1.5,
                            ),
                          ),
                          SizedBox(height: fms.by(22, 18)),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Wrap(
                              spacing: fms.gap,
                              runSpacing: fms.gap,
                              alignment: WrapAlignment.end,
                              children: [
                                OutlinedButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: button,
                                    padding: inset,
                                    textStyle: words,
                                    foregroundColor: c.onSurface,
                                    side: BorderSide(
                                      color: c.outlineVariant,
                                      width: fms.line,
                                    ),
                                    shape: shape,
                                  ),
                                  child: Text(cancelLabel),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: FilledButton.styleFrom(
                                    minimumSize: button,
                                    padding: inset,
                                    textStyle: words,
                                    backgroundColor: danger
                                        ? c.error
                                        : c.primary,
                                    foregroundColor: danger
                                        ? c.onError
                                        : c.onPrimary,
                                    shape: shape,
                                  ),
                                  child: Text(confirmLabel),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
  );
  return answer ?? false;
}
