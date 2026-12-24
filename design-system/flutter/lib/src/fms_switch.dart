import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Switch row. The thumb stretches while pressed and lands with a check mark.
class FmsSwitch extends StatefulWidget {
  const FmsSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.caption,
    this.radius,
  });

  final String label;
  final String? caption;
  final bool value;
  final ValueChanged<bool> onChanged;
  final double? radius;

  @override
  State<FmsSwitch> createState() => _FmsSwitchState();
}

class _FmsSwitchState extends State<FmsSwitch> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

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
            padding: EdgeInsets.symmetric(vertical: _fms.by(10, 8)),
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
                          fontSize: _fms.text,
                          fontWeight: _fms.bold,
                        ),
                      ),
                      if (caption != null)
                        Text(
                          caption,
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: _fms.font(14),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                AnimatedContainer(
                  duration: _fms.time(250),
                  width: _fms.by(68, 40),
                  height: _fms.by(40, 24),
                  padding: EdgeInsets.all(_fms.by(5, 3)),
                  decoration: BoxDecoration(
                    color: widget.value
                        ? c.primary
                        : _fms.by(
                            c.outlineVariant,
                            c.onSurfaceVariant.withValues(alpha: 0.55),
                          ),
                    borderRadius: BorderRadius.circular(
                      _fms.by((_radius * 1.4).clamp(8.0, 20.0), 99),
                    ),
                  ),
                  child: AnimatedAlign(
                    duration: _fms.duration,
                    curve: _fms.spring,
                    alignment: widget.value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: _fms.time(180),
                      width: _down ? _fms.by(39, 21) : _fms.by(30, 18),
                      height: _fms.by(30, 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          _fms.by((_radius * 1.1).clamp(5.0, 15.0), 99),
                        ),
                      ),
                      child: AnimatedScale(
                        scale: widget.value && !_fms.corporate ? 1 : 0,
                        duration: _fms.time(260),
                        curve: _fms.spring,
                        child: Icon(
                          Icons.check_rounded,
                          size: _fms.by(22, 14),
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
