import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Dua gambar bertumpuk dengan garis yang bisa digeser.
class FmsCompare extends StatefulWidget {
  const FmsCompare({
    super.key,
    required this.before,
    required this.after,
    this.beforeLabel,
    this.afterLabel,
    this.ratio = 3 / 2,
    this.initial = 0.5,
    this.maxWidth = 480,
  });

  final Widget before;
  final Widget after;

  /// Nama tiap gambar. Bawaannya Sebelum dan Sesudah.
  final String? beforeLabel;
  final String? afterLabel;
  final double ratio;

  /// Letak garis saat mulai, 0 sampai 1.
  final double initial;
  final double maxWidth;

  @override
  State<FmsCompare> createState() => _FmsCompareState();
}

class _FmsCompareState extends State<FmsCompare> {
  late double _at = widget.initial;
  bool _held = false;
  bool _focused = false;

  void _set(double value) => setState(() => _at = value.clamp(0, 1));

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final String first = widget.beforeLabel ?? fms.say('Sebelum', 'Before');
    final String second = widget.afterLabel ?? fms.say('Sesudah', 'After');
    String said(double at) =>
        '$first ${(at.clamp(0, 1) * 100).round()}%, '
        '$second ${100 - (at.clamp(0, 1) * 100).round()}%';

    Widget name(String text, {required bool left, required bool shown}) =>
        Positioned(
          left: left ? 12 : null,
          right: left ? null : 12,
          bottom: 12,
          child: AnimatedOpacity(
            duration: fms.time(200),
            opacity: shown ? 1 : 0,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 11,
                vertical: fms.by(4, 2),
              ),
              decoration: BoxDecoration(
                color: const Color(0xB814100A),
                borderRadius: BorderRadius.circular(fms.smallRadius),
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: fms.text - fms.by(1, 2),
                  fontWeight: fms.by(fms.bold, FontWeight.w400),
                ),
              ),
            ),
          ),
        );

    final double knob = fms.by(52, 36);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.maxWidth),
      child: AspectRatio(
        aspectRatio: widget.ratio,
        child: Semantics(
          slider: true,
          label: fms.say('Geser untuk membandingkan', 'Drag to compare'),
          value: said(_at),
          increasedValue: said(_at + 0.05),
          decreasedValue: said(_at - 0.05),
          onIncrease: () => _set(_at + 0.05),
          onDecrease: () => _set(_at - 0.05),
          child: Focus(
            onFocusChange: (bool on) => setState(() => _focused = on),
            onKeyEvent: (FocusNode _, KeyEvent e) {
              final double step = switch (e.logicalKey) {
                LogicalKeyboardKey.arrowLeft => -0.02,
                LogicalKeyboardKey.arrowRight => 0.02,
                _ => 0,
              };
              if (e is KeyUpEvent || step == 0) return KeyEventResult.ignored;
              _set(_at + step);
              return KeyEventResult.handled;
            },
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) {
                final double w = box.maxWidth;
                return MouseRegion(
                  cursor: SystemMouseCursors.resizeLeftRight,
                  // The whole picture is the handle, not only the knob.
                  child: GestureDetector(
                    onTapDown: (TapDownDetails d) =>
                        _set(d.localPosition.dx / w),
                    onHorizontalDragStart: (DragStartDetails d) {
                      _held = true;
                      _set(d.localPosition.dx / w);
                    },
                    onHorizontalDragUpdate: (DragUpdateDetails d) =>
                        _set(d.localPosition.dx / w),
                    onHorizontalDragEnd: (_) => setState(() => _held = false),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(fms.boxRadius),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          widget.before,
                          ClipRect(clipper: _FmsFrom(_at), child: widget.after),
                          name(first, left: true, shown: _at > 0.24),
                          name(second, left: false, shown: _at < 0.76),
                          Positioned(
                            left: _at * w - knob / 2,
                            top: 0,
                            bottom: 0,
                            width: knob,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: fms.by(4, 2),
                                  color: Colors.white,
                                ),
                                AnimatedScale(
                                  duration: fms.time(320),
                                  curve: fms.spring,
                                  scale: _held && fms.lively ? 0.86 : 1,
                                  child: Container(
                                    height: knob,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(
                                        fms.by(knob / 2, fms.radius),
                                      ),
                                      border: _focused
                                          ? Border.all(
                                              color: c.primary,
                                              width: 3,
                                            )
                                          : null,
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x4D000000),
                                          blurRadius: 12,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.code_rounded,
                                      size: fms.by(28, 20),
                                      color: const Color(0xFF241A07),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Bagian kanan gambar, mulai dari [at].
class _FmsFrom extends CustomClipper<Rect> {
  const _FmsFrom(this.at);

  final double at;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(size.width * at, 0, size.width, size.height);

  @override
  bool shouldReclip(_FmsFrom old) => old.at != at;
}
