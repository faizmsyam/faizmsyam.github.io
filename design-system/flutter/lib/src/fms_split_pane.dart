import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Dua panel dengan pembatas yang bisa digeser.
///
/// Beri tinggi lewat induknya. Di bawah 420 px panelnya bertumpuk.
class FmsPanes extends StatefulWidget {
  const FmsPanes({
    super.key,
    required this.first,
    required this.second,
    this.initial = 0.5,
    this.min = 110,
    this.axis,
    this.onChanged,
  });

  final Widget first;
  final Widget second;

  /// Bagian panel pertama, 0 sampai 1.
  final double initial;

  /// Ukuran terkecil satu panel.
  final double min;

  /// Kosong berarti mengikuti lebar yang tersedia.
  final Axis? axis;
  final ValueChanged<double>? onChanged;

  @override
  State<FmsPanes> createState() => _FmsPanesState();
}

class _FmsPanesState extends State<FmsPanes> {
  late double _at = widget.initial;
  late double _open = widget.initial;
  double _from = 0;
  double? _pull;
  bool _focused = false;
  double _length = 1;

  double get _low => (widget.min / _length).clamp(0, 0.45);

  void _settle(double value) {
    setState(() {
      _pull = null;
      _at = value < _low / 2 ? 0 : value.clamp(_low, 1 - _low);
      if (_at > 0) _open = _at;
    });
    widget.onChanged?.call(_at);
  }

  /// Pulling past the limit gets heavier, like rubber.
  void _drag(double by) {
    _from += by / _length;
    final double low = _low;
    final double high = 1 - low;
    setState(() {
      _pull = _from < low / 2
          ? 0
          : _from < low
          ? low - (low - _from) * 0.35
          : _from > high
          ? high + (_from - high) * 0.25
          : _from;
    });
  }

  void _step(double by) => _settle(
    _at == 0 && by > 0
        ? _low
        : _at <= _low && by < 0
        ? 0
        : (_at + by).clamp(_low, 1.0),
  );

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double bar = fms.by(18, 9);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final Axis axis =
            widget.axis ??
            (box.maxWidth < 420 ? Axis.vertical : Axis.horizontal);
        final bool wide = axis == Axis.horizontal;
        _length = (wide ? box.maxWidth : box.maxHeight) - bar;
        final bool held = _pull != null;
        final double first = _length * (_pull ?? _at);

        Widget pane(Widget child) => Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: fms.by(c.surfaceContainerHighest, c.surface),
            borderRadius: BorderRadius.circular(fms.by(fms.boxRadius, 0)),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(fms.by(fms.boxPad, fms.boxPad - 2)),
            child: DefaultTextStyle.merge(
              style: TextStyle(fontSize: fms.by(fms.text, fms.text - 1)),
              child: child,
            ),
          ),
        );
        final bool lit = held || _focused;
        final Widget handle = Semantics(
          slider: true,
          label: fms.say('Ubah ukuran panel', 'Resize panels'),
          value: '${(_at * 100).round()}%',
          increasedValue: '${((_at + 0.04) * 100).round()}%',
          decreasedValue: '${((_at - 0.04) * 100).round()}%',
          onIncrease: () => _step(0.04),
          onDecrease: () => _step(-0.04),
          child: FocusableActionDetector(
            mouseCursor: wide
                ? SystemMouseCursors.resizeColumn
                : SystemMouseCursors.resizeRow,
            onShowFocusHighlight: (bool on) => setState(() => _focused = on),
            shortcuts: const <ShortcutActivator, Intent>{
              SingleActivator(LogicalKeyboardKey.arrowLeft):
                  DirectionalFocusIntent(TraversalDirection.left),
              SingleActivator(LogicalKeyboardKey.arrowUp):
                  DirectionalFocusIntent(TraversalDirection.left),
              SingleActivator(LogicalKeyboardKey.arrowRight):
                  DirectionalFocusIntent(TraversalDirection.right),
              SingleActivator(LogicalKeyboardKey.arrowDown):
                  DirectionalFocusIntent(TraversalDirection.right),
            },
            actions: <Type, Action<Intent>>{
              DirectionalFocusIntent: CallbackAction<DirectionalFocusIntent>(
                onInvoke: (DirectionalFocusIntent i) {
                  _step(i.direction == TraversalDirection.left ? -0.04 : 0.04);
                  return null;
                },
              ),
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  _settle(_at > 0 ? 0 : _open);
                  return null;
                },
              ),
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onDoubleTap: () => _settle(widget.initial),
              onHorizontalDragStart: wide ? (_) => _from = _at : null,
              onHorizontalDragUpdate: wide
                  ? (DragUpdateDetails d) => _drag(d.delta.dx)
                  : null,
              onHorizontalDragEnd: wide ? (_) => _settle(_pull ?? _at) : null,
              onVerticalDragStart: wide ? null : (_) => _from = _at,
              onVerticalDragUpdate: wide
                  ? null
                  : (DragUpdateDetails d) => _drag(d.delta.dy),
              onVerticalDragEnd: wide ? null : (_) => _settle(_pull ?? _at),
              child: Center(
                child: fms.corporate
                    ? Container(
                        width: wide ? (lit ? 3 : 1) : double.infinity,
                        height: wide ? double.infinity : (lit ? 3 : 1),
                        color: lit ? c.primary : c.outlineVariant,
                      )
                    : AnimatedContainer(
                        duration: fms.time(320),
                        curve: Curves.easeOutBack,
                        width: wide ? (lit ? 8 : 6) : (lit ? 68 : 40),
                        height: wide ? (lit ? 68 : 40) : (lit ? 8 : 6),
                        decoration: BoxDecoration(
                          color: lit ? c.onPrimaryContainer : c.outline,
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
              ),
            ),
          ),
        );

        final Duration time = held ? Duration.zero : fms.time(420);
        final Widget panes = Stack(
          children: [
            AnimatedPositioned(
              duration: time,
              curve: fms.spring,
              left: 0,
              top: 0,
              width: wide ? first : box.maxWidth,
              height: wide ? box.maxHeight : first,
              child: first == 0 ? const SizedBox() : pane(widget.first),
            ),
            AnimatedPositioned(
              duration: time,
              curve: fms.spring,
              left: wide ? first : 0,
              top: wide ? 0 : first,
              width: wide ? bar : box.maxWidth,
              height: wide ? box.maxHeight : bar,
              child: handle,
            ),
            AnimatedPositioned(
              duration: time,
              curve: fms.spring,
              left: wide ? first + bar : 0,
              top: wide ? 0 : first + bar,
              right: 0,
              bottom: 0,
              child: pane(widget.second),
            ),
          ],
        );
        return fms.corporate
            ? Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(fms.boxRadius),
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(fms.boxRadius),
                  border: Border.all(color: c.outlineVariant),
                ),
                child: panes,
              )
            : panes;
      },
    );
  }
}
