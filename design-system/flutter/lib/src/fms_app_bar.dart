import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Page with a large title that shrinks between the icons while scrolling.
class FmsCollapsingPage extends StatelessWidget {
  const FmsCollapsingPage({
    super.key,
    required this.title,
    required this.slivers,
    this.actions = const [],
    this.onBack,
    this.radius,
  });

  final String title;
  final List<Widget> slivers;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final double radius = this.radius ?? fms.radius;
    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _CollapsingHeader(
            title: title,
            actions: actions,
            onBack: onBack ?? () => Navigator.maybePop(context),
            radius: radius,
            top: MediaQuery.paddingOf(context).top,
          ),
        ),
        ...slivers,
      ],
    );
  }
}

class _CollapsingHeader extends SliverPersistentHeaderDelegate {
  const _CollapsingHeader({
    required this.title,
    required this.actions,
    required this.onBack,
    required this.radius,
    required this.top,
  });

  final String title;
  final List<Widget> actions;
  final VoidCallback onBack;
  final double radius;
  final double top;

  @override
  double get minExtent => 56 + top;

  @override
  double get maxExtent => 124 + top;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsTokens fms = FmsTokens.of(context);
    final Color ink = fms.by(c.onPrimary, c.onSurface);
    final double t = (shrink / (maxExtent - minExtent)).clamp(0.0, 1.0);
    // Move sideways first, so the title never crosses the back arrow.
    final double side = (t * 1.8).clamp(0.0, 1.0);

    return Material(
      color: fms.by(c.primary, c.surface),
      clipBehavior: Clip.antiAlias,
      shape: fms.corporate
          ? Border(
              bottom: BorderSide(color: c.outlineVariant, width: fms.line),
            )
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(radius * 1.5 * (1 - t)),
              ),
            ),
      child: IconTheme(
        data: IconThemeData(color: ink),
        child: Stack(
          children: [
            Positioned(
              left: 4,
              top: top + 4,
              child: IconButton(
                tooltip: 'Kembali',
                onPressed: onBack,
                icon: Icon(Icons.arrow_back_rounded, color: ink),
              ),
            ),
            Positioned(
              right: 4,
              top: top + 4,
              child: Row(children: actions),
            ),
            Positioned(
              left: 20 + 40 * side,
              top: top + 62 - 56 * t,
              height: 44,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: ink,
                    fontSize: fms.by(36, 26) - fms.by(17, 9) * t,
                    fontWeight: fms.heavy,
                    letterSpacing: fms.by(-1, -0.4) + fms.by(0.7, 0.2) * t,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_CollapsingHeader old) =>
      old.title != title ||
      old.actions != actions ||
      old.radius != radius ||
      old.top != top;
}
