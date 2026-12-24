import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Panel setinggi layar dari samping. Geser ke arah datangnya untuk menutup.
/// Selesai dengan true hanya kalau tombol utamanya ditekan.
Future<bool> showFmsDrawer(
  BuildContext context, {
  required String title,
  required Widget child,
  String? applyLabel,
  String? resetLabel,
  VoidCallback? onReset,
  bool left = false,
  double width = 380,
}) async {
  final FmsTokens fms = FmsTokens.of(context);
  final double from = left ? -1 : 1;
  final bool? applied = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: fms.say('Tutup', 'Close'),
    barrierColor: Colors.black.withValues(alpha: fms.by(0.5, 0.4)),
    transitionDuration: fms.time(420),
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> a,
          Animation<double> _,
          Widget child,
        ) {
          final bool leaving = a.status == AnimationStatus.reverse;
          final double t = leaving
              ? a.value
              : (fms.lively ? fms.spring : Curves.easeOutCubic).transform(
                  a.value,
                );
          return FractionalTranslation(
            translation: Offset(from * (1 - t), 0),
            child: child,
          );
        },
    pageBuilder:
        (
          BuildContext context,
          Animation<double> enter,
          Animation<double> exit,
        ) => Align(
          alignment: left ? Alignment.centerLeft : Alignment.centerRight,
          child: _FmsDrawerPanel(
            title: title,
            applyLabel: applyLabel,
            resetLabel: resetLabel,
            onReset: onReset,
            left: left,
            width: width,
            child: child,
          ),
        ),
  );
  return applied ?? false;
}

class _FmsDrawerPanel extends StatefulWidget {
  const _FmsDrawerPanel({
    required this.title,
    required this.child,
    required this.applyLabel,
    required this.resetLabel,
    required this.onReset,
    required this.left,
    required this.width,
  });

  final String title;
  final Widget child;
  final String? applyLabel;
  final String? resetLabel;
  final VoidCallback? onReset;
  final bool left;
  final double width;

  @override
  State<_FmsDrawerPanel> createState() => _FmsDrawerPanelState();
}

class _FmsDrawerPanelState extends State<_FmsDrawerPanel> {
  double _drag = 0;
  bool _held = false;

  double get _out => widget.left ? -1 : 1;

  void _end(DragEndDetails details) {
    final double wide = context.size?.width ?? widget.width;
    final double speed = details.velocity.pixelsPerSecond.dx * _out;
    if (_drag * _out > wide * 0.4 || (speed > 500 && _drag * _out > 20)) {
      Navigator.of(context).pop(false);
    } else {
      setState(() {
        _drag = 0;
        _held = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double screen = MediaQuery.sizeOf(context).width;
    final double width = widget.width.clamp(0, screen - 44).toDouble();
    final double side = fms.boxPad + 4;
    final RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(fms.buttonRadius),
    );
    final Size tall = Size(0, fms.buttonHeight);
    final TextStyle words = TextStyle(fontSize: fms.text, fontWeight: fms.bold);

    return GestureDetector(
      onHorizontalDragStart: (_) => setState(() => _held = true),
      onHorizontalDragUpdate: (DragUpdateDetails d) => setState(() {
        final double next = _drag + d.delta.dx;
        // It resists being pulled further onto the screen.
        _drag = next * _out > 0 ? next : _drag + d.delta.dx * 0.12;
      }),
      onHorizontalDragEnd: _end,
      child: AnimatedContainer(
        duration: _held ? Duration.zero : fms.time(320),
        curve: fms.lively ? fms.spring : Curves.easeOut,
        width: width,
        height: double.infinity,
        transform: Matrix4.translationValues(_drag, 0, 0),
        decoration: BoxDecoration(
          color: c.surface,
          boxShadow: [
            ...fms.lift(),
            // Covers the gap when the spring overshoots the edge.
            BoxShadow(color: c.surface, offset: Offset(_out * 40, 0)),
          ],
        ),
        child: Material(
          color: c.surface,
          child: SafeArea(
            left: widget.left,
            right: !widget.left,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: EdgeInsets.fromLTRB(side, 10, 10, 10),
                  decoration: BoxDecoration(
                    border: fms.corporate
                        ? Border(bottom: BorderSide(color: c.outlineVariant))
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            widget.title,
                            style: TextStyle(
                              color: c.onSurface,
                              fontSize: fms.font(22),
                              height: 1.25,
                              fontWeight: fms.by(fms.heavy, fms.semi),
                            ),
                          ),
                        ),
                      ),
                      FmsIconTap(
                        Icons.close_rounded,
                        label: fms.say('Tutup', 'Close'),
                        onTap: () => Navigator.of(context).pop(false),
                        color: c.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(side, 8, side, 18),
                    child: widget.child,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: side, vertical: 12),
                  decoration: BoxDecoration(
                    color: fms.by(null, c.surfaceContainerHighest),
                    border: Border(top: BorderSide(color: c.outlineVariant)),
                  ),
                  child: Row(
                    spacing: fms.gap,
                    children: [
                      if (widget.onReset != null)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: widget.onReset,
                            style: OutlinedButton.styleFrom(
                              minimumSize: tall,
                              backgroundColor: c.surface,
                              foregroundColor: c.onSurface,
                              textStyle: words,
                              side: BorderSide(
                                color: c.outlineVariant,
                                width: fms.line,
                              ),
                              shape: shape,
                            ),
                            child: Text(
                              widget.resetLabel ??
                                  fms.say('Hapus pilihan', 'Clear'),
                            ),
                          ),
                        ),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: FilledButton.styleFrom(
                            minimumSize: tall,
                            backgroundColor: c.primary,
                            foregroundColor: c.onPrimary,
                            textStyle: words,
                            shape: shape,
                          ),
                          child: Text(
                            widget.applyLabel ?? fms.say('Terapkan', 'Apply'),
                          ),
                        ),
                      ),
                    ],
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
