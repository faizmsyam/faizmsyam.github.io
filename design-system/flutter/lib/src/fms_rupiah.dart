import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Large Rupiah amount with automatic dots and quick-add chips.
class FmsRupiahField extends StatefulWidget {
  const FmsRupiahField({
    super.key,
    required this.label,
    this.initial = 0,
    this.exact,
    this.steps = const [10000, 50000],
    this.onChanged,
    this.radius = 14,
  });

  final String label;
  final int initial;

  /// Amount behind the "Uang pas" chip. Leave null to hide the chip.
  final int? exact;
  final List<int> steps;
  final ValueChanged<int>? onChanged;
  final double radius;

  /// 1250000 becomes "1.250.000".
  static String format(int value) {
    final String digits = value.toString();
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
      out.write(digits[i]);
    }
    return out.toString();
  }

  @override
  State<FmsRupiahField> createState() => _FmsRupiahFieldState();
}

class _FmsRupiahFieldState extends State<FmsRupiahField>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const int _max = 999999999;

  late final TextEditingController _text = TextEditingController(
    text: widget.initial == 0 ? '' : FmsRupiahField.format(widget.initial),
  );
  late final AnimationController _bump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    value: 1,
  );
  int _added = 0;
  int _tick = 0;

  int get _value => int.tryParse(_text.text.replaceAll('.', '')) ?? 0;

  @override
  void dispose() {
    _text.dispose();
    _bump.dispose();
    super.dispose();
  }

  void _set(int value, {int added = 0}) {
    final int next = math.min(_max, value);
    setState(() {
      _text.text = FmsRupiahField.format(next);
      _added = added;
      _tick++;
    });
    _bump.forward(from: 0);
    widget.onChanged?.call(next);
  }

  Widget _chip(String label, VoidCallback onTap, ColorScheme c) {
    return Material(
      color: c.primaryContainer,
      borderRadius: BorderRadius.circular(widget.radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          child: Text(
            label,
            style: TextStyle(
              color: c.onPrimaryContainer,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int? exact = widget.exact;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: TextStyle(
              color: c.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerRight,
          children: [
            AnimatedBuilder(
              animation: _bump,
              builder: (BuildContext context, Widget? child) => Transform.scale(
                alignment: Alignment.centerLeft,
                scale: 1.09 - 0.09 * _spring.transform(_bump.value),
                child: child,
              ),
              child: Semantics(
                label: widget.label,
                child: TextField(
                  cursorColor: c.onSurface,
                  controller: _text,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [_RupiahFormatter()],
                  onChanged: (_) => widget.onChanged?.call(_value),
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.2,
                  ),
                  decoration: InputDecoration(
                    filled: false,
                    hintText: '0',
                    hintStyle: TextStyle(color: c.outlineVariant),
                    prefixText: 'Rp ',
                    prefixStyle: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: c.outlineVariant, width: 3),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: c.onSurface, width: 3),
                    ),
                  ),
                ),
              ),
            ),
            if (_added > 0)
              IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey<int>(_tick),
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 800),
                  builder: (BuildContext context, double t, Widget? child) {
                    return Opacity(
                      opacity: t < 0.4 ? t / 0.4 : (1 - t) / 0.6,
                      child: Transform.translate(
                        offset: Offset(0, 20 - 54 * t),
                        child: child,
                      ),
                    );
                  },
                  child: Text(
                    '+${FmsRupiahField.format(_added)}',
                    style: TextStyle(
                      color: c.onPrimaryContainer,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final int step in widget.steps)
              _chip(
                '+${FmsRupiahField.format(step)}',
                () => _set(_value + step, added: step),
                c,
              ),
            if (exact != null) _chip('Uang pas', () => _set(exact), c),
          ],
        ),
      ],
    );
  }
}

class _RupiahFormatter extends TextInputFormatter {
  const _RupiahFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return TextEditingValue.empty;
    if (digits.length > 9) return oldValue;
    final String text = FmsRupiahField.format(int.parse(digits));

    // Keep the caret next to the same digit while the dots move around it.
    final int end = newValue.selection.end.clamp(0, newValue.text.length);
    int tail = newValue.text
        .substring(end)
        .replaceAll(RegExp(r'\D'), '')
        .length;
    int caret = text.length;
    while (caret > 0 && tail > 0) {
      caret--;
      if (text[caret] != '.') tail--;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret),
    );
  }
}
