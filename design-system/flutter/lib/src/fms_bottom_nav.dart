import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

class FmsNavItem {
  const FmsNavItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// Bottom navigation. The active item widens to show its label.
class FmsBottomNav extends StatelessWidget {
  const FmsBottomNav({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    this.radius,
  });

  final List<FmsNavItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final double? radius;
  static const Duration _time = Duration(milliseconds: 420);

  Widget _item(int i, double width, ColorScheme c, FmsTokens fms) {
    final FmsNavItem item = items[i];
    final bool on = i == index;
    final Color ink = on ? fms.onPick(c) : c.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: on,
      label: item.label,
      excludeSemantics: true,
      onTap: () => onChanged(i),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(i),
        child: AnimatedContainer(
          duration: _time,
          curve: Curves.easeOutQuint,
          width: width,
          height: fms.by(54, 40),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: on ? fms.pick(c) : fms.pick(c).withValues(alpha: 0),
            borderRadius: BorderRadius.circular(
              (radius ?? fms.radius) * fms.by(1.4, 1),
            ),
          ),
          child: OverflowBox(
            minWidth: 0,
            maxWidth: double.infinity,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  key: ValueKey<bool>(on),
                  tween: Tween<double>(begin: on ? 0 : 1, end: 1),
                  duration: _time,
                  curve: fms.spring,
                  builder: (BuildContext context, double t, Widget? child) =>
                      Transform.translate(
                        offset: Offset(0, 9 * (1 - t)),
                        child: Transform.scale(
                          scale: 0.6 + 0.4 * t,
                          child: child,
                        ),
                      ),
                  child: Icon(item.icon, size: fms.by(25, 20), color: ink),
                ),
                AnimatedSize(
                  duration: _time,
                  curve: Curves.easeOutQuint,
                  child: on
                      ? Padding(
                          padding: const EdgeInsets.only(left: 9),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            style: TextStyle(
                              color: ink,
                              fontSize: fms.font(15),
                              fontWeight: fms.bold,
                            ),
                          ),
                        )
                      : const SizedBox(height: 25),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final double radius = this.radius ?? fms.radius;
    final ColorScheme c = Theme.of(context).colorScheme;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Container(
        padding: EdgeInsets.all(fms.by(8, 4)),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(
            fms.by(radius * 1.4 + 8, radius + 4),
          ),
          border: Border.all(color: c.outlineVariant, width: fms.line),
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            // The active item takes 2.3 shares, every other item takes one.
            final double share = box.maxWidth / (items.length + 1.3);
            return Row(
              children: [
                for (int i = 0; i < items.length; i++)
                  _item(i, i == index ? share * 2.3 : share, c, fms),
              ],
            );
          },
        ),
      ),
    );
  }
}
