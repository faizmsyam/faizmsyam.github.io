import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Jam yang bisa diketik (14.30, 1430, 2 pm) atau dipilih dari dua daftar.
class FmsTimeField extends StatefulWidget {
  const FmsTimeField({
    super.key,
    this.label,
    this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.step = 15,
    this.radius,
  });

  final String? label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?> onChanged;
  final TimeOfDay? first;
  final TimeOfDay? last;

  /// Jarak menit di daftar.
  final int step;
  final double? radius;

  @override
  State<FmsTimeField> createState() => _FmsTimeFieldState();
}

class _FmsTimeFieldState extends State<FmsTimeField> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  late int? _value = _minutes(widget.value);
  bool _open = false;
  String? _error;

  static int? _minutes(TimeOfDay? t) =>
      t == null ? null : t.hour * 60 + t.minute;
  int get _low => _minutes(widget.first) ?? 0;
  int get _high => _minutes(widget.last) ?? 24 * 60 - 1;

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
    if (!_focus.hasFocus) _text.text = _shown;
  }

  @override
  void didUpdateWidget(FmsTimeField old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value) return;
    _value = _minutes(widget.value);
    _text.text = _shown;
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _write(int t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t ~/ 60)}${_fms.say('.', ':')}${two(t % 60)}';
  }

  String get _shown => _value == null ? '' : _write(_value!);

  void _pick(int? time, {bool close = false}) {
    setState(() {
      _value = time;
      _error = null;
      if (close) _open = false;
    });
    _text.text = _shown;
    widget.onChanged(
      time == null ? null : TimeOfDay(hour: time ~/ 60, minute: time % 60),
    );
  }

  void _accept() {
    final String text = _text.text.trim().toLowerCase();
    if (text == _shown) return;
    if (text.isEmpty) return _pick(null);
    final Match? m = RegExp(r'^(\d{1,2})(?:[.: ]?(\d{2}))?\s*(am|pm)?$')
        .firstMatch(text);
    int hour = int.parse(m?[1] ?? '99');
    final int minute = int.parse(m?[2] ?? '0');
    if (m?[3] == 'pm' && hour < 12) hour += 12;
    if (m?[3] == 'am' && hour == 12) hour = 0;
    final int time = hour * 60 + minute;
    final bool real = hour < 24 && minute < 60;
    if (real && time >= _low && time <= _high) return _pick(time);
    setState(
      () => _error = real
          ? _fms.say(
              'Pilih jam ${_write(_low)} sampai ${_write(_high)}.',
              'Pick a time from ${_write(_low)} to ${_write(_high)}.',
            )
          : _fms.say('Tulis seperti 14.30.', 'Write it like 14:30.'),
    );
  }

  Widget _list(
    String title,
    List<int> numbers,
    int? chosen,
    int Function(int) time, {
    bool close = false,
  }) {
    final double row = _fms.buttonHeight - 4;
    final int at = chosen == null ? 0 : numbers.indexOf(chosen);
    return Expanded(
      child: Semantics(
        label: title,
        container: true,
        explicitChildNodes: true,
        child: ListView.builder(
          controller: ScrollController(
            initialScrollOffset: ((at < 0 ? 0 : at) * row - row * 1.5).clamp(
              0,
              double.infinity,
            ),
          ),
          itemExtent: row,
          itemCount: numbers.length,
          itemBuilder: (BuildContext context, int i) {
            final int t = time(numbers[i]);
            final bool off = close
                ? t < _low || t > _high
                : (t ~/ 60) * 60 + 59 < _low || (t ~/ 60) * 60 > _high;
            return Opacity(
              opacity: off ? 0.35 : 1,
              child: FmsRow(
                selected: numbers[i] == chosen,
                onTap: off
                    ? null
                    : () => _pick(t.clamp(_low, _high), close: close),
                child: Text(
                  numbers[i].toString().padLeft(2, '0'),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int? value = _value;
    final int hour = (value ?? _low) ~/ 60;
    final int minute = (value ?? 0) % 60;
    return FmsFieldBox(
      label: widget.label,
      error: _error,
      active: _focus.hasFocus || _open,
      radius: widget.radius,
      padding: EdgeInsetsDirectional.only(start: _fms.fieldPad, end: 4),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        width: 168,
        onClose: () => setState(() => _open = false),
        panel: (BuildContext context) => SizedBox(
          height: 200,
          child: Row(
            children: [
              _list(
                _fms.say('Jam', 'Hour'),
                List<int>.generate(24, (int i) => i),
                value == null ? null : hour,
                (int h) => h * 60 + minute,
              ),
              const SizedBox(width: 6),
              _list(
                _fms.say('Menit', 'Minute'),
                [for (int m = 0; m < 60; m += widget.step) m],
                value == null ? null : minute,
                (int m) => hour * 60 + m,
                close: true,
              ),
            ],
          ),
        ),
        child: box,
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: (value ?? 0).toDouble()),
            duration: _fms.time(600),
            curve: _fms.by(_fms.spring, Curves.easeOut),
            builder: (BuildContext context, double t, Widget? child) =>
                CustomPaint(
                  size: Size.square(_fms.by(22, 18)),
                  painter: _ClockPainter(t, c.onSurfaceVariant),
                ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FmsPlainInput(
              controller: _text,
              focusNode: _focus,
              label: widget.label,
              hint: _fms.say('08.00', '08:00'),
              keyboardType: TextInputType.datetime,
              onSubmitted: _accept,
            ),
          ),
          FmsIconTap(
            Icons.expand_more_rounded,
            label: _fms.say('Pilih jam', 'Pick a time'),
            onTap: () => setState(() => _open = !_open),
          ),
        ],
      ),
    );
  }
}

/// Jam kecil yang jarumnya menunjuk ke jam terpilih.
class _ClockPainter extends CustomPainter {
  const _ClockPainter(this.minutes, this.color);

  final double minutes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = size.width / 2;
    final Offset middle = Offset(r, r);
    final Paint pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width / 11
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(middle, r - pen.strokeWidth, pen);
    void hand(double turn, double length) => canvas.drawLine(
      middle,
      middle +
          Offset.fromDirection(turn * 2 * math.pi - math.pi / 2, r * length),
      pen,
    );
    hand(minutes / 720, 0.36);
    hand(minutes / 60, 0.54);
  }

  @override
  bool shouldRepaint(_ClockPainter old) =>
      old.minutes != minutes || old.color != color;
}
