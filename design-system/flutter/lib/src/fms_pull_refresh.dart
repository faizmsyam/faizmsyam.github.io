import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

import 'package:flutter/services.dart';

/// Pull to refresh. The list slides down and uncovers a turning arrow.
class FmsPullRefresh extends StatefulWidget {
  const FmsPullRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.radius,
  });

  final Future<void> Function() onRefresh;

  /// A vertical scroll view, for example a ListView.
  final Widget child;
  final double? radius;

  @override
  State<FmsPullRefresh> createState() => _FmsPullRefreshState();
}

class _FmsPullRefreshState extends State<FmsPullRefresh>
    with TickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const double _trigger = 74;

  late final AnimationController _back = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  double _pull = 0;
  double _from = 0;
  double _to = 0;
  bool _busy = false;

  /// The sheet slows down the further it is pulled.
  double get _offset => _busy || _back.isAnimating || _pull == 0
      ? _from + (_to - _from) * Curves.easeOutCubic.transform(_back.value)
      : 130 * (1 - math.exp(-_pull / 130));

  @override
  void initState() {
    super.initState();
    _back.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _back.dispose();
    _spin.dispose();
    super.dispose();
  }

  void _glide(double to) {
    _from = _offset;
    _to = to;
    _pull = 0;
    _back.forward(from: 0);
  }

  Future<void> _release() async {
    if (_offset < _trigger) {
      _glide(0);
      return;
    }
    HapticFeedback.mediumImpact();
    _glide(_trigger);
    _busy = true;
    _spin.repeat();
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        _busy = false;
        _spin.stop();
        _glide(0);
      }
    }
  }

  bool _onScroll(ScrollNotification n) {
    if (_busy || n.depth != 0) return false;
    if (n is OverscrollNotification && n.overscroll < 0) {
      setState(() => _pull -= n.overscroll);
    } else if (n is ScrollUpdateNotification && _pull > 0) {
      setState(() => _pull = math.max(0, _pull - (n.scrollDelta ?? 0)));
    } else if (n is ScrollEndNotification && _pull > 0) {
      _release();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double offset = _offset;
    final double ready = (offset / _trigger).clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(_radius + 6),
      child: ColoredBox(
        // Plain while closed, so no color shows through the corners.
        color: offset > 0 ? c.primary : c.surface,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: _trigger,
              child: Center(
                child: RotationTransition(
                  turns: _spin,
                  child: Transform.rotate(
                    angle: offset * 0.07,
                    child: Transform.scale(
                      scale: 0.4 + 0.6 * ready,
                      child: Icon(
                        Icons.refresh_rounded,
                        size: 32,
                        color: c.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: Offset(0, offset),
              child: Material(
                color: c.surface,
                borderRadius: BorderRadius.circular(_radius + 6),
                clipBehavior: Clip.antiAlias,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: ScrollConfiguration(
                    // Clamping physics report the overscroll on every platform.
                    behavior: ScrollConfiguration.of(context).copyWith(
                      overscroll: false,
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: ClampingScrollPhysics(),
                      ),
                    ),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
