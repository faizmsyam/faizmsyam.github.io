import 'package:material_ui/material_ui.dart';

/// Switch row. The thumb stretches while pressed and lands with a check mark.
class FmsSwitch extends StatefulWidget {
  const FmsSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.caption,
    this.radius = 14,
  });

  final String label;
  final String? caption;
  final bool value;
  final ValueChanged<bool> onChanged;
  final double radius;

  @override
  State<FmsSwitch> createState() => _FmsSwitchState();
}

class _FmsSwitchState extends State<FmsSwitch> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  bool _down = false;

  void _press(bool down) => setState(() => _down = down);
  void _toggle() => widget.onChanged(!widget.value);

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String? caption = widget.caption;

    return MergeSemantics(
      child: Semantics(
        toggled: widget.value,
        onTap: _toggle,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _press(true),
          onTapUp: (_) => _press(false),
          onTapCancel: () => _press(false),
          onTap: _toggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (caption != null)
                        Text(
                          caption,
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 68,
                  height: 40,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: widget.value ? c.primary : c.outlineVariant,
                    borderRadius: BorderRadius.circular(
                      (widget.radius * 1.4).clamp(8.0, 20.0),
                    ),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 450),
                    curve: _spring,
                    alignment: widget.value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: _down ? 39 : 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          (widget.radius * 1.1).clamp(5.0, 15.0),
                        ),
                      ),
                      child: AnimatedScale(
                        scale: widget.value ? 1 : 0,
                        duration: const Duration(milliseconds: 260),
                        curve: _spring,
                        child: const Icon(
                          Icons.check_rounded,
                          size: 22,
                          color: Colors.black87,
                        ),
                      ),
                    ),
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
