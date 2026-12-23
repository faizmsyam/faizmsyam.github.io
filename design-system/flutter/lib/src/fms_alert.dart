import 'package:material_ui/material_ui.dart';

enum FmsAlertTone { success, warning, danger }

/// Message inside the page. It folds away when dismissed.
class FmsAlert extends StatefulWidget {
  const FmsAlert({
    super.key,
    required this.title,
    required this.message,
    this.tone = FmsAlertTone.success,
    this.onDismissed,
    this.radius = 14,
  });

  final String title;
  final String message;
  final FmsAlertTone tone;
  final VoidCallback? onDismissed;
  final double radius;

  @override
  State<FmsAlert> createState() => _FmsAlertState();
}

class _FmsAlertState extends State<FmsAlert>
    with SingleTickerProviderStateMixin {
  late final AnimationController _show = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );
  late final Animation<double> _size = CurvedAnimation(
    parent: _show,
    curve: Curves.easeOutCubic,
  );

  Future<void> _dismiss() async {
    await _show.reverse();
    widget.onDismissed?.call();
  }

  @override
  void dispose() {
    _show.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool dark = c.brightness == Brightness.dark;
    final (Color tone, IconData icon) = switch (widget.tone) {
      FmsAlertTone.success => (
        dark ? const Color(0xFF5FD697) : const Color(0xFF16794A),
        Icons.check_rounded,
      ),
      FmsAlertTone.warning => (
        dark ? const Color(0xFFFFC65C) : const Color(0xFF9A5700),
        Icons.warning_amber_rounded,
      ),
      FmsAlertTone.danger => (c.error, Icons.info_outline_rounded),
    };

    return SizeTransition(
      sizeFactor: _size,
      child: FadeTransition(
        opacity: _show,
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
            decoration: BoxDecoration(
              color: Color.alphaBlend(tone.withValues(alpha: 0.13), c.surface),
              borderRadius: BorderRadius.circular(widget.radius),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: tone,
                    borderRadius: BorderRadius.circular(
                      widget.radius.clamp(6.0, 19.0),
                    ),
                  ),
                  child: Icon(icon, size: 22, color: c.surface),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        widget.message,
                        style: TextStyle(color: c.onSurface, fontSize: 15),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup pesan',
                  onPressed: _dismiss,
                  icon: Icon(Icons.close_rounded, color: c.onSurface),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
