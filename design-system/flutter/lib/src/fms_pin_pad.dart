import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Tombol angka besar untuk kunci kasir atau dompet.
class FmsPinPad extends StatefulWidget {
  const FmsPinPad({
    super.key,
    required this.title,
    required this.onDone,
    this.length = 6,
  });

  final String title;

  /// Menerima PIN yang lengkap. Kembalikan true kalau benar.
  final Future<bool> Function(String pin) onDone;
  final int length;

  @override
  State<FmsPinPad> createState() => _FmsPinPadState();
}

enum _PinState { typing, busy, wrong, right }

class _FmsPinPadState extends State<FmsPinPad>
    with SingleTickerProviderStateMixin {
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  final FocusNode _focus = FocusNode();
  String _value = '';
  _PinState _state = _PinState.typing;
  bool _again = false;

  @override
  void dispose() {
    _move.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _press(String digit) async {
    if (_state != _PinState.typing || _value.length >= widget.length) return;
    setState(() {
      _value += digit;
      _again = false;
    });
    if (_value.length < widget.length) return;
    setState(() => _state = _PinState.busy);
    final bool right = await widget.onDone(_value);
    if (!mounted) return;
    setState(() => _state = right ? _PinState.right : _PinState.wrong);
    await _move.forward(from: 0);
    if (!mounted || right) return;
    setState(() {
      _value = '';
      _state = _PinState.typing;
      _again = true;
    });
  }

  void _back() {
    if (_state != _PinState.typing || _value.isEmpty) return;
    setState(() => _value = _value.substring(0, _value.length - 1));
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _back();
      return KeyEventResult.handled;
    }
    final String? sign = event.character;
    if (sign == null || !RegExp(r'^\d$').hasMatch(sign)) {
      return KeyEventResult.ignored;
    }
    _press(sign);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double key = fms.by(74, 66);
    final double dot = fms.by(18, 13);
    final Color fill = switch (_state) {
      _PinState.wrong => c.error,
      _PinState.right => FmsTone.ok.of(c),
      _ => c.onPrimaryContainer,
    };
    final String status = switch (_state) {
      _PinState.busy => fms.say('Memeriksa', 'Checking'),
      _PinState.right => fms.say('Benar', 'Correct'),
      _PinState.wrong => fms.say(
        'PIN salah. Coba lagi.',
        'Wrong PIN. Try again.',
      ),
      _PinState.typing =>
        _again
            ? fms.say('PIN salah. Coba lagi.', 'Wrong PIN. Try again.')
            : _value.isEmpty
            ? ''
            : fms.say(
                '${_value.length} dari ${widget.length} angka',
                '${_value.length} of ${widget.length} digits',
              ),
    };

    Widget button({
      required Widget child,
      required String label,
      required VoidCallback onTap,
      bool plain = false,
    }) => Semantics(
      button: true,
      label: label,
      child: Material(
        color: plain
            ? Colors.transparent
            : fms.by(c.surfaceContainerHighest, c.surface),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fms.buttonRadius),
          side: plain || !fms.corporate
              ? BorderSide.none
              : BorderSide(color: c.outlineVariant),
        ),
        child: InkWell(
          canRequestFocus: false,
          highlightColor: fms.by(c.primary, c.primaryContainer),
          splashColor: fms.by(c.primary, c.primaryContainer),
          onTap: () {
            HapticFeedback.selectionClick();
            _focus.requestFocus();
            onTap();
          },
          child: SizedBox(
            height: key - 14,
            child: Center(child: ExcludeSemantics(child: child)),
          ),
        ),
      ),
    );

    Widget digit(String n) => button(
      label: n,
      onTap: () => _press(n),
      child: Text(
        n,
        style: TextStyle(
          color: c.onSurface,
          fontSize: fms.by(26, 21),
          fontWeight: fms.by(fms.bold, FontWeight.w400),
        ),
      ),
    );

    return Focus(
      focusNode: _focus,
      onKeyEvent: _key,
      child: SizedBox(
        width: key * 3 + 32,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.onSurface,
                fontSize: fms.text + fms.by(3, 1),
                fontWeight: fms.by(fms.heavy, fms.semi),
              ),
            ),
            const SizedBox(height: 18),
            ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _move,
                builder: (BuildContext context, Widget? _) {
                  final double t = _move.value;
                  final bool wrong = _state == _PinState.wrong;
                  return Transform.translate(
                    // Three quick swings that die out.
                    offset: Offset(
                      wrong ? math.sin(t * math.pi * 6) * 10 * (1 - t) : 0,
                      0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: fms.by(14, 12),
                      children: [
                        for (int i = 0; i < widget.length; i++)
                          Transform.translate(
                            offset: Offset(
                              0,
                              _state == _PinState.right && fms.lively
                                  ? -9 *
                                        math.sin(
                                          (t * 2 - i * 0.16).clamp(0, 1) *
                                              math.pi,
                                        )
                                  : 0,
                            ),
                            child: AnimatedScale(
                              duration: fms.time(380),
                              curve: fms.spring,
                              scale: i < _value.length ? 1 : 0.86,
                              child: AnimatedContainer(
                                duration: fms.time(150),
                                width: dot,
                                height: dot,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i < _value.length
                                      ? fill.withValues(
                                          alpha: _state == _PinState.busy
                                              ? 0.5
                                              : 1,
                                        )
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: i < _value.length
                                        ? fill
                                        : fms.edge(c),
                                    width: fms.by(2, 1.5),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Text(
                status,
                style: TextStyle(
                  color: _state == _PinState.wrong || _again
                      ? c.error
                      : c.onSurfaceVariant,
                  fontSize: fms.text - 2,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 10),
            for (final List<String> row in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
              ['', '0', '<'],
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  spacing: 8,
                  children: [
                    for (final String n in row)
                      Expanded(
                        child: n.isEmpty
                            ? const SizedBox()
                            : n == '<'
                            ? button(
                                plain: true,
                                label: fms.say('Hapus', 'Delete'),
                                onTap: _back,
                                child: Icon(
                                  Icons.backspace_outlined,
                                  color: c.onSurface,
                                  size: fms.by(26, 21),
                                ),
                              )
                            : digit(n),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
