import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Angka dengan pemisah ribuan dan satuan. Labelnya bisa digeser ke samping.
class FmsNumberField extends StatefulWidget {
  const FmsNumberField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1e12,
    this.step = 1,
    this.decimals = 0,
    this.unit,
    this.radius,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final double step;

  /// Jumlah angka di belakang koma.
  final int decimals;
  final String? unit;
  final double? radius;

  @override
  State<FmsNumberField> createState() => _FmsNumberFieldState();
}

class _FmsNumberFieldState extends State<FmsNumberField> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  late double _value = widget.value;
  Timer? _hold;
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _set(_value);
      setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_focus.hasFocus) _show();
  }

  @override
  void didUpdateWidget(FmsNumberField old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value || widget.value == _value) return;
    _value = widget.value;
    _show();
  }

  @override
  void dispose() {
    _hold?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _show() {
    final String text = _fms.number(_value, decimals: widget.decimals);
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _set(double value) {
    final double next = double.parse(
      value.clamp(widget.min, widget.max).toStringAsFixed(widget.decimals),
    );
    final bool changed = next != widget.value || next != _value;
    setState(() => _value = next);
    _show();
    if (changed) widget.onChanged(next);
  }

  void _typed(String text) {
    final String point = _fms.english ? '.' : ',';
    final double? value = double.tryParse(
      text.replaceAll(RegExp('[^0-9$point-]'), '').replaceAll(point, '.'),
    );
    _value = (value ?? 0).clamp(widget.min, widget.max);
    widget.onChanged(_value);
  }

  void _press(int dir) {
    _set(_value + dir * widget.step);
    // Holding the button repeats, faster after a while.
    int turns = 0;
    _hold = Timer.periodic(const Duration(milliseconds: 60), (_) {
      if (++turns > 6) _set(_value + dir * widget.step * (turns > 40 ? 5 : 1));
    });
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final int dir = event.logicalKey == LogicalKeyboardKey.arrowUp
        ? 1
        : event.logicalKey == LogicalKeyboardKey.arrowDown
        ? -1
        : 0;
    if (dir == 0) return KeyEventResult.ignored;
    final bool big = HardwareKeyboard.instance.isShiftPressed;
    _set(_value + dir * widget.step * (big ? 10 : 1));
    return KeyEventResult.handled;
  }

  Widget _button(IconData icon, String name, int dir) => Listener(
    onPointerDown: (_) => _press(dir),
    onPointerUp: (_) => _hold?.cancel(),
    onPointerCancel: (_) => _hold?.cancel(),
    child: Semantics(
      onTap: () => _set(_value + dir * widget.step),
      child: FmsIconTap(
        icon,
        label: '$name ${widget.label}',
        onTap: (dir < 0 ? _value > widget.min : _value < widget.max)
            ? () {}
            : null,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: MouseRegion(
              cursor: SystemMouseCursors.resizeLeftRight,
              child: GestureDetector(
                onHorizontalDragStart: (_) => _drag = _value,
                onHorizontalDragUpdate: (DragUpdateDetails details) {
                  _drag += details.delta.dx / 6 * widget.step;
                  _set((_drag / widget.step).round() * widget.step);
                },
                child: FmsLabel(widget.label),
              ),
            ),
          ),
        ),
        FmsFieldBox(
          active: _focus.hasFocus,
          radius: widget.radius,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              _button(
                Icons.remove_rounded,
                _fms.say('Kurangi', 'Decrease'),
                -1,
              ),
              Expanded(
                child: Focus(
                  onKeyEvent: _key,
                  canRequestFocus: false,
                  skipTraversal: true,
                  child: FmsPlainInput(
                    controller: _text,
                    focusNode: _focus,
                    label: widget.label,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: widget.decimals > 0,
                      signed: widget.min < 0,
                    ),
                    formatters: [
                      _GroupFormatter(_fms, widget.decimals, widget.min < 0),
                    ],
                    style: TextStyle(
                      fontWeight: _fms.by(_fms.heavy, _fms.semi),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    onChanged: _typed,
                  ),
                ),
              ),
              if (widget.unit != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    widget.unit!,
                    style: TextStyle(color: c.onSurfaceVariant),
                  ),
                ),
              _button(Icons.add_rounded, _fms.say('Tambah', 'Increase'), 1),
            ],
          ),
        ),
      ],
    );
  }
}

/// Memberi pemisah ribuan selagi mengetik, tanpa memindahkan kursor.
class _GroupFormatter extends TextInputFormatter {
  const _GroupFormatter(this.fms, this.decimals, this.negative);

  final FmsTokens fms;
  final int decimals;
  final bool negative;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue next,
  ) {
    final String point = fms.english ? '.' : ',';
    final RegExp real = RegExp('[0-9$point${negative ? '-' : ''}]');
    String keep(String text) =>
        text.split('').where((String ch) => real.hasMatch(ch)).join();

    final String raw = keep(next.text);
    final int cut = raw.indexOf(point);
    final String whole = cut < 0 ? raw : raw.substring(0, cut);
    String rest = cut < 0 || decimals == 0
        ? ''
        : raw.substring(cut + 1).replaceAll(point, '');
    if (rest.length > decimals) rest = rest.substring(0, decimals);
    final String digits = whole.replaceAll('-', '');
    final String text = digits.isEmpty
        ? (whole.startsWith('-') ? '-' : '')
        : '${whole.startsWith('-') ? '-' : ''}'
              '${fms.number(int.parse(digits.length > 15 ? digits.substring(0, 15) : digits))}'
              '${cut >= 0 && decimals > 0 ? '$point$rest' : ''}';

    // The caret keeps the same number of real characters before it.
    int left = keep(
      next.text.substring(0, next.selection.end.clamp(0, next.text.length)),
    ).length;
    int at = 0;
    while (at < text.length && left > 0) {
      if (real.hasMatch(text[at])) left--;
      at++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at),
    );
  }
}
