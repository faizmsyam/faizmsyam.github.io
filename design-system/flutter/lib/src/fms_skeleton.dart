import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Placeholder bar. Use it inside [FmsSkeleton].
class FmsBone extends StatelessWidget {
  const FmsBone({super.key, this.width, required this.height, this.corner});

  final double? width;
  final double height;

  /// Kosong berarti mengikuti sudut kecil dari [FmsTokens].
  final double? corner;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          corner ?? FmsTokens.of(context).smallRadius * 0.85,
        ),
      ),
    );
  }
}

/// Sweeps one light across every bone in [child] while [loading] is true.
class FmsSkeleton extends StatefulWidget {
  const FmsSkeleton({super.key, required this.loading, required this.child});

  final bool loading;
  final Widget child;

  @override
  State<FmsSkeleton> createState() => _FmsSkeletonState();
}

class _FmsSkeletonState extends State<FmsSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.loading) return widget.child;
    final ColorScheme c = Theme.of(context).colorScheme;

    return Semantics(
      label: 'Memuat',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _sweep,
        builder: (BuildContext context, Widget? child) => ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (Rect bounds) => LinearGradient(
            begin: const Alignment(-1, -0.3),
            end: const Alignment(1, 0.3),
            colors: [
              c.outlineVariant,
              c.surfaceContainerHighest,
              c.outlineVariant,
            ],
            stops: const [0.35, 0.5, 0.65],
            transform: _Slide(_sweep.value * 3 - 1.5),
          ).createShader(bounds),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

class _Slide extends GradientTransform {
  const _Slide(this.shift);

  final double shift;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * shift, 0, 0);
}
