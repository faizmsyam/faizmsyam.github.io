import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

import 'package:flutter/services.dart';

/// Quantity stepper with rolling digits. Hold a button to repeat.
class FmsStepper extends StatefulWidget {
  const FmsStepper({
    super.key,
    this.value = 0,
    this.min = 0,
    this.max = 99,
    this.onChanged,
    this.radius,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int>? onChanged;
  final double? radius;

  @override
  State<FmsStepper> createState() => _FmsStepperState();
}

class _FmsStepperState extends State<FmsStepper> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  late int _value = widget.value;
  int _dir = 1;
  Timer? _repeat;

  void _step(int dir) {
    final int next = (_value + dir).clamp(widget.min, widget.max);
    if (next == _value) {
      _stop();
      HapticFeedback.heavyImpact();
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _dir = dir;
      _value = next;
    });
    widget.onChanged?.call(next);
  }

  void _hold(int dir, int wait) {
    _repeat = Timer(Duration(milliseconds: wait), () {
      _step(dir);
      if (_repeat != null) _hold(dir, (wait * 0.85).round().clamp(60, 220));
    });
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  Widget _button(int dir, ColorScheme c) {
    final bool add = dir > 0;
    final bool enabled = add ? _value < widget.max : _value > widget.min;

    return Semantics(
      button: true,
      enabled: enabled,
      label: add ? 'Tambah' : 'Kurangi',
      child: GestureDetector(
        onLongPressStart: (_) => _hold(dir, 220),
        onLongPressEnd: (_) => _stop(),
        onLongPressCancel: _stop,
        child: Material(
          color: _fms.corporate
              ? Colors.transparent
              : add
              ? c.primary
              : c.surface,
          borderRadius: BorderRadius.circular(_radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _step(dir),
            child: SizedBox.square(
              dimension: _fms.buttonHeight + _fms.by(8, 0),
              child: AnimatedOpacity(
                opacity: enabled ? 1 : 0.35,
                duration: _fms.time(200),
                child: Icon(
                  add ? Icons.add_rounded : Icons.remove_rounded,
                  size: _fms.by(28, 20),
                  color: add && !_fms.corporate ? c.onPrimary : c.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Container(
        padding: EdgeInsets.all(_fms.by(6, 0)),
        decoration: BoxDecoration(
          color: _fms.by(c.surfaceContainerHighest, c.surface),
          borderRadius: BorderRadius.circular(_radius + _fms.by(6, 0)),
          border: _fms.corporate
              ? Border.all(color: _fms.edge(c), width: _fms.line)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _button(-1, c),
            SizedBox(
              width: _fms.by(84, 48),
              height: _fms.buttonHeight + _fms.by(8, 0),
              child: ClipRect(
                child: AnimatedSwitcher(
                  duration: _fms.time(260),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (Widget child, Animation<double> a) {
                    final bool incoming = child.key == ValueKey<int>(_value);
                    final double from = incoming ? _dir * 1.0 : _dir * -1.0;
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: Offset(0, from),
                        end: Offset.zero,
                      ).animate(a),
                      child: child,
                    );
                  },
                  child: Center(
                    key: ValueKey<int>(_value),
                    child: Text(
                      '$_value',
                      semanticsLabel: 'Jumlah $_value',
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: _fms.by(_fms.font(30), _fms.text),
                        fontWeight: _fms.by(_fms.heavy, _fms.semi),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _button(1, c),
          ],
        ),
      ),
    );
  }
}
