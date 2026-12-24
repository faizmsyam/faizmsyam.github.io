import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

enum FmsAlertTone { success, warning, danger }

/// Message inside the page. It folds away when dismissed.
class FmsAlert extends StatefulWidget {
  const FmsAlert({
    super.key,
    required this.title,
    required this.message,
    this.tone = FmsAlertTone.success,
    this.onDismissed,
    this.radius,
  });

  final String title;
  final String message;
  final FmsAlertTone tone;
  final VoidCallback? onDismissed;
  final double? radius;

  @override
  State<FmsAlert> createState() => _FmsAlertState();
}

class _FmsAlertState extends State<FmsAlert>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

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
            padding: _fms.by(
              const EdgeInsets.fromLTRB(14, 12, 6, 12),
              const EdgeInsets.fromLTRB(12, 4, 2, 4),
            ),
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                tone.withValues(alpha: _fms.by(0.13, 0.07)),
                c.surface,
              ),
              borderRadius: BorderRadius.circular(_radius),
              border: _fms.corporate
                  ? Border.all(
                      color: Color.alphaBlend(
                        tone.withValues(alpha: 0.32),
                        c.surface,
                      ),
                    )
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: _fms.by(38, 20),
                  height: _fms.by(38, 20),
                  decoration: BoxDecoration(
                    color: _fms.by(tone, Colors.transparent),
                    borderRadius: BorderRadius.circular(
                      _radius.clamp(6.0, 19.0),
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: _fms.by(22, 20),
                    color: _fms.by(c.surface, tone),
                  ),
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
                          fontSize: _fms.text,
                          fontWeight: _fms.bold,
                        ),
                      ),
                      Text(
                        widget.message,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: _fms.font(15),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup pesan',
                  onPressed: _dismiss,
                  icon: Icon(
                    Icons.close_rounded,
                    size: _fms.by(24, 18),
                    color: c.onSurface,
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
