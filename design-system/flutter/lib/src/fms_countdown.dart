import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Countdown on flip boards, like the departure board at a station.
class FmsCountdown extends StatefulWidget {
  const FmsCountdown({
    super.key,
    required this.duration,
    this.onFinished,
    this.radius,
  });

  final Duration duration;
  final VoidCallback? onFinished;
  final double? radius;

  @override
  State<FmsCountdown> createState() => _FmsCountdownState();
}

class _FmsCountdownState extends State<FmsCountdown> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  late final DateTime _end;
  late Duration _left = widget.duration;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _end = DateTime.now().add(widget.duration);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final Duration left = _end.difference(DateTime.now());
    setState(() => _left = left.isNegative ? Duration.zero : left);
    if (left > Duration.zero) return;
    _timer.cancel();
    widget.onFinished?.call();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Widget _panel(String label, int value, ColorScheme c) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _FlipPanel(
          text: value.toString().padLeft(2, '0'),
          radius: _radius,
          fill: _left == Duration.zero
              ? c.primary
              : _fms.by(c.onSurface, c.surfaceContainerHighest),
          ink: _left == Duration.zero
              ? c.onPrimary
              : _fms.by(c.surface, c.onSurface),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: c.onSurface,
            fontSize: _fms.font(15),
            fontWeight: _fms.semi,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    // Round up, so the board starts on the full number.
    final int seconds = (_left.inMilliseconds / 1000).round();

    return Semantics(
      label: 'Sisa ${seconds ~/ 3600} jam ${seconds ~/ 60 % 60} menit',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _panel('Jam', seconds ~/ 3600, c),
            SizedBox(width: _fms.by(14, 10)),
            _panel('Menit', seconds ~/ 60 % 60, c),
            SizedBox(width: _fms.by(14, 10)),
            _panel('Detik', seconds % 60, c),
          ],
        ),
      ),
    );
  }
}

class _FlipPanel extends StatefulWidget {
  const _FlipPanel({
    required this.text,
    required this.radius,
    required this.fill,
    required this.ink,
  });

  final String text;
  final double radius;
  final Color fill;
  final Color ink;

  @override
  State<_FlipPanel> createState() => _FlipPanelState();
}

class _FlipPanelState extends State<_FlipPanel>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);

  double get _width => _fms.by(94, 64);
  double get _height => _fms.by(92, 60);

  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
    value: 1,
  );
  late String _old = widget.text;

  @override
  void didUpdateWidget(_FlipPanel old) {
    super.didUpdateWidget(old);
    if (old.text == widget.text) return;
    _old = old.text;
    _flip.forward(from: 0);
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  /// Top or bottom half of a full panel.
  Widget _half(String text, {required bool top}) {
    final Radius corner = Radius.circular(widget.radius);

    return ClipRRect(
      borderRadius: top
          ? BorderRadius.vertical(top: corner)
          : BorderRadius.vertical(bottom: corner),
      child: Align(
        alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
        heightFactor: 0.5,
        child: Container(
          width: _width,
          height: _height,
          color: widget.fill,
          alignment: Alignment.center,
          child: Text(
            text,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              color: widget.ink,
              fontSize: _fms.font(58),
              height: 1,
              fontWeight: _fms.heavy,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fold(double angle, {required bool top, required Widget child}) {
    return Transform(
      alignment: top ? Alignment.bottomCenter : Alignment.topCenter,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0024)
        ..rotateX(angle),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flip,
      builder: (BuildContext context, _) {
        final double t = _flip.value;
        final double down = Curves.easeIn.transform(math.min(1, t * 2));
        final double land = Curves.easeOutBack.transform(
          math.max(0, t * 2 - 1),
        );

        return SizedBox(
          width: _width,
          height: _height + 2,
          child: Stack(
            children: [
              Positioned(top: 0, child: _half(widget.text, top: true)),
              Positioned(
                bottom: 0,
                child: _half(t < 1 ? _old : widget.text, top: false),
              ),
              if (t < 0.5)
                Positioned(
                  top: 0,
                  child: _fold(
                    down * math.pi / 2,
                    top: true,
                    child: _half(_old, top: true),
                  ),
                )
              else if (t < 1)
                Positioned(
                  bottom: 0,
                  child: _fold(
                    (land - 1) * math.pi / 2,
                    top: false,
                    child: _half(widget.text, top: false),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
