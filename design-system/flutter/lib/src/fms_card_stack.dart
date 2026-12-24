import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

import 'package:flutter/services.dart';

class FmsStackItem {
  const FmsStackItem(this.kind, this.title, this.detail);

  final String kind;
  final String title;
  final String detail;
}

/// Pile of requests. Throw the top card right to approve, left to reject.
class FmsCardStack extends StatefulWidget {
  const FmsCardStack({
    super.key,
    required this.items,
    required this.onAnswer,
    this.height = 156,
    this.radius,
  });

  final List<FmsStackItem> items;
  final void Function(FmsStackItem item, bool approved) onAnswer;
  final double height;
  final double? radius;

  @override
  State<FmsCardStack> createState() => _FmsCardStackState();
}

class _FmsCardStackState extends State<FmsCardStack> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const Color _success = Color(0xFF16794A);

  late final List<FmsStackItem> _pile = [...widget.items];
  double _x = 0;
  bool _dragging = false;
  bool _thrown = false;

  Future<void> _answer(bool approved) async {
    if (_thrown || _pile.isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() {
      _dragging = false;
      _thrown = true;
      _x = approved ? 480 : -480;
    });
    await Future<void>.delayed(_fms.time(280));
    if (!mounted) return;
    final FmsStackItem item = _pile.first;
    setState(() {
      _pile.removeAt(0);
      _thrown = false;
      _x = 0;
    });
    widget.onAnswer(item, approved);
  }

  void _release() {
    if (_x.abs() > 90) {
      _answer(_x > 0);
    } else {
      setState(() {
        _dragging = false;
        _x = 0;
      });
    }
  }

  Widget _card(FmsStackItem item, bool top, ColorScheme c) {
    final bool yes = _x > 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(_fms.by(22, 18)),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(_radius * 1.6),
        border: Border.all(color: c.outlineVariant, width: _fms.line),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.kind,
                style: TextStyle(
                  color: c.onPrimaryContainer,
                  fontSize: _fms.font(15),
                  fontWeight: _fms.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.onSurface,
                  fontSize: _fms.font(24),
                  fontWeight: _fms.heavy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.onSurfaceVariant,
                  fontSize: _fms.text,
                ),
              ),
            ],
          ),
          if (top)
            Positioned(
              right: 0,
              top: 0,
              child: Opacity(
                opacity: math.min(1, _x.abs() / 70),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: yes ? _success : c.error,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    yes ? 'Setuju' : 'Tolak',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: _fms.heavy,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _button(bool approve, ColorScheme c) {
    return Semantics(
      button: true,
      label: approve ? 'Setujui' : 'Tolak',
      child: Material(
        color: approve ? _success : c.error,
        borderRadius: BorderRadius.circular(_radius * 1.4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _answer(approve),
          child: SizedBox.square(
            dimension: _fms.by(60, 44),
            child: Icon(
              approve ? Icons.check_rounded : Icons.close_rounded,
              size: _fms.by(30, 20),
              color: approve ? Colors.white : c.onError,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int shown = math.min(3, _pile.length);
    final double height = MediaQuery.textScalerOf(context).scale(widget.height);
    final Duration time = Duration(
      milliseconds: _dragging ? 0 : (_thrown ? 280 : 420),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height + 26,
          child: _pile.isEmpty
              ? Center(
                  child: Text(
                    'Semua sudah diproses',
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.text,
                    ),
                  ),
                )
              : Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Deepest card first, so the first item ends up on top.
                    for (int depth = shown - 1; depth >= 0; depth--)
                      AnimatedPositioned(
                        key: ObjectKey(_pile[depth]),
                        duration: time,
                        curve: _thrown ? Curves.easeIn : _fms.spring,
                        left: depth == 0 ? _x : 0,
                        right: depth == 0 ? -_x : 0,
                        top: depth * 13.0,
                        height: height,
                        child: AnimatedScale(
                          scale: 1 - depth * 0.06,
                          alignment: Alignment.bottomCenter,
                          duration: time,
                          curve: _fms.spring,
                          child: AnimatedRotation(
                            turns: depth == 0 ? _x / 5760 : 0,
                            duration: time,
                            child: GestureDetector(
                              onHorizontalDragStart: (_) => _dragging = true,
                              onHorizontalDragUpdate: (DragUpdateDetails d) {
                                if (_thrown || depth != 0) return;
                                setState(() => _x += d.delta.dx);
                              },
                              onHorizontalDragEnd: (_) => _release(),
                              onHorizontalDragCancel: _release,
                              child: _card(_pile[depth], depth == 0, c),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _button(false, c),
            const SizedBox(width: 18),
            _button(true, c),
          ],
        ),
      ],
    );
  }
}
