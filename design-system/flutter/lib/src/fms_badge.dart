import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Label kecil untuk status. Setiap status punya bentuk sendiri, bukan hanya warna.
class FmsBadge extends StatefulWidget {
  const FmsBadge(
    this.text, {
    super.key,
    this.tone = FmsTone.brand,
    this.dot = false,
    this.live = false,
  });

  final String text;
  final FmsTone tone;

  /// Titik di depan teks: penuh saat [live], kosong saat tidak.
  final bool dot;

  /// Titik yang berdenyut, untuk sesuatu yang sedang aktif.
  final bool live;

  @override
  State<FmsBadge> createState() => _FmsBadgeState();
}

class _FmsBadgeState extends State<FmsBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(FmsBadge old) {
    super.didUpdateWidget(old);
    _run();
  }

  void _run() {
    final bool still = MediaQuery.disableAnimationsOf(context);
    if (widget.live && !still) {
      if (!_beat.isAnimating) _beat.repeat();
    } else {
      _beat.stop();
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color ink = widget.tone.of(c);
    final IconData? shape = switch (widget.tone) {
      FmsTone.ok => Icons.check_rounded,
      FmsTone.warn => Icons.contrast_rounded,
      FmsTone.bad => Icons.priority_high_rounded,
      _ => null,
    };
    final double dot = fms.by(9, 7);
    final Widget? mark = widget.dot || widget.live
        ? AnimatedBuilder(
            animation: _beat,
            builder: (BuildContext context, Widget? child) => Container(
              width: dot,
              height: dot,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.live ? ink : null,
                border: Border.all(color: ink, width: 2),
                boxShadow: !widget.live
                    ? null
                    : [
                        BoxShadow(
                          color: ink.withValues(
                            alpha: 0.5 * (1 - _beat.value).clamp(0, 1),
                          ),
                          spreadRadius:
                              fms.by(8, 5) * (_beat.value / 0.7).clamp(0, 1),
                        ),
                      ],
              ),
            ),
          )
        : shape == null
        ? null
        : Icon(shape, size: fms.by(14, 12), color: ink);
    return Container(
      constraints: BoxConstraints(minHeight: fms.by(28, 23)),
      padding: EdgeInsets.symmetric(horizontal: fms.by(11, 8)),
      decoration: BoxDecoration(
        color: widget.tone.fill(c),
        borderRadius: BorderRadius.circular(fms.smallRadius.clamp(3, 14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (mark != null) mark,
          Text(
            widget.text,
            style: TextStyle(
              color: ink,
              fontSize: fms.by(fms.text - 2, fms.text - 3),
              fontWeight: fms.by(fms.bold, fms.semi),
            ),
          ),
        ],
      ),
    );
  }
}

/// Angka hitungan yang membesar sebentar saat bertambah.
class FmsCount extends StatelessWidget {
  const FmsCount(this.value, {super.key, this.max = 99});

  final int value;

  /// Di atas angka ini ditulis dengan tanda tambah.
  final int max;

  @override
  Widget build(BuildContext context) {
    if (value <= 0) return const SizedBox.shrink();
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double height = fms.by(22, 19);
    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(value),
      tween: Tween<double>(begin: fms.by(1.6, 1), end: 1),
      duration: fms.time(500),
      curve: fms.spring,
      builder: (BuildContext context, double t, Widget? child) =>
          Transform.scale(scale: t, child: child),
      child: Container(
        height: height,
        constraints: BoxConstraints(minWidth: height),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: c.error,
          borderRadius: BorderRadius.circular(height),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            value > max ? '$max+' : '$value',
            style: TextStyle(
              color: c.onError,
              fontSize: fms.text - 3,
              height: 1.1,
              fontWeight: fms.bold,
            ),
          ),
        ),
      ),
    );
  }
}
