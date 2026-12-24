import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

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
    this.radius,
  });

  final List<FmsOption> options;
  final int selected;
  final ValueChanged<int> onChanged;
  final double? radius;
  static const double _gap = 8;

  Widget _card(int i, double height, ColorScheme c, FmsTokens fms) {
    final FmsOption option = options[i];
    final bool on = i == selected;
    final String? caption = option.caption;
    final String? trailing = option.trailing;
    final Color ink = on ? fms.by(c.onPrimary, c.onSurface) : c.onSurface;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(i),
        child: Container(
          height: height,
          padding: EdgeInsets.symmetric(horizontal: fms.by(17, 14)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular((radius ?? fms.fieldRadius)),
            border: Border.all(
              color: on
                  ? fms.by(Colors.transparent, c.primary)
                  : c.outlineVariant,
              width: fms.line,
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
                        fontSize: fms.text,
                        fontWeight: fms.bold,
                      ),
                    ),
                    if (caption != null)
                      Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: on && !fms.corporate
                              ? ink
                              : c.onSurfaceVariant,
                          fontSize: fms.font(14),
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
                    fontSize: fms.font(15),
                    fontWeight: fms.bold,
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
    final FmsTokens fms = FmsTokens.of(context);
    final double radius = this.radius ?? fms.fieldRadius;
    final ColorScheme c = Theme.of(context).colorScheme;
    final double height = MediaQuery.textScalerOf(context)
        .scale(fms.by(66, 56));

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedPositioned(
          duration: fms.duration,
          curve: fms.spring,
          top: selected * (height + _gap),
          left: 0,
          right: 0,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fms.pick(c),
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(height: _gap),
              _card(i, height, c, fms),
            ],
          ],
        ),
      ],
    );
  }
}
