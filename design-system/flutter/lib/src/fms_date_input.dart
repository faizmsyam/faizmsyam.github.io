import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Kolom tanggal: ketik bebas (24/12/2026, 24 des, besok) atau pilih di kalender.
class FmsDateField extends StatefulWidget {
  const FmsDateField({
    super.key,
    this.label,
    this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.holidays = const {},
    this.radius,
  });

  final String? label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime? first;
  final DateTime? last;

  /// Hari libur dan namanya, misalnya `{DateTime(2026, 12, 25): 'Natal'}`.
  final Map<DateTime, String> holidays;
  final double? radius;

  @override
  State<FmsDateField> createState() => _FmsDateFieldState();
}

class _FmsDateFieldState extends State<FmsDateField> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  late DateTime? _value = widget.value;
  bool _open = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _accept();
      setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_focus.hasFocus) _show();
  }

  @override
  void didUpdateWidget(FmsDateField old) {
    super.didUpdateWidget(old);
    if (FmsDates.same(widget.value, old.value)) return;
    _value = widget.value;
    _show();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _shown => _value == null ? '' : FmsDates.long(_value!, _fms);
  void _show() => _text.text = _shown;

  bool _allowed(DateTime d) =>
      (widget.first == null || !d.isBefore(FmsDates.day(widget.first!))) &&
      (widget.last == null || !d.isAfter(widget.last!));

  void _pick(DateTime? date) {
    setState(() {
      _value = date;
      _error = null;
      _open = false;
    });
    _show();
    widget.onChanged(date);
  }

  void _accept() {
    final String text = _text.text.trim();
    if (text == _shown) return;
    if (text.isEmpty) return _pick(null);
    final DateTime? date = FmsDates.parse(text, _fms);
    if (date != null && _allowed(date)) return _pick(date);
    final String from = widget.first == null
        ? ''
        : ' ${_fms.say('dari', 'from')} ${FmsDates.short(widget.first!, _fms)}';
    final String to = widget.last == null
        ? ''
        : ' ${_fms.say('sampai', 'to')} ${FmsDates.short(widget.last!, _fms)}';
    setState(
      () => _error = date == null
          ? _fms.say(
              'Tulis seperti 24/12/2026 atau 24 des.',
              'Write it like 24/12/2026 or 24 dec.',
            )
          : '${_fms.say('Pilih tanggal', 'Pick a date')}$from$to.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = FmsDates.day(DateTime.now());
    return FmsFieldBox(
      label: widget.label,
      error: _error,
      active: _focus.hasFocus || _open,
      radius: widget.radius,
      padding: EdgeInsetsDirectional.only(start: _fms.fieldPad, end: 4),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        width: 312,
        onClose: () => setState(() => _open = false),
        panel: (BuildContext context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FmsCalendarView(
              month:
                  _value ?? (_allowed(today) ? today : widget.first ?? today),
              from: _value,
              first: widget.first,
              last: widget.last,
              holidays: widget.holidays,
              onPick: _pick,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FmsTextTap(
                  _fms.say('Hari ini', 'Today'),
                  onTap: _allowed(today) ? () => _pick(today) : null,
                ),
                FmsTextTap(
                  _fms.say('Kosongkan', 'Clear'),
                  onTap: _value == null ? null : () => _pick(null),
                ),
              ],
            ),
          ],
        ),
        child: box,
      ),
      child: Row(
        children: [
          Expanded(
            child: FmsPlainInput(
              controller: _text,
              focusNode: _focus,
              label: widget.label,
              hint: _fms.say('24/12/2026', '24/12/2026'),
              keyboardType: TextInputType.datetime,
              onSubmitted: _accept,
            ),
          ),
          FmsIconTap(
            Icons.calendar_today_outlined,
            iconSize: 19,
            label: _fms.say('Buka kalender', 'Open the calendar'),
            onTap: () => setState(() => _open = !_open),
          ),
        ],
      ),
    );
  }
}
