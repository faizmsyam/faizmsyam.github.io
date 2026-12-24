import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Garis kemajuan dengan angka yang ikut menghitung.
class FmsProgressBar extends StatefulWidget {
  const FmsProgressBar({
    super.key,
    required this.value,
    required this.label,
    this.caption,
    this.doneLabel,
    this.failed = false,
    this.width = 360,
  });

  /// 0 sampai 1. null berarti lamanya tidak diketahui.
  final double? value;
  final String label;
  final String? caption;
  final String? doneLabel;
  final bool failed;
  final double width;

  @override
  State<FmsProgressBar> createState() => _FmsProgressBarState();
}

class _FmsProgressBarState extends State<FmsProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  bool get _done => (widget.value ?? 0) >= 1 && !widget.failed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(FmsProgressBar old) {
    super.didUpdateWidget(old);
    _sync();
  }

  /// Stripes only run while something is really going on.
  void _sync() {
    final bool busy =
        !_done &&
        !widget.failed &&
        !MediaQuery.disableAnimationsOf(context) &&
        (FmsTokens.of(context).lively || widget.value == null);
    if (busy && !_run.isAnimating) _run.repeat();
    if (!busy) _run.stop();
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color hue = widget.failed
        ? c.error
        : _done
        ? FmsTone.ok.of(c)
        : c.primary;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.width),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: widget.value?.clamp(0, 1) ?? 0),
        duration: fms.time(460),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double at, Widget? _) => Semantics(
          label: widget.label,
          value: widget.value == null
              ? null
              : '${(widget.value! * 100).round()}%',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: fms.by(8, 6),
            children: [
              ExcludeSemantics(
                child: Row(
                  children: [
                    if (_done)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Icon(Icons.check_rounded, size: 20, color: hue),
                      ),
                    Expanded(
                      child: Text(
                        _done ? widget.doneLabel ?? widget.label : widget.label,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: fms.text,
                          fontWeight: fms.by(fms.bold, fms.semi),
                        ),
                      ),
                    ),
                    if (widget.value != null)
                      Text(
                        '${(at * 100).round()}%',
                        style: TextStyle(
                          color: fms.by(c.onSurface, c.onSurfaceVariant),
                          fontSize: fms.by(fms.text, fms.text - 1),
                          fontWeight: fms.by(fms.heavy, fms.semi),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
              ),
              AnimatedBuilder(
                animation: _run,
                builder: (BuildContext context, Widget? _) => CustomPaint(
                  size: Size(double.infinity, fms.by(14, 8)),
                  painter: _LinearPainter(
                    at: widget.value == null ? null : at,
                    run: _run.value,
                    hue: hue,
                    back: fms.by(
                      Color.alphaBlend(hue.withValues(alpha: 0.24), c.surface),
                      c.surfaceContainerHighest,
                    ),
                    radius: fms.by(fms.radius, 99),
                    stripes: fms.lively && _run.isAnimating,
                  ),
                ),
              ),
              if (widget.caption != null)
                Text(
                  widget.caption!,
                  style: TextStyle(
                    color: widget.failed ? c.error : c.onSurfaceVariant,
                    fontSize: fms.by(fms.text - 1, fms.text - 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinearPainter extends CustomPainter {
  const _LinearPainter({
    required this.at,
    required this.run,
    required this.hue,
    required this.back,
    required this.radius,
    required this.stripes,
  });

  final double? at;
  final double run;
  final Color hue;
  final Color back;
  final double radius;
  final bool stripes;

  @override
  void paint(Canvas canvas, Size size) {
    final Radius corner = Radius.circular(math.min(radius, size.height / 2));
    final RRect track = RRect.fromRectAndRadius(Offset.zero & size, corner);
    canvas.drawRRect(track, Paint()..color = back);
    canvas.clipRRect(track);
    final Rect filled = at == null
        ? Rect.fromLTWH(
            size.width * 0.62 * (0.5 - 0.5 * math.cos(run * math.pi * 2)),
            0,
            size.width * 0.38,
            size.height,
          )
        : Rect.fromLTWH(0, 0, size.width * at!, size.height);
    final RRect bar = RRect.fromRectAndRadius(filled, corner);
    canvas.drawRRect(bar, Paint()..color = hue);
    if (!stripes || at == null) return;
    canvas.clipRRect(bar);
    final Paint line = Paint()
      ..color = const Color(0x55FFFFFF)
      ..strokeWidth = 8;
    for (double x = -40 + run * 20; x < filled.width + 20; x += 20) {
      canvas.drawLine(
        Offset(x, size.height + 6),
        Offset(x + size.height * 0.5 + 6, -6),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_LinearPainter old) =>
      old.at != at || old.run != run || old.hue != hue || old.back != back;
}
