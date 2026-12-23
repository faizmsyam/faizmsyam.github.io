import 'package:material_ui/material_ui.dart';

class FmsOption {
  const FmsOption(this.title, {this.caption, this.trailing});

  final String title;
  final String? caption;
  final String? trailing;
}

/// Single choice cards. One colored marker glides between them.
class FmsRadioCards extends StatelessWidget {
  const FmsRadioCards({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.radius = 14,
  });

  final List<FmsOption> options;
  final int selected;
  final ValueChanged<int> onChanged;
  final double radius;

  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _gap = 8;

  Widget _card(int i, double height, ColorScheme c) {
    final FmsOption option = options[i];
    final bool on = i == selected;
    final String? caption = option.caption;
    final String? trailing = option.trailing;
    final Color ink = on ? c.onPrimary : c.onSurface;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(i),
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: on ? Colors.transparent : c.outlineVariant,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (caption != null)
                      Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: on ? ink : c.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 12),
                Text(
                  trailing,
                  style: TextStyle(
                    color: ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double height = MediaQuery.textScalerOf(context).scale(66);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedPositioned(
          duration: const Duration(milliseconds: 450),
          curve: _spring,
          top: selected * (height + _gap),
          left: 0,
          right: 0,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.primary,
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(height: _gap),
              _card(i, height, c),
            ],
          ],
        ),
      ],
    );
  }
}
