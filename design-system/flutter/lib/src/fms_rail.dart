import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu baris kartu yang digeser mendatar dan berhenti pas di tepi kartu.
class FmsRail extends StatefulWidget {
  const FmsRail({
    super.key,
    required this.children,
    this.title,
    this.width = 158,
    this.height = 150,
  });

  final List<Widget> children;
  final String? title;

  /// Ukuran satu kartu.
  final double width;
  final double height;

  @override
  State<FmsRail> createState() => _FmsRailState();
}

class _FmsRailState extends State<FmsRail> with SingleTickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();
  late final Ticker _ticker = createTicker(_settle);
  double _last = 0;
  double _lean = 0;
  double _before = 0;
  double _after = 1;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_moved);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _measure(ScrollMetrics m) {
    final double before = m.extentBefore;
    final double after = m.extentAfter;
    if (before != _before || after != _after) {
      setState(() {
        _before = before;
        _after = after;
      });
    }
  }

  void _moved() {
    _measure(_scroll.position);
    if (FmsTokens.of(context).lively && !_ticker.isActive) {
      _last = _scroll.offset;
      _ticker.start();
    }
  }

  /// Cards lean into the speed and straighten up when it stops.
  void _settle(Duration _) {
    final double speed = _scroll.offset - _last;
    _last = _scroll.offset;
    final double next = _lean + ((speed * 0.32).clamp(-9, 9) - _lean) * 0.22;
    if (next.abs() < 0.05 && speed == 0) _ticker.stop();
    setState(() => _lean = _ticker.isActive ? next : 0);
  }

  void _step(int way) => _scroll.animateTo(
    (_scroll.offset + way * _scroll.position.viewportDimension * 0.75).clamp(
      0,
      _scroll.position.maxScrollExtent,
    ),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double gap = fms.gap;
    final double left = (_before / 26).clamp(0, 1);
    final double right = (_after / 26).clamp(0, 1);

    Widget arrow(IconData icon, String label, bool on, int way) => Padding(
      padding: const EdgeInsets.only(left: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fms.by(c.surfaceContainerHighest, c.surface),
          borderRadius: BorderRadius.circular(fms.buttonRadius),
          border: fms.corporate ? Border.all(color: c.outlineVariant) : null,
        ),
        child: FmsIconTap(
          icon,
          label: label,
          size: fms.buttonHeight - 6,
          color: c.onSurface,
          onTap: on ? () => _step(way) : null,
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          children: [
            Expanded(
              child: widget.title == null
                  ? const SizedBox()
                  : Semantics(
                      header: true,
                      child: Text(
                        widget.title!,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: fms.text * fms.by(1.3, 1.15),
                          height: 1.25,
                          fontWeight: fms.by(fms.heavy, fms.semi),
                        ),
                      ),
                    ),
            ),
            if (_before + _after > 1) ...[
              arrow(
                Icons.chevron_left_rounded,
                fms.say('Sebelumnya', 'Back'),
                _before > 1,
                -1,
              ),
              arrow(
                Icons.chevron_right_rounded,
                fms.say('Berikutnya', 'Next'),
                _after > 1,
                1,
              ),
            ],
          ],
        ),
        SizedBox(
          height: widget.height,
          // The edge fades only on the side that has more to show.
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (Rect box) => LinearGradient(
              colors: [
                Colors.black.withValues(alpha: 1 - left),
                Colors.black,
                Colors.black,
                Colors.black.withValues(alpha: 1 - right),
              ],
              stops: [0, 26 / box.width, 1 - 26 / box.width, 1],
            ).createShader(box),
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false,
                dragDevices: PointerDeviceKind.values.toSet(),
              ),
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: (ScrollMetricsNotification n) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _measure(n.metrics);
                  });
                  return false;
                },
                child: ListView.separated(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  physics: _FmsSnap(widget.width + gap),
                  itemCount: widget.children.length,
                  separatorBuilder: (_, int i) => SizedBox(width: gap),
                  itemBuilder: (BuildContext context, int i) => Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.skewX(-_lean * math.pi / 180),
                    child: SizedBox(
                      width: widget.width,
                      child: widget.children[i],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Berhenti pas di tepi kartu terdekat.
class _FmsSnap extends ScrollPhysics {
  const _FmsSnap(this.step, {super.parent});

  final double step;

  @override
  _FmsSnap applyTo(ScrollPhysics? ancestor) =>
      _FmsSnap(step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (position.outOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }
    final Tolerance near = toleranceFor(position);
    // Where the throw would end, rounded to a card.
    final double end = position.pixels + velocity * 0.28;
    // The faded edge keeps a sliver of the card before it.
    final double target = (((end + 26) / step).roundToDouble() * step - 26)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() < near.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: near,
    );
  }
}
