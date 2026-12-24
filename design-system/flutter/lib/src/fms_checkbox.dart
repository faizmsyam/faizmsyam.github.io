import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu pilihan di [FmsCheckboxGroup].
@immutable
class FmsCheckOption {
  const FmsCheckOption(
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

/// Beberapa checkbox, dengan pilihan "Semua" kalau [allLabel] diisi.
class FmsCheckboxGroup extends StatefulWidget {
  const FmsCheckboxGroup({
    super.key,
    this.label,
    this.allLabel,
    required this.options,
    this.selected = const {},
    required this.onChanged,
  });

  final String? label;
  final String? allLabel;
  final List<FmsCheckOption> options;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  @override
  State<FmsCheckboxGroup> createState() => _FmsCheckboxGroupState();
}

class _FmsCheckboxGroupState extends State<FmsCheckboxGroup> {
  late Set<String> _on = {...widget.selected};

  @override
  void didUpdateWidget(FmsCheckboxGroup old) {
    super.didUpdateWidget(old);
    if (!setEquals(widget.selected, old.selected)) _on = {...widget.selected};
  }

  void _set(Set<String> next) {
    setState(() => _on = next);
    widget.onChanged({...next});
  }

  Widget _row(String label, String? caption, bool? value, VoidCallback? onTap) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Semantics(
        checked: value ?? false,
        mixed: value == null ? true : null,
        enabled: onTap != null,
        child: Opacity(
          opacity: onTap == null ? 0.5 : 1,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(fms.buttonRadius),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: fms.by(9, 6)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FmsTick(value: value),
                  SizedBox(width: fms.by(12, 10)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: fms.text,
                            height: fms.control / fms.text,
                            fontWeight: fms.by(fms.semi, FontWeight.w400),
                          ),
                        ),
                        if (caption != null)
                          Text(
                            caption,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: fms.text - 2,
                            ),
                          ),
                      ],
                    ),
                  ),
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
    final Set<String> free = {
      for (final FmsCheckOption o in widget.options)
        if (o.enabled) o.value,
    };
    final int on = free.where(_on.contains).length;
    final bool? all = on == 0
        ? false
        : on == free.length
        ? true
        : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label != null) FmsLabel(widget.label!),
        if (widget.allLabel != null)
          _row(
            widget.allLabel!,
            null,
            all,
            () => _set(all == true ? _on.difference(free) : _on.union(free)),
          ),
        if (widget.allLabel != null)
          Divider(
            height: 9,
            thickness: FmsTokens.of(context).line,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        for (final FmsCheckOption option in widget.options)
          _row(
            option.label,
            option.caption,
            _on.contains(option.value),
            option.enabled
                ? () => _set(
                    _on.contains(option.value)
                        ? _on.difference({option.value})
                        : _on.union({option.value}),
                  )
                : null,
          ),
      ],
    );
  }
}
