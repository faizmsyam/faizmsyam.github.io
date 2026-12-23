import 'package:material_ui/material_ui.dart';

/// Confirmation dialog that grows out of the widget that opened it.
/// Completes with true only when the main button is pressed.
Future<bool> showFmsDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batal',
  bool danger = false,
  double radius = 14,
}) async {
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
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 420),
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> a,
          Animation<double> _,
          Widget child,
        ) {
          const Curve spring = Cubic(0.34, 1.55, 0.64, 1);
          final double t = a.status == AnimationStatus.reverse
              ? a.value
              : spring.transform(a.value);
          return Opacity(
            opacity: (a.value * 3).clamp(0.0, 1.0),
            child: Transform.scale(
              alignment: origin,
              scale: 0.3 + 0.7 * t,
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
            borderRadius: BorderRadius.circular(radius),
          );

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 390),
                child: Material(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(radius * 1.6),
                  child: Padding(
                    padding: const EdgeInsets.all(26),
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
                              fontSize: 24,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          message,
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.end,
                            children: [
                              OutlinedButton(
                                onPressed: () => Navigator.pop(context, false),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(64, 48),
                                  foregroundColor: c.onSurface,
                                  side: BorderSide(
                                    color: c.outlineVariant,
                                    width: 2,
                                  ),
                                  shape: shape,
                                ),
                                child: Text(cancelLabel),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(64, 48),
                                  backgroundColor: danger ? c.error : c.primary,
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
          );
        },
  );
  return answer ?? false;
}
