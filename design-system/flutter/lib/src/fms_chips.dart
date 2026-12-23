import 'package:material_ui/material_ui.dart';

/// Multi-select filter chips that widen to make room for a check mark.
class FmsFilterChips extends StatelessWidget {
  const FmsFilterChips({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.radius = 14,
  });

  final List<String> items;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final double radius;

  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  void _toggle(String item) {
    final Set<String> next = {...selected};
    if (!next.add(item)) next.remove(item);
    onChanged(next);
  }

  Widget _chip(String item, ColorScheme c) {
    final bool on = selected.contains(item);
    final Color ink = on ? c.onPrimary : c.onSurface;
    final BorderRadius corner = BorderRadius.circular(
      (radius * 1.4).clamp(8.0, 22.0),
    );

    return Semantics(
      button: true,
      selected: on,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: on ? c.primary : c.primary.withValues(alpha: 0),
          borderRadius: corner,
          border: Border.all(
            color: on ? c.primary : c.outlineVariant,
            width: 2,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => _toggle(item),
            child: SizedBox(
              height: 40,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      child: on
                          ? Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: TweenAnimationBuilder<double>(
                                tween: Tween<double>(begin: 0, end: 1),
                                duration: const Duration(milliseconds: 380),
                                curve: _spring,
                                builder: (
                                  BuildContext context,
                                  double t,
                                  Widget? child,
                                ) => Transform.scale(scale: t, child: child),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: ink,
                                ),
                              ),
                            )
                          : const SizedBox(height: 20),
                    ),
                    Text(
                      item,
                      style: TextStyle(
                        color: ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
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
    final ColorScheme c = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: [for (final String item in items) _chip(item, c)],
    );
  }
}
