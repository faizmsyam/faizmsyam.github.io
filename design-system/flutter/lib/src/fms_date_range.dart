import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Dua tanggal dalam satu kolom, dengan pintasan seperti 30 hari terakhir.
class FmsDateRangeField extends StatefulWidget {
  const FmsDateRangeField({
    super.key,
    this.label,
    this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.radius,
  });

  final String? label;
  final DateTimeRange? value;
  final ValueChanged<DateTimeRange> onChanged;
  final DateTime? first;
  final DateTime? last;
  final double? radius;

  @override
  State<FmsDateRangeField> createState() => _FmsDateRangeFieldState();
}

class _FmsDateRangeFieldState extends State<FmsDateRangeField> {
  FmsTokens get _fms => FmsTokens.of(context);

  late DateTimeRange? _value = widget.value;
  DateTime? _start; // the first tap, while waiting for the second
  bool _open = false;

  @override
  void didUpdateWidget(FmsDateRangeField old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) _value = widget.value;
  }

  void _set(DateTimeRange range) {
    setState(() {
      _value = range;
      _start = null;
      _open = false;
    });
    widget.onChanged(range);
  }

  void _pick(DateTime day) {
    final DateTime? start = _start;
    if (start == null) return setState(() => _start = day);
    // The two taps may come in any order.
    _set(
      day.isBefore(start)
          ? DateTimeRange(start: day, end: start)
          : DateTimeRange(start: start, end: day),
    );
  }

  List<(String, DateTimeRange)> _shortcuts() {
    final DateTime now = FmsDates.day(DateTime.now());
    DateTimeRange last(int days) => DateTimeRange(
      start: DateTime(now.year, now.month, now.day - days + 1),
      end: now,
    );
    return [
      (_fms.say('7 hari terakhir', 'Last 7 days'), last(7)),
      (_fms.say('30 hari terakhir', 'Last 30 days'), last(30)),
      (
        _fms.say('Bulan ini', 'This month'),
        DateTimeRange(start: DateTime(now.year, now.month), end: now),
      ),
      (
        _fms.say('Bulan lalu', 'Last month'),
        DateTimeRange(
          start: DateTime(now.year, now.month - 1),
          end: DateTime(now.year, now.month, 0),
        ),
      ),
    ];
  }

  Widget _panel(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          children: [
            for (final (String name, DateTimeRange range) in _shortcuts())
              FmsTextTap(name, onTap: () => _set(range)),
          ],
        ),
        Divider(height: 14, thickness: _fms.line, color: c.outlineVariant),
        FmsCalendarView(
          month: _start ?? _value?.end ?? DateTime.now(),
          from: _start ?? _value?.start,
          to: _start == null ? _value?.end : null,
          first: widget.first,
          last: widget.last,
          onPick: _pick,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 2, 10, 6),
          child: Text(
            _start == null
                ? _fms.say('Pilih hari pertama', 'Pick the first day')
                : _fms.say('Sekarang hari terakhirnya', 'Now the last day'),
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: _fms.text - 2,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final DateTimeRange? value = _value;
    final int days = value == null ? 0 : value.duration.inHours ~/ 24 + 1;
    return FmsFieldBox(
      label: widget.label,
      active: _open,
      radius: widget.radius,
      onTap: () => setState(() {
        _open = !_open;
        _start = null;
      }),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        width: 324,
        onClose: () => setState(() => _open = false),
        panel: _panel,
        child: box,
      ),
      child: Row(
        children: [
          Icon(
            Icons.date_range_outlined,
            size: _fms.by(20, 18),
            color: c.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value == null
                  ? _fms.say('Pilih rentang', 'Pick a range')
                  : '${FmsDates.short(value.start, _fms)} \u2013 ${FmsDates.short(value.end, _fms)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FmsPlainInput.styleOf(context),
            ),
          ),
          if (value != null)
            Text(
              '$days ${_fms.say('hari', days == 1 ? 'day' : 'days')}',
              style: TextStyle(
                color: c.onSurfaceVariant,
                fontSize: _fms.text - 2,
              ),
            ),
        ],
      ),
    );
  }
}
