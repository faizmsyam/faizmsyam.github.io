import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu pilihan di [FmsRadioGroup].
@immutable
class FmsRadioOption {
  const FmsRadioOption(
    this.value,
    this.label, {
    this.caption,
    this.enabled = true,
  });

  final String value;
  final String label;
  final String? caption;
  final bool enabled;
}

/// Memilih tepat satu dari beberapa pilihan.
class FmsRadioGroup extends StatefulWidget {
  const FmsRadioGroup({
    super.key,
    this.label,
    required this.options,
    this.value,
    required this.onChanged,
    this.inline = false,
  });

  final String? label;
  final List<FmsRadioOption> options;
  final String? value;
  final ValueChanged<String> onChanged;

  /// Menjajarkan pilihan ke samping.
  final bool inline;

  @override
  State<FmsRadioGroup> createState() => _FmsRadioGroupState();
}

class _FmsRadioGroupState extends State<FmsRadioGroup> {
  late String? _value = widget.value;

  @override
  void didUpdateWidget(FmsRadioGroup old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) _value = widget.value;
  }

  Widget _option(FmsRadioOption option) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool on = option.value == _value;
    final Widget words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          option.label,
          style: TextStyle(
            color: c.onSurface,
            fontSize: fms.text,
            height: fms.control / fms.text,
            fontWeight: fms.by(fms.semi, FontWeight.w400),
          ),
        ),
        if (option.caption != null)
          Text(
            option.caption!,
            style: TextStyle(color: c.onSurfaceVariant, fontSize: fms.text - 2),
          ),
      ],
    );
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        enabled: option.enabled,
        child: Opacity(
          opacity: option.enabled ? 1 : 0.5,
          child: InkWell(
            borderRadius: BorderRadius.circular(fms.buttonRadius),
            onTap: option.enabled
                ? () {
                    setState(() => _value = option.value);
                    widget.onChanged(option.value);
                  }
                : null,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: fms.by(9, 6)),
              child: Row(
                mainAxisSize: widget.inline
                    ? MainAxisSize.min
                    : MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: fms.time(180),
                    width: fms.control,
                    height: fms.control,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on ? c.primary : c.primary.withValues(alpha: 0),
                      border: Border.all(
                        color: on ? c.primary : fms.edge(c),
                        width: fms.line + 0.5,
                      ),
                    ),
                    // The dot drops in from above and settles.
                    child: AnimatedSlide(
                      offset: Offset(0, on || !fms.lively ? 0 : -0.8),
                      duration: fms.duration,
                      curve: fms.spring,
                      child: AnimatedScale(
                        scale: on ? 1 : 0,
                        duration: fms.duration,
                        curve: fms.spring,
                        child: Container(
                          width: fms.control * 0.46,
                          height: fms.control * 0.46,
                          decoration: BoxDecoration(
                            color: c.onPrimary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: fms.by(12, 10)),
                  if (widget.inline) words else Expanded(child: words),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = [
      for (final FmsRadioOption option in widget.options) _option(option),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label != null) FmsLabel(widget.label!),
        if (widget.inline) Wrap(spacing: 10, children: rows) else ...rows,
      ],
    );
  }
}
