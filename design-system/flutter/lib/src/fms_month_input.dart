import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Memilih bulan dan tahun saja.
class FmsMonthField extends StatefulWidget {
  const FmsMonthField({
    super.key,
    this.label,
    this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.radius,
  });

  final String? label;

  /// Bulan terpilih. Tanggalnya diabaikan.
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime? first;
  final DateTime? last;
  final double? radius;

  @override
  State<FmsMonthField> createState() => _FmsMonthFieldState();
}

class _FmsMonthFieldState extends State<FmsMonthField> {
  late DateTime? _value = widget.value;
  bool _open = false;

  @override
  void didUpdateWidget(FmsMonthField old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) _value = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final DateTime? value = _value;
    return FmsFieldBox(
      label: widget.label,
      active: _open,
      radius: widget.radius,
      onTap: () => setState(() => _open = !_open),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        width: 280,
        onClose: () => setState(() => _open = false),
        panel: (BuildContext context) => FmsMonthPanel(
          value: value,
          first: widget.first,
          last: widget.last,
          onPick: (DateTime month) {
            setState(() {
              _value = month;
              _open = false;
            });
            widget.onChanged(month);
          },
        ),
        child: box,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              value == null
                  ? fms.say('Pilih bulan', 'Pick a month')
                  : '${FmsDates.months(fms)[value.month - 1]} ${value.year}',
              style: FmsPlainInput.styleOf(context),
            ),
          ),
          Icon(
            Icons.calendar_view_month_rounded,
            size: fms.by(21, 18),
            color: c.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
