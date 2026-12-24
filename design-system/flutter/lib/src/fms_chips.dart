import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Multi-select filter chips that widen to make room for a check mark.
class FmsFilterChips extends StatelessWidget {
  const FmsFilterChips({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.radius,
  });

  final List<String> items;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final double? radius;

  void _toggle(String item) {
    final Set<String> next = {...selected};
    if (!next.add(item)) next.remove(item);
    onChanged(next);
  }

  Widget _chip(String item, ColorScheme c, FmsTokens fms) {
    final bool on = selected.contains(item);
    final Color ink = on ? fms.onPick(c) : c.onSurface;
    final BorderRadius corner = BorderRadius.circular(
      fms.by(
        ((radius ?? fms.radius) * 1.4).clamp(8.0, 22.0),
        fms.smallRadius * 1.5,
      ),
    );

    return Semantics(
      button: true,
      selected: on,
      child: AnimatedContainer(
        duration: fms.time(220),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: on ? fms.pick(c) : fms.pick(c).withValues(alpha: 0),
          borderRadius: corner,
          border: Border.all(
            color: on ? fms.pick(c) : c.outlineVariant,
            width: fms.line,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => _toggle(item),
            child: SizedBox(
              height: fms.chipHeight - fms.by(4, 0),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: fms.buttonPad - fms.by(7, 5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSize(
                      duration: fms.time(250),
                      curve: Curves.easeOut,
                      child: on
                          ? Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: TweenAnimationBuilder<double>(
                                tween: Tween<double>(begin: 0, end: 1),
                                duration: fms.time(380),
                                curve: fms.spring,
                                builder: (
                                  BuildContext context,
                                  double t,
                                  Widget? child,
                                ) => Transform.scale(scale: t, child: child),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: fms.by(20, 16),
                                  color: ink,
                                ),
                              ),
                            )
                          : SizedBox(height: fms.by(20, 16)),
                    ),
                    Text(
                      item,
                      style: TextStyle(
                        color: ink,
                        fontSize: fms.font(fms.by(15, 14)),
                        fontWeight: fms.by(fms.bold, fms.semi),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;

    return Wrap(
      spacing: fms.by(9, fms.gap),
      runSpacing: fms.by(9, fms.gap),
      children: [for (final String item in items) _chip(item, c, fms)],
    );
  }
}
