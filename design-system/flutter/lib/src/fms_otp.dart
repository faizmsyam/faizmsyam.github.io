import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

import 'package:flutter/services.dart';

enum _OtpPhase { typing, checking, ok, error }

/// One-time code field. One real input behind the cells keeps autofill working.
class FmsOtpField extends StatefulWidget {
  const FmsOtpField({
    super.key,
    required this.label,
    required this.onCompleted,
    this.length = 6,
    this.radius,
  });

  final String label;

  /// Completes with true when the code is right.
  final Future<bool> Function(String code) onCompleted;
  final int length;
  final double? radius;

  @override
  State<FmsOtpField> createState() => _FmsOtpFieldState();
}

class _FmsOtpFieldState extends State<FmsOtpField>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.fieldRadius;

  static const Color _success = Color(0xFF16794A);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  _OtpPhase _phase = _OtpPhase.typing;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    _shake.dispose();
    super.dispose();
  }

  Future<void> _onChanged(String value) async {
    setState(() => _phase = _OtpPhase.typing);
    if (value.length < widget.length) return;
    setState(() => _phase = _OtpPhase.checking);
    final bool ok = await widget.onCompleted(value);
    if (!mounted) return;
    setState(() => _phase = ok ? _OtpPhase.ok : _OtpPhase.error);
    if (ok) {
      HapticFeedback.mediumImpact();
      return;
    }
    HapticFeedback.heavyImpact();
    _shake.forward(from: 0);
    await Future<void>.delayed(_fms.time(700));
    if (mounted) setState(_text.clear);
  }

  Widget _cell(int i, ColorScheme c) {
    final String digit = i < _text.text.length ? _text.text[i] : '';
    final int cursor = math.min(_text.text.length, widget.length - 1);
    final (Color fill, Color ink) = switch (_phase) {
      _OtpPhase.ok => (_success, Colors.white),
      _OtpPhase.error => (c.error.withValues(alpha: 0.16), c.error),
      _ => (_fms.field(c), c.onSurface),
    };

    return AnimatedContainer(
      duration: Duration(milliseconds: 250 + i * 45),
      height: _fms.fieldHeight + _fms.by(8, 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(
          width: _fms.outlined
              ? (_focus.hasFocus && i == cursor ? 2 : _fms.line)
              : 3,
          color: _focus.hasFocus && i == cursor
              ? _fms.by(c.onSurface, c.primary)
              : _fms.outlined
              ? _fms.edge(c)
              : Colors.transparent,
        ),
      ),
      child: AnimatedSwitcher(
        duration: _fms.time(280),
        switchInCurve: _fms.spring,
        transitionBuilder: (Widget child, Animation<double> a) =>
            ScaleTransition(scale: a, child: child),
        child: Text(
          digit,
          key: ValueKey<String>(digit),
          style: TextStyle(
            color: ink,
            fontSize: _fms.font(26),
            fontWeight: _fms.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String? note = switch (_phase) {
      _OtpPhase.ok => 'Kode cocok.',
      _OtpPhase.error => 'Kode salah. Periksa lagi pesan terakhir.',
      _ => null,
    };

    return Column(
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
        const SizedBox(height: 12),
        AnimatedBuilder(
          animation: _shake,
          builder: (BuildContext context, Widget? child) {
            final double t = _shake.value;
            final double dx = math.sin(t * math.pi * 5) * 10 * (1 - t);
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
          child: Stack(
            children: [
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (int i = 0; i < widget.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: _cell(i, c)),
                    ],
                  ],
                ),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  alwaysIncludeSemantics: true,
                  child: TextField(
                    controller: _text,
                    focusNode: _focus,
                    onChanged: _onChanged,
                    showCursor: false,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                    decoration: InputDecoration(labelText: widget.label),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: Text(
            note ?? '',
            style: TextStyle(
              fontSize: _fms.font(14),
              color: _phase == _OtpPhase.error ? c.error : _success,
            ),
          ),
        ),
      ],
    );
  }
}
