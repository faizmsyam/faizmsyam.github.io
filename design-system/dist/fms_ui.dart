// FMS Design System v1.0.0 | MIT License | (c) 2026 FMS Projects
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Tema FMS. Pakai di MaterialApp:
/// `MaterialApp(theme: FmsTheme.light(), darkTheme: FmsTheme.dark())`
abstract final class FmsTheme {
  static const double radius = 14;
  static const Duration duration = Duration(milliseconds: 450);
  static const Curve spring = Cubic(0.34, 1.55, 0.64, 1);

  /// Daftarkan font-nya di pubspec.yaml. Tanpa itu Flutter memakai font bawaan.
  static const String fontFamily = 'Plus Jakarta Sans';

  static const Color success = Color(0xFF16794A);
  static const Color warning = Color(0xFF9A5700);

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFFFB800),
    onPrimary: Color(0xFF2F1C00),
    primaryContainer: Color(0xFFFEECCE),
    onPrimaryContainer: Color(0xFF875F00),
    secondary: Color(0xFF241A07),
    onSecondary: Color(0xFFFFFFFF),
    error: Color(0xFFC8232C),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF241A07),
    onSurfaceVariant: Color(0xFF695F4E),
    surfaceContainerHighest: Color(0xFFF9F6F0),
    outline: Color(0xFF695F4E),
    outlineVariant: Color(0xFFE3DDD3),
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFFC527),
    onPrimary: Color(0xFF2F1C00),
    primaryContainer: Color(0xFF483207),
    onPrimaryContainer: Color(0xFFFFC527),
    secondary: Color(0xFFF7F3EC),
    onSecondary: Color(0xFF20180B),
    error: Color(0xFFFF8F87),
    onError: Color(0xFF3A0505),
    surface: Color(0xFF20180B),
    onSurface: Color(0xFFF7F3EC),
    onSurfaceVariant: Color(0xFFB9B0A0),
    surfaceContainerHighest: Color(0xFF2D2413),
    outline: Color(0xFFB9B0A0),
    outlineVariant: Color(0xFF493E2B),
  );

  static ThemeData light() => _build(lightScheme);
  static ThemeData dark() => _build(darkScheme);

  static ThemeData _build(ColorScheme scheme) {
    final RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        shape: shape.copyWith(side: BorderSide(color: scheme.outlineVariant)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

enum FmsButtonVariant { primary, soft, outline, danger }

/// Button with a springy press. Pass a null [onPressed] to disable it.
class FmsButton extends StatefulWidget {
  const FmsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = FmsButtonVariant.primary,
    this.radius = 14,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final FmsButtonVariant variant;
  final double radius;

  @override
  State<FmsButton> createState() => _FmsButtonState();
}

class _FmsButtonState extends State<FmsButton> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool outline = widget.variant == FmsButtonVariant.outline;
    final (Color fill, Color ink) = switch (widget.variant) {
      FmsButtonVariant.primary => (c.primary, c.onPrimary),
      FmsButtonVariant.soft => (c.primaryContainer, c.onPrimaryContainer),
      FmsButtonVariant.outline => (Colors.transparent, c.onSurface),
      FmsButtonVariant.danger => (c.error, c.onError),
    };

    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      child: AnimatedOpacity(
        opacity: widget.onPressed == null ? 0.45 : 1,
        duration: const Duration(milliseconds: 200),
        child: AnimatedScale(
          scale: _down ? 0.93 : 1,
          duration: Duration(milliseconds: _down ? 90 : 450),
          curve: _down ? Curves.easeOut : _spring,
          child: Material(
            color: fill,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(widget.radius),
              side: outline
                  ? BorderSide(color: c.outlineVariant, width: 2)
                  : BorderSide.none,
            ),
            child: InkWell(
              onTap: widget.onPressed,
              onHighlightChanged: (bool down) => setState(() => _down = down),
              splashColor: ink.withValues(alpha: 0.18),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, size: 20, color: ink),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _AsyncPhase { idle, busy, done, failed }

/// Runs [onPressed] and shows progress, success or failure inside the button.
class FmsAsyncButton extends StatefulWidget {
  const FmsAsyncButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.doneLabel = 'Berhasil',
    this.failedLabel = 'Gagal, coba lagi',
    this.width = 220,
    this.radius = 14,
  });

  final String label;
  final Future<void> Function() onPressed;
  final String doneLabel;
  final String failedLabel;
  final double width;
  final double radius;

  @override
  State<FmsAsyncButton> createState() => _FmsAsyncButtonState();
}

class _FmsAsyncButtonState extends State<FmsAsyncButton> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Color _success = Color(0xFF16794A);
  static const double _height = 56;

  _AsyncPhase _phase = _AsyncPhase.idle;

  Future<void> _run() async {
    if (_phase != _AsyncPhase.idle) return;
    setState(() => _phase = _AsyncPhase.busy);
    _AsyncPhase result = _AsyncPhase.done;
    try {
      await widget.onPressed();
    } catch (_) {
      result = _AsyncPhase.failed;
    }
    if (!mounted) return;
    setState(() => _phase = result);
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (mounted) setState(() => _phase = _AsyncPhase.idle);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool busy = _phase == _AsyncPhase.busy;
    final (Color fill, Color ink, String label) = switch (_phase) {
      _AsyncPhase.done => (_success, Colors.white, widget.doneLabel),
      _AsyncPhase.failed => (c.error, c.onError, widget.failedLabel),
      _ => (c.primary, c.onPrimary, widget.label),
    };

    return Semantics(
      button: true,
      liveRegion: true,
      label: busy ? 'Memproses' : label,
      excludeSemantics: true,
      onTap: _run,
      child: GestureDetector(
        onTap: _run,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 450),
          curve: _spring,
          width: busy ? _height : widget.width,
          height: _height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(
              busy ? _height / 2 : widget.radius,
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: busy
                ? SizedBox.square(
                    key: const ValueKey<String>('busy'),
                    dimension: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: ink,
                    ),
                  )
                : FittedBox(
                    key: ValueKey<_AsyncPhase>(_phase),
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_phase == _AsyncPhase.done) ...[
                          Icon(Icons.check_rounded, color: ink),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: TextStyle(
                            color: ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Destructive action that only runs after a full press-and-hold.
class FmsHoldConfirm extends StatefulWidget {
  const FmsHoldConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.doneLabel = 'Terhapus',
    this.hold = const Duration(milliseconds: 1100),
    this.width = 236,
    this.radius = 14,
  });

  final String label;
  final VoidCallback onConfirmed;
  final String doneLabel;
  final Duration hold;
  final double width;
  final double radius;

  @override
  State<FmsHoldConfirm> createState() => _FmsHoldConfirmState();
}

class _FmsHoldConfirmState extends State<FmsHoldConfirm>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  late final AnimationController _fill = AnimationController(
    vsync: this,
    duration: widget.hold,
    reverseDuration: const Duration(milliseconds: 350),
  )..addStatusListener(_onStatus);

  bool _down = false;
  bool _done = false;

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _down = false;
      _done = true;
    });
    widget.onConfirmed();
  }

  void _press() {
    if (_done) return;
    setState(() => _down = true);
    _fill.forward();
  }

  void _release() {
    if (_done) return;
    setState(() => _down = false);
    _fill.reverse();
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  Widget _layer(Color background, Color ink) {
    return Container(
      height: 60,
      width: widget.width,
      color: background,
      alignment: Alignment.center,
      child: Text(
        _done ? widget.doneLabel : widget.label,
        style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color rest = Color.alphaBlend(
      c.error.withValues(alpha: 0.14),
      c.surface,
    );

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        button: true,
        label: _done ? widget.doneLabel : widget.label,
        excludeSemantics: true,
        onLongPress: _press,
        child: GestureDetector(
          onTapDown: (_) => _press(),
          onTapUp: (_) => _release(),
          onTapCancel: _release,
          child: AnimatedScale(
            scale: _down ? 0.96 : 1,
            duration: const Duration(milliseconds: 450),
            curve: _spring,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.radius),
              child: Stack(
                children: [
                  _layer(rest, c.error),
                  AnimatedBuilder(
                    animation: _fill,
                    builder: (BuildContext context, Widget? child) => ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: _fill.value,
                        heightFactor: 1,
                        child: child,
                      ),
                    ),
                    child: _layer(c.error, c.onError),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Slide the handle to the end to confirm a payment or another big step.
class FmsSwipeConfirm extends StatefulWidget {
  const FmsSwipeConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.doneLabel = 'Berhasil',
    this.radius = 14,
  });

  final String label;
  final VoidCallback onConfirmed;
  final String doneLabel;
  final double radius;

  @override
  State<FmsSwipeConfirm> createState() => _FmsSwipeConfirmState();
}

class _FmsSwipeConfirmState extends State<FmsSwipeConfirm>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Color _success = Color(0xFF16794A);
  static const double _height = 68;
  static const double _thumb = 56;
  static const double _gap = 6;

  late final AnimationController _back = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  double _x = 0;
  double _from = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _back.addListener(() {
      final double t = _spring.transform(_back.value);
      setState(() => _x = (_from * (1 - t)).clamp(0.0, double.infinity));
    });
  }

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _finish(double limit) {
    HapticFeedback.mediumImpact();
    setState(() {
      _x = limit;
      _done = true;
    });
    widget.onConfirmed();
  }

  void _release(double limit) {
    if (_done) return;
    if (_x > limit * 0.82) {
      _finish(limit);
    } else {
      _from = _x;
      _back.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final BorderRadius outer = BorderRadius.circular(widget.radius + _gap);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double limit = box.maxWidth - _thumb - _gap * 2;
        final double progress = (_x / limit).clamp(0.0, 1.0);

        return Semantics(
          button: true,
          label: _done ? widget.doneLabel : widget.label,
          excludeSemantics: true,
          onTap: _done ? null : () => _finish(limit),
          child: Container(
            height: _height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.primaryContainer,
              borderRadius: outer,
            ),
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: Duration(milliseconds: _done ? 250 : 0),
                  width: _x + _thumb + _gap * 2,
                  decoration: BoxDecoration(
                    color: _done ? _success : c.primary,
                    borderRadius: outer,
                  ),
                ),
                Center(
                  child: Opacity(
                    opacity: _done ? 1 : (1 - progress * 1.7).clamp(0.0, 1.0),
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: _done ? 0 : _thumb,
                        right: _done ? _thumb : 0,
                      ),
                      child: Text(
                        _done ? widget.doneLabel : widget.label,
                        style: TextStyle(
                          color: _done ? Colors.white : c.onPrimaryContainer,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: _gap + _x,
                  top: _gap,
                  child: GestureDetector(
                    onHorizontalDragUpdate: (DragUpdateDetails d) {
                      if (_done) return;
                      _back.stop();
                      setState(() {
                        _x = (_x + d.delta.dx).clamp(0.0, limit);
                      });
                    },
                    onHorizontalDragEnd: (_) => _release(limit),
                    onHorizontalDragCancel: () => _release(limit),
                    child: Container(
                      width: _thumb,
                      height: _thumb,
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(widget.radius),
                      ),
                      child: Icon(
                        _done
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        color: _done ? _success : c.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Like button with a popping heart, a burst and a rolling counter.
class FmsLikeButton extends StatefulWidget {
  const FmsLikeButton({
    super.key,
    required this.count,
    this.liked = false,
    this.onChanged,
    this.radius = 14,
  });

  final int count;
  final bool liked;
  final ValueChanged<bool>? onChanged;
  final double radius;

  @override
  State<FmsLikeButton> createState() => _FmsLikeButtonState();
}

class _FmsLikeButtonState extends State<FmsLikeButton>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
    value: 1,
  );
  late bool _liked = widget.liked;
  late int _count = widget.count;

  void _toggle() {
    HapticFeedback.selectionClick();
    setState(() {
      _liked = !_liked;
      _count += _liked ? 1 : -1;
    });
    if (_liked) _burst.forward(from: 0);
    widget.onChanged?.call(_liked);
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        button: true,
        toggled: _liked,
        label: 'Suka, $_count',
        excludeSemantics: true,
        onTap: _toggle,
        child: GestureDetector(
          onTap: _toggle,
          child: Container(
            height: 64,
            padding: const EdgeInsets.fromLTRB(20, 0, 26, 0),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(widget.radius + 6),
              border: Border.all(color: c.outlineVariant, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _burst,
                  builder: (BuildContext context, Widget? child) {
                    final double pop = _spring.transform(_burst.value);
                    return CustomPaint(
                      painter: _LikeBurstPainter(
                        progress: _burst.value,
                        colors: [c.error, c.onPrimaryContainer, c.onSurface],
                      ),
                      child: Transform.scale(
                        scale: _liked ? 0.3 + 0.7 * pop : 1,
                        child: child,
                      ),
                    );
                  },
                  child: Icon(
                    _liked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 34,
                    color: _liked ? c.error : c.onSurface,
                  ),
                ),
                const SizedBox(width: 12),
                ClipRect(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    transitionBuilder: (Widget child, Animation<double> a) {
                      final bool incoming = child.key == ValueKey<int>(_count);
                      final double from = incoming == _liked ? 1 : -1;
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: Offset(0, from),
                          end: Offset.zero,
                        ).animate(a),
                        child: child,
                      );
                    },
                    child: Text(
                      '$_count',
                      key: ValueKey<int>(_count),
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LikeBurstPainter extends CustomPainter {
  const _LikeBurstPainter({required this.progress, required this.colors});

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final Offset center = size.center(Offset.zero);
    final double spread = Curves.easeOutCubic.transform(progress);
    final double fade = 1 - Curves.easeInCubic.transform(progress);
    for (int i = 0; i < 12; i++) {
      final double angle = i / 12 * math.pi * 2;
      final double reach = (i.isOdd ? 46 : 32) * spread;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * reach,
        4 * fade,
        Paint()..color = colors[i % colors.length],
      );
    }
  }

  @override
  bool shouldRepaint(_LikeBurstPainter old) => old.progress != progress;
}

class FmsFabAction {
  const FmsFabAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// Floating action button that fans its actions out in an arc.
class FmsFabMenu extends StatefulWidget {
  const FmsFabMenu({
    super.key,
    required this.actions,
    this.label = 'Buat baru',
    this.reach = 104,
    this.radius = 14,
  });

  final List<FmsFabAction> actions;
  final String label;
  final double reach;
  final double radius;

  @override
  State<FmsFabMenu> createState() => _FmsFabMenuState();
}

class _FmsFabMenuState extends State<FmsFabMenu>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    reverseDuration: const Duration(milliseconds: 220),
  );

  bool get _isOpen =>
      _open.status == AnimationStatus.forward ||
      _open.status == AnimationStatus.completed;

  void _toggle() {
    setState(() {
      _isOpen ? _open.reverse() : _open.forward();
    });
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  Widget _item(FmsFabAction action, int index, ColorScheme c) {
    final int last = math.max(1, widget.actions.length - 1);
    final double angle = (200 + 140 * index / last) * math.pi / 180;
    final double delay = index * 0.08;
    final Curve enter = Interval(
      delay,
      math.min(1.0, delay + 0.7),
      curve: _spring,
    );

    return AnimatedBuilder(
      animation: _open,
      builder: (BuildContext context, Widget? child) {
        final double t = _open.status == AnimationStatus.reverse
            ? _open.value
            : enter.transform(_open.value);
        return Transform.translate(
          offset: Offset(math.cos(angle), math.sin(angle)) * widget.reach * t,
          child: Transform.scale(
            scale: math.max(0.0, 0.2 + 0.8 * t),
            child: Visibility(visible: _open.value > 0, child: child!),
          ),
        );
      },
      child: Tooltip(
        message: action.label,
        child: Material(
          color: c.surface,
          elevation: 2,
          borderRadius: BorderRadius.circular(widget.radius * 1.3),
          child: InkWell(
            borderRadius: BorderRadius.circular(widget.radius * 1.3),
            onTap: () {
              _toggle();
              action.onPressed();
            },
            child: SizedBox.square(
              dimension: 54,
              child: Icon(action.icon, color: c.onSurface),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    // The box is as large as the open fan, so every action stays tappable.
    return SizedBox(
      width: widget.reach * 2 + 60,
      height: widget.reach + 96,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          for (final (int i, FmsFabAction action) in widget.actions.indexed)
            _item(action, i, c),
          Semantics(
            button: true,
            expanded: _isOpen,
            label: widget.label,
            child: AnimatedBuilder(
              animation: _open,
              builder: (BuildContext context, Widget? child) {
                final double t = _spring.transform(_open.value);
                return Material(
                  color: c.primary,
                  borderRadius: BorderRadius.circular(
                    widget.radius * 1.6 +
                        (34 - widget.radius * 1.6) * _open.value,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _toggle,
                    child: SizedBox.square(
                      dimension: 68,
                      child: Transform.rotate(
                        angle: t * math.pi * 0.75,
                        child: child,
                      ),
                    ),
                  ),
                );
              },
              child: Icon(Icons.add_rounded, size: 32, color: c.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Segmented control whose pill stretches while it travels.
class FmsSegmented extends StatefulWidget {
  const FmsSegmented({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.radius = 14,
  });

  final List<String> items;
  final int selected;
  final ValueChanged<int> onChanged;
  final double radius;

  @override
  State<FmsSegmented> createState() => _FmsSegmentedState();
}

class _FmsSegmentedState extends State<FmsSegmented> {
  static const Duration _fast = Duration(milliseconds: 260);
  static const Duration _slow = Duration(milliseconds: 480);
  bool _forward = true;

  @override
  void didUpdateWidget(FmsSegmented old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) {
      _forward = widget.selected > old.selected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double slot = (box.maxWidth - 10) / widget.items.length;
        final double left = slot * widget.selected;

        return Container(
          height: 56,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: c.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(widget.radius + 5),
          ),
          child: Stack(
            children: [
              // Each edge has its own speed: the leading one runs ahead.
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: left),
                duration: _forward ? _slow : _fast,
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double start, _) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: left + slot),
                    duration: _forward ? _fast : _slow,
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext context, double end, _) {
                      return Positioned(
                        left: start,
                        width: end - start,
                        top: 0,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.onSurface,
                            borderRadius: BorderRadius.circular(widget.radius),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              Row(
                children: [
                  for (final (int i, String item) in widget.items.indexed)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == widget.selected,
                        inMutuallyExclusiveGroup: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => widget.onChanged(i),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 250),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: i == widget.selected
                                    ? c.surface
                                    : c.onSurfaceVariant,
                              ),
                              child: Text(item, maxLines: 1),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Shows a code with a button that copies it and confirms in place.
class FmsCopyField extends StatefulWidget {
  const FmsCopyField({super.key, required this.text, this.radius = 14});

  final String text;
  final double radius;

  @override
  State<FmsCopyField> createState() => _FmsCopyFieldState();
}

class _FmsCopyFieldState extends State<FmsCopyField> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Color _success = Color(0xFF16794A);

  Timer? _timer;
  bool _done = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _done = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _done = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color ink = _done ? Colors.white : c.onPrimary;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 7, 7, 7),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(widget.radius + 7),
          border: Border.all(color: c.outlineVariant, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                widget.text,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.onSurface,
                  fontFamily: 'monospace',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 18),
            Semantics(
              button: true,
              liveRegion: true,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _done ? _success : c.primary,
                  borderRadius: BorderRadius.circular(widget.radius),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: _copy,
                    child: SizedBox(
                      height: 48,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 18, 0),
                        child: Row(
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 320),
                              switchInCurve: _spring,
                              transitionBuilder: (
                                Widget child,
                                Animation<double> a,
                              ) => ScaleTransition(scale: a, child: child),
                              child: Icon(
                                _done
                                    ? Icons.check_rounded
                                    : Icons.copy_rounded,
                                key: ValueKey<bool>(_done),
                                size: 22,
                                color: ink,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _done ? 'Tersalin' : 'Salin',
                              style: TextStyle(
                                color: ink,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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

/// Text field whose focus line grows from the point that was tapped.
class FmsTextField extends StatefulWidget {
  const FmsTextField({
    super.key,
    required this.label,
    this.helper,
    this.controller,
    this.validator,
    this.keyboardType,
    this.onChanged,
    this.radius = 14,
  });

  final String label;
  final String? helper;
  final TextEditingController? controller;

  /// Returns an error message, or null when the value is fine.
  final String? Function(String value)? validator;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final double radius;

  @override
  State<FmsTextField> createState() => _FmsTextFieldState();
}

class _FmsTextFieldState extends State<FmsTextField>
    with SingleTickerProviderStateMixin {
  static const Color _success = Color(0xFF16794A);

  late final TextEditingController _text =
      widget.controller ?? TextEditingController();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  final FocusNode _focus = FocusNode();
  double _origin = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _focus.dispose();
    _shake.dispose();
    if (widget.controller == null) _text.dispose();
    super.dispose();
  }

  String? _check() {
    if (_text.text.isEmpty) return null;
    return widget.validator?.call(_text.text);
  }

  // Validate after leaving the field, not while the person is still typing.
  void _onFocus() {
    setState(() {
      if (_focus.hasFocus) return;
      _error = _check();
      if (_error != null) _shake.forward(from: 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool active = _focus.hasFocus || _error != null;
    final bool valid = _text.text.isNotEmpty && _check() == null;
    final String? note = _error ?? widget.helper;

    return AnimatedBuilder(
      animation: _shake,
      builder: (BuildContext context, Widget? child) {
        final double t = _shake.value;
        final double dx = math.sin(t * math.pi * 4) * 7 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(widget.radius),
            child: Listener(
              onPointerDown: (PointerDownEvent e) {
                final double width = context.size?.width ?? 1;
                _origin = (e.localPosition.dx / width).clamp(0.0, 1.0);
              },
              child: Stack(
                children: [
                  TextField(
                    cursorColor: c.onSurface,
                    controller: _text,
                    focusNode: _focus,
                    keyboardType: widget.keyboardType,
                    style: TextStyle(
                      color: c.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    onChanged: (String value) {
                      setState(() {
                        if (_check() == null) _error = null;
                      });
                      widget.onChanged?.call(value);
                    },
                    decoration: InputDecoration(
                      labelText: widget.label,
                      labelStyle: TextStyle(
                        color: c.onSurfaceVariant,
                        fontWeight: FontWeight.w400,
                      ),
                      filled: true,
                      fillColor: c.surfaceContainerHighest,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.fromLTRB(17, 10, 8, 10),
                      suffixIcon: AnimatedScale(
                        scale: valid ? 1 : 0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutBack,
                        child: const Icon(Icons.check_rounded, color: _success),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 3,
                    child: AnimatedFractionallySizedBox(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOut,
                      alignment: Alignment(_origin * 2 - 1, 0),
                      widthFactor: active ? 1 : 0,
                      heightFactor: 1,
                      child: ColoredBox(
                        color: _error == null ? c.onSurface : c.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (note != null)
            Semantics(
              liveRegion: _error != null,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(17, 6, 17, 0),
                child: Text(
                  note,
                  style: TextStyle(
                    fontSize: 14,
                    color: _error == null ? c.onSurfaceVariant : c.error,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Multi-line field that grows with its text and shows what is left in a ring.
class FmsTextArea extends StatefulWidget {
  const FmsTextArea({
    super.key,
    required this.label,
    this.hint,
    this.maxLength = 120,
    this.controller,
    this.onChanged,
    this.radius = 14,
  });

  final String label;
  final String? hint;
  final int maxLength;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final double radius;

  @override
  State<FmsTextArea> createState() => _FmsTextAreaState();
}

class _FmsTextAreaState extends State<FmsTextArea> {
  static const Color _warning = Color(0xFF9A5700);

  late final TextEditingController _text =
      widget.controller ?? TextEditingController();

  @override
  void dispose() {
    if (widget.controller == null) _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int left = widget.maxLength - _text.text.characters.length;
    final double used = (1 - left / widget.maxLength).clamp(0.0, 1.0);
    final Color ring = switch (used) {
      >= 1 => c.error,
      >= 0.8 => _warning,
      _ => c.onPrimaryContainer,
    };
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.radius),
      borderSide: BorderSide.none,
    );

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
        const SizedBox(height: 8),
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              alignment: Alignment.topCenter,
              child: Semantics(
                label: widget.label,
                child: TextField(
                  cursorColor: c.onSurface,
                  controller: _text,
                  minLines: 2,
                  maxLines: null,
                  maxLength: widget.maxLength,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: 16,
                    height: 1.5,
                  ),
                  onChanged: (String value) {
                    setState(() {});
                    widget.onChanged?.call(value);
                  },
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: TextStyle(color: c.onSurfaceVariant),
                    counterText: '',
                    filled: true,
                    fillColor: c.surfaceContainerHighest,
                    contentPadding: const EdgeInsets.fromLTRB(17, 14, 58, 14),
                    border: border,
                    focusedBorder: border.copyWith(
                      borderSide: BorderSide(color: c.onSurface, width: 2),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox.square(
                dimension: 34,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: used),
                      duration: const Duration(milliseconds: 200),
                      builder: (BuildContext context, double value, _) {
                        return CircularProgressIndicator(
                          value: value,
                          strokeWidth: 3.5,
                          color: ring,
                          backgroundColor: c.outlineVariant,
                        );
                      },
                    ),
                    Center(
                      child: Text(
                        '$left',
                        semanticsLabel: 'Sisa $left huruf',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: left == 0 ? c.error : c.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Password field with a reveal button and a four-step strength meter.
class FmsPasswordField extends StatefulWidget {
  const FmsPasswordField({
    super.key,
    required this.label,
    this.controller,
    this.onChanged,
    this.radius = 14,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final double radius;

  @override
  State<FmsPasswordField> createState() => _FmsPasswordFieldState();
}

class _FmsPasswordFieldState extends State<FmsPasswordField> {
  static const Color _success = Color(0xFF16794A);
  static const Color _warning = Color(0xFF9A5700);
  static const List<String> _levels = [
    'Minimal 8 karakter.',
    'Lemah. Tambah panjangnya.',
    'Sedang. Campur huruf dan angka.',
    'Kuat.',
    'Sangat kuat.',
  ];

  late final TextEditingController _text =
      widget.controller ?? TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    if (widget.controller == null) _text.dispose();
    super.dispose();
  }

  // A hint for people, not a security check: always validate on the server.
  int _score(String value) {
    if (value.isEmpty) return 0;
    if (value.length < 8) return 1;
    final int kinds = [
      RegExp('[a-z]'),
      RegExp('[A-Z]'),
      RegExp(r'\d'),
      RegExp(r'[^\w\s]'),
    ].where((RegExp rule) => rule.hasMatch(value)).length;
    return math.min(4, kinds + (value.length >= 14 ? 1 : 0));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int level = _score(_text.text);
    final Color color = switch (level) {
      1 => c.error,
      2 => _warning,
      _ => _success,
    };
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.radius),
      borderSide: BorderSide.none,
    );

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
        const SizedBox(height: 8),
        Semantics(
          label: widget.label,
          child: TextField(
            cursorColor: c.onSurface,
            controller: _text,
            obscureText: _hidden,
            autofillHints: const [AutofillHints.newPassword],
            style: TextStyle(
              color: c.onSurface,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
            onChanged: (String value) {
              setState(() {});
              widget.onChanged?.call(value);
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: c.surfaceContainerHighest,
              contentPadding: const EdgeInsets.all(17),
              border: border,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(color: c.onSurface, width: 2),
              ),
              suffixIcon: IconButton(
                tooltip: _hidden ? 'Tampilkan kata sandi' : 'Sembunyikan',
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    _hidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    key: ValueKey<bool>(_hidden),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (int i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: ColoredBox(
                    color: c.outlineVariant,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: i < level ? 1 : 0),
                      duration: Duration(milliseconds: 300 + i * 60),
                      curve: Curves.easeOutCubic,
                      builder:
                          (BuildContext context, double t, Widget? child) =>
                              Transform.scale(
                                alignment: Alignment.centerLeft,
                                scaleX: t,
                                child: child,
                              ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 7,
                        color: color,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(
            _levels[level],
            style: TextStyle(color: c.onSurfaceVariant, fontSize: 14),
          ),
        ),
      ],
    );
  }
}

enum _OtpPhase { typing, checking, ok, error }

/// One-time code field. One real input behind the cells keeps autofill working.
class FmsOtpField extends StatefulWidget {
  const FmsOtpField({
    super.key,
    required this.label,
    required this.onCompleted,
    this.length = 6,
    this.radius = 14,
  });

  final String label;

  /// Completes with true when the code is right.
  final Future<bool> Function(String code) onCompleted;
  final int length;
  final double radius;

  @override
  State<FmsOtpField> createState() => _FmsOtpFieldState();
}

class _FmsOtpFieldState extends State<FmsOtpField>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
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
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (mounted) setState(_text.clear);
  }

  Widget _cell(int i, ColorScheme c) {
    final String digit = i < _text.text.length ? _text.text[i] : '';
    final int cursor = math.min(_text.text.length, widget.length - 1);
    final (Color fill, Color ink) = switch (_phase) {
      _OtpPhase.ok => (_success, Colors.white),
      _OtpPhase.error => (c.error.withValues(alpha: 0.16), c.error),
      _ => (c.surfaceContainerHighest, c.onSurface),
    };

    return AnimatedContainer(
      duration: Duration(milliseconds: 250 + i * 45),
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(
          width: 3,
          color: _focus.hasFocus && i == cursor
              ? c.onSurface
              : Colors.transparent,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: _spring,
        transitionBuilder: (Widget child, Animation<double> a) =>
            ScaleTransition(scale: a, child: child),
        child: Text(
          digit,
          key: ValueKey<String>(digit),
          style: TextStyle(
            color: ink,
            fontSize: 26,
            fontWeight: FontWeight.w700,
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
            fontSize: 16,
            fontWeight: FontWeight.w700,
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
              fontSize: 14,
              color: _phase == _OtpPhase.error ? c.error : _success,
            ),
          ),
        ),
      ],
    );
  }
}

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

/// Switch row. The thumb stretches while pressed and lands with a check mark.
class FmsSwitch extends StatefulWidget {
  const FmsSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.caption,
    this.radius = 14,
  });

  final String label;
  final String? caption;
  final bool value;
  final ValueChanged<bool> onChanged;
  final double radius;

  @override
  State<FmsSwitch> createState() => _FmsSwitchState();
}

class _FmsSwitchState extends State<FmsSwitch> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  bool _down = false;

  void _press(bool down) => setState(() => _down = down);
  void _toggle() => widget.onChanged(!widget.value);

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String? caption = widget.caption;

    return MergeSemantics(
      child: Semantics(
        toggled: widget.value,
        onTap: _toggle,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _press(true),
          onTapUp: (_) => _press(false),
          onTapCancel: () => _press(false),
          onTap: _toggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (caption != null)
                        Text(
                          caption,
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 68,
                  height: 40,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: widget.value ? c.primary : c.outlineVariant,
                    borderRadius: BorderRadius.circular(
                      (widget.radius * 1.4).clamp(8.0, 20.0),
                    ),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 450),
                    curve: _spring,
                    alignment: widget.value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: _down ? 39 : 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          (widget.radius * 1.1).clamp(5.0, 15.0),
                        ),
                      ),
                      child: AnimatedScale(
                        scale: widget.value ? 1 : 0,
                        duration: const Duration(milliseconds: 260),
                        curve: _spring,
                        child: const Icon(
                          Icons.check_rounded,
                          size: 22,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Task list with drawn check marks, strike-through and a progress bar.
class FmsChecklist extends StatefulWidget {
  const FmsChecklist({
    super.key,
    required this.title,
    required this.items,
    this.initial = const {},
    this.onChanged,
    this.radius = 14,
  });

  final String title;
  final List<String> items;
  final Set<int> initial;
  final ValueChanged<Set<int>>? onChanged;
  final double radius;

  @override
  State<FmsChecklist> createState() => _FmsChecklistState();
}

class _FmsChecklistState extends State<FmsChecklist> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  late final Set<int> _done = {...widget.initial};

  void _toggle(int i) {
    setState(() {
      if (!_done.add(i)) _done.remove(i);
    });
    widget.onChanged?.call({..._done});
  }

  Widget _row(int i, ColorScheme c) {
    final bool on = _done.contains(i);

    return Semantics(
      checked: on,
      label: widget.items[i],
      excludeSemantics: true,
      onTap: () => _toggle(i),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _toggle(i),
        child: SizedBox(
          height: 46,
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: on ? c.primary : c.primary.withValues(alpha: 0),
                  borderRadius: BorderRadius.circular(
                    (widget.radius * 0.6).clamp(4.0, 14.0),
                  ),
                  border: Border.all(
                    color: on ? c.primary : c.outlineVariant,
                    width: 2.5,
                  ),
                ),
                child: AnimatedScale(
                  scale: on ? 1 : 0,
                  duration: const Duration(milliseconds: 320),
                  curve: _spring,
                  child: Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: c.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Flexible(
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 300),
                      style: TextStyle(
                        color: on ? c.onSurfaceVariant : c.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      child: Text(
                        widget.items[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedFractionallySizedBox(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOut,
                          alignment: Alignment.centerLeft,
                          widthFactor: on ? 1 : 0,
                          child: Container(
                            height: 2,
                            color: c.onSurfaceVariant,
                          ),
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
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int total = widget.items.length;
    final bool finished = _done.length == total;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.title,
                style: TextStyle(
                  color: c.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Semantics(
              liveRegion: true,
              child: Text(
                finished ? 'Selesai' : '${_done.length} dari $total',
                style: TextStyle(
                  color: c.onSurfaceVariant,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: ColoredBox(
            color: c.outlineVariant,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: total == 0 ? 0 : _done.length / total),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double t, Widget? child) =>
                  Transform.scale(
                    alignment: Alignment.centerLeft,
                    scaleX: t,
                    child: child,
                  ),
              child: Container(height: 8, color: c.primary),
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < total; i++) _row(i, c),
      ],
    );
  }
}

class FmsOption {
  const FmsOption(this.title, {this.caption, this.trailing});

  final String title;
  final String? caption;
  final String? trailing;
}

/// Single choice cards. One colored marker glides between them.
class FmsRadioCards extends StatelessWidget {
  const FmsRadioCards({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.radius = 14,
  });

  final List<FmsOption> options;
  final int selected;
  final ValueChanged<int> onChanged;
  final double radius;

  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _gap = 8;

  Widget _card(int i, double height, ColorScheme c) {
    final FmsOption option = options[i];
    final bool on = i == selected;
    final String? caption = option.caption;
    final String? trailing = option.trailing;
    final Color ink = on ? c.onPrimary : c.onSurface;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(i),
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: on ? Colors.transparent : c.outlineVariant,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (caption != null)
                      Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: on ? ink : c.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 12),
                Text(
                  trailing,
                  style: TextStyle(
                    color: ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double height = MediaQuery.textScalerOf(context).scale(66);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedPositioned(
          duration: const Duration(milliseconds: 450),
          curve: _spring,
          top: selected * (height + _gap),
          left: 0,
          right: 0,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.primary,
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(height: _gap),
              _card(i, height, c),
            ],
          ],
        ),
      ],
    );
  }
}

/// Slider with a value bubble that leans against the direction of travel.
class FmsSlider extends StatefulWidget {
  const FmsSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.unit = '',
    this.radius = 14,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final String unit;
  final double radius;

  @override
  State<FmsSlider> createState() => _FmsSliderState();
}

class _FmsSliderState extends State<FmsSlider> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _thumb = 34;

  Timer? _rest;
  double _tilt = 0;
  bool _down = false;

  @override
  void dispose() {
    _rest?.cancel();
    super.dispose();
  }

  void _moveTo(double dx, double width) {
    final double t = ((dx - _thumb / 2) / (width - _thumb)).clamp(0.0, 1.0);
    final double next = widget.min + (widget.max - widget.min) * t;
    final double range = widget.max - widget.min;
    setState(() {
      _tilt = ((widget.value - next) / range * 8).clamp(-1.0, 1.0) * 0.07;
    });
    _rest?.cancel();
    _rest = Timer(const Duration(milliseconds: 70), () {
      if (mounted) setState(() => _tilt = 0);
    });
    widget.onChanged(next);
  }

  double _nudged(int dir) {
    final double step = (widget.max - widget.min) / 20;
    return (widget.value + step * dir).clamp(widget.min, widget.max);
  }

  String _label(double value) => '${value.round()} ${widget.unit}'.trim();

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String text = _label(widget.value);
    final double t = ((widget.value - widget.min) / (widget.max - widget.min))
        .clamp(0.0, 1.0);

    return Semantics(
      slider: true,
      value: text,
      increasedValue: _label(_nudged(1)),
      decreasedValue: _label(_nudged(-1)),
      onIncrease: () => widget.onChanged(_nudged(1)),
      onDecrease: () => widget.onChanged(_nudged(-1)),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double width = box.maxWidth;
          final double center = _thumb / 2 + (width - _thumb) * t;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (DragStartDetails d) {
              setState(() => _down = true);
              _moveTo(d.localPosition.dx, width);
            },
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                _moveTo(d.localPosition.dx, width),
            onHorizontalDragEnd: (_) => setState(() => _down = false),
            onTapDown: (TapDownDetails d) => _moveTo(d.localPosition.dx, width),
            child: SizedBox(
              width: width,
              height: 96,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 66,
                    height: 14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.outlineVariant,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 66,
                    width: center,
                    height: 14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                  Positioned(
                    left: center - _thumb / 2,
                    top: 56,
                    child: AnimatedScale(
                      scale: _down ? 1.18 : 1,
                      duration: const Duration(milliseconds: 300),
                      curve: _spring,
                      child: Container(
                        width: _thumb,
                        height: _thumb,
                        decoration: BoxDecoration(
                          color: c.surface,
                          border: Border.all(color: c.primary, width: 5),
                          borderRadius: BorderRadius.circular(
                            (widget.radius * 1.2).clamp(7.0, 17.0),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: center,
                    top: 8,
                    child: FractionalTranslation(
                      translation: const Offset(-0.5, 0),
                      child: AnimatedRotation(
                        turns: _tilt,
                        alignment: const Alignment(0, 2),
                        duration: const Duration(milliseconds: 400),
                        curve: _spring,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: c.onSurface,
                            borderRadius: BorderRadius.circular(widget.radius),
                          ),
                          child: Text(
                            text,
                            style: TextStyle(
                              color: c.surface,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Quantity stepper with rolling digits. Hold a button to repeat.
class FmsStepper extends StatefulWidget {
  const FmsStepper({
    super.key,
    this.value = 0,
    this.min = 0,
    this.max = 99,
    this.onChanged,
    this.radius = 14,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int>? onChanged;
  final double radius;

  @override
  State<FmsStepper> createState() => _FmsStepperState();
}

class _FmsStepperState extends State<FmsStepper> {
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
          color: add ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(widget.radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _step(dir),
            child: SizedBox.square(
              dimension: 56,
              child: AnimatedOpacity(
                opacity: enabled ? 1 : 0.35,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  add ? Icons.add_rounded : Icons.remove_rounded,
                  size: 28,
                  color: add ? c.onPrimary : c.onSurface,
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
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: c.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(widget.radius + 6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _button(-1, c),
            SizedBox(
              width: 84,
              height: 56,
              child: ClipRect(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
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
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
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

/// Star rating. Stars pop one after another and the meaning is spelled out.
class FmsRating extends StatefulWidget {
  const FmsRating({
    super.key,
    required this.title,
    this.value = 0,
    this.onChanged,
  });

  final String title;
  final int value;
  final ValueChanged<int>? onChanged;

  @override
  State<FmsRating> createState() => _FmsRatingState();
}

class _FmsRatingState extends State<FmsRating>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const List<String> _words = [
    'Ketuk bintangnya',
    'Kecewa',
    'Kurang',
    'Cukup',
    'Puas',
    'Sangat puas',
  ];

  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
    value: 1,
  );
  late int _value = widget.value;

  void _pick(int value) {
    HapticFeedback.selectionClick();
    setState(() => _value = value);
    _pop.forward(from: 0);
    widget.onChanged?.call(value);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  Widget _star(int i, ColorScheme c) {
    final bool on = i <= _value;
    final double start = (i - 1) * 0.08;

    return Semantics(
      button: true,
      selected: i == _value,
      label: '$i bintang, ${_words[i].toLowerCase()}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _pick(i),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: AnimatedBuilder(
            animation: _pop,
            builder: (BuildContext context, Widget? child) {
              final double t = on
                  ? Interval(
                      start,
                      start + 0.6,
                      curve: _spring,
                    ).transform(_pop.value)
                  : 1;
              return Transform.rotate(
                angle: (1 - t) * -1.2,
                child: Transform.scale(scale: 0.2 + 0.8 * t, child: child),
              );
            },
            child: Icon(
              Icons.star_rounded,
              size: 48,
              color: on ? c.primary : c.outlineVariant,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.title,
          style: TextStyle(
            color: c.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [for (int i = 1; i <= 5; i++) _star(i, c)],
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Text(
            _words[_value],
            key: ValueKey<int>(_value),
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// Dropdown whose list unfolds over the field itself.
class FmsDropdown extends StatefulWidget {
  const FmsDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    this.radius = 14,
  });

  final String label;
  final List<String> items;
  final String value;
  final ValueChanged<String> onChanged;
  final double radius;

  @override
  State<FmsDropdown> createState() => _FmsDropdownState();
}

class _FmsDropdownState extends State<FmsDropdown>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _row = 46;

  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    reverseDuration: const Duration(milliseconds: 160),
  );

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  void _show() {
    _portal.show();
    _open.forward(from: 0);
  }

  Future<void> _hide() async {
    await _open.reverse();
    if (mounted) _portal.hide();
  }

  Widget _option(int i, ColorScheme c) {
    final String item = widget.items[i];
    final bool on = item == widget.value;
    final double start = (i * 0.07).clamp(0.0, 0.5);

    return AnimatedBuilder(
      animation: _open,
      builder: (BuildContext context, Widget? child) {
        final double t = Interval(
          start,
          start + 0.5,
          curve: Curves.easeOutCubic,
        ).transform(_open.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, -12 * (1 - t)),
            child: child,
          ),
        );
      },
      child: Semantics(
        selected: on,
        child: Material(
          color: on ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(widget.radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              widget.onChanged(item);
              _hide();
            },
            child: Container(
              height: _row,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                item,
                style: TextStyle(
                  color: on ? c.onPrimary : c.onSurface,
                  fontSize: 16,
                  fontWeight: on ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _menu(ColorScheme c) {
    return TapRegion(
      onTapOutside: (_) => _hide(),
      child: AnimatedBuilder(
        animation: _open,
        builder: (BuildContext context, Widget? child) => Transform(
          alignment: Alignment.topCenter,
          transform: Matrix4.diagonal3Values(
            1,
            0.4 + 0.6 * _spring.transform(_open.value),
            1,
          ),
          child: child,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(widget.radius + 6),
            border: Border.all(color: c.outlineVariant, width: 2),
            boxShadow: [
              BoxShadow(
                color: c.shadow.withValues(alpha: 0.16),
                blurRadius: 40,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < widget.items.length; i++) _option(i, c),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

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
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            return OverlayPortal(
              controller: _portal,
              overlayChildBuilder: (BuildContext context) => Positioned(
                width: box.maxWidth,
                child: CompositedTransformFollower(
                  link: _link,
                  showWhenUnlinked: false,
                  child: _menu(c),
                ),
              ),
              child: CompositedTransformTarget(
                link: _link,
                child: Semantics(
                  button: true,
                  label: widget.label,
                  child: Material(
                    color: c.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(widget.radius),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _show,
                      child: Container(
                        height: 56,
                        padding: const EdgeInsets.fromLTRB(17, 0, 14, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.value,
                                style: TextStyle(
                                  color: c.onSurface,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(Icons.expand_more_rounded, color: c.onSurface),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Multi-select filter chips that widen to make room for a check mark.
class FmsFilterChips extends StatelessWidget {
  const FmsFilterChips({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.radius = 14,
  });

  final List<String> items;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final double radius;

  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  void _toggle(String item) {
    final Set<String> next = {...selected};
    if (!next.add(item)) next.remove(item);
    onChanged(next);
  }

  Widget _chip(String item, ColorScheme c) {
    final bool on = selected.contains(item);
    final Color ink = on ? c.onPrimary : c.onSurface;
    final BorderRadius corner = BorderRadius.circular(
      (radius * 1.4).clamp(8.0, 22.0),
    );

    return Semantics(
      button: true,
      selected: on,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: on ? c.primary : c.primary.withValues(alpha: 0),
          borderRadius: corner,
          border: Border.all(
            color: on ? c.primary : c.outlineVariant,
            width: 2,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => _toggle(item),
            child: SizedBox(
              height: 40,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      child: on
                          ? Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: TweenAnimationBuilder<double>(
                                tween: Tween<double>(begin: 0, end: 1),
                                duration: const Duration(milliseconds: 380),
                                curve: _spring,
                                builder: (
                                  BuildContext context,
                                  double t,
                                  Widget? child,
                                ) => Transform.scale(scale: t, child: child),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: ink,
                                ),
                              ),
                            )
                          : const SizedBox(height: 20),
                    ),
                    Text(
                      item,
                      style: TextStyle(
                        color: ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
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

    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: [for (final String item in items) _chip(item, c)],
    );
  }
}

/// Search button that unfolds into a field and highlights the matches.
class FmsSearch extends StatefulWidget {
  const FmsSearch({
    super.key,
    required this.items,
    required this.onPicked,
    this.hint = 'Cari',
    this.radius = 14,
  });

  final List<String> items;
  final ValueChanged<String> onPicked;
  final String hint;
  final double radius;

  @override
  State<FmsSearch> createState() => _FmsSearchState();
}

class _FmsSearchState extends State<FmsSearch> {
  static const double _size = 60;

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _open = false;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _toggle(bool open) {
    setState(() => _open = open);
    if (open) {
      _focus.requestFocus();
    } else {
      _text.clear();
      _focus.unfocus();
    }
  }

  void _pick(String item) {
    setState(() => _text.text = item);
    _focus.unfocus();
    widget.onPicked(item);
  }

  Widget _result(String item, String query, int index, ColorScheme c) {
    final int at = item.toLowerCase().indexOf(query);
    final int end = at + query.length;

    return TweenAnimationBuilder<double>(
      key: ValueKey<String>(item),
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 220 + index * 50),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, Widget? child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, -10 * (1 - t)),
          child: child,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(widget.radius),
          onTap: () => _pick(item),
          child: Container(
            height: 44,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 17),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: item.substring(0, at)),
                  TextSpan(
                    text: item.substring(at, end),
                    style: TextStyle(
                      color: c.onPrimary,
                      backgroundColor: c.primary,
                    ),
                  ),
                  TextSpan(text: item.substring(end)),
                ],
              ),
              style: TextStyle(color: c.onSurface, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color ink = _open ? c.onSurface : c.onPrimary;
    final String query = _text.text.trim().toLowerCase();
    final List<String> hits = widget.items
        .where((String item) => item.toLowerCase().contains(query))
        .toList();

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutQuint,
            width: _open ? box.maxWidth : _size,
            height: _size,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: _open ? c.surfaceContainerHighest : c.primary,
              borderRadius: BorderRadius.circular(widget.radius * 1.2),
            ),
            child: Material(
              type: MaterialType.transparency,
              // Lay the row out at its final width while the box still grows.
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: _open ? box.maxWidth : _size,
                maxWidth: _open ? box.maxWidth : _size,
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: _size,
                      child: IconButton(
                        tooltip: 'Buka pencarian',
                        onPressed: () => _toggle(true),
                        icon: Icon(Icons.search_rounded, color: ink),
                      ),
                    ),
                    if (_open) ...[
                      Expanded(
                        child: TextField(
                          cursorColor: c.onSurface,
                          controller: _text,
                          focusNode: _focus,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(
                            color: ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            hintText: widget.hint,
                            hintStyle: TextStyle(color: c.onSurfaceVariant),
                            border: InputBorder.none,
                            filled: false,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup pencarian',
                        onPressed: () => _toggle(false),
                        icon: Icon(Icons.close_rounded, color: ink),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (_open) ...[
            const SizedBox(height: 8),
            for (final (int i, String item) in hits.indexed)
              _result(item, query, i, c),
            if (hits.isEmpty)
              Padding(
                padding: const EdgeInsets.all(17),
                child: Text(
                  'Tidak ada "${_text.text}". Coba kata lain.',
                  style: TextStyle(color: c.onSurfaceVariant, fontSize: 16),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Month calendar in Indonesian. Weeks start on Monday.
class FmsCalendar extends StatefulWidget {
  const FmsCalendar({
    super.key,
    this.selected,
    this.onChanged,
    this.radius = 14,
  });

  final DateTime? selected;
  final ValueChanged<DateTime>? onChanged;
  final double radius;

  @override
  State<FmsCalendar> createState() => _FmsCalendarState();
}

class _FmsCalendarState extends State<FmsCalendar> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const List<String> _days = [
    'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min', //
  ];
  static const List<String> _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _picked = DateUtils.dateOnly(widget.selected ?? _today);
  late DateTime _month = DateTime(_picked.year, _picked.month);
  int _dir = 1;

  void _move(int dir) {
    setState(() {
      _dir = dir;
      _month = DateTime(_month.year, _month.month + dir);
    });
  }

  void _pick(DateTime day) {
    setState(() => _picked = day);
    widget.onChanged?.call(day);
  }

  Widget _day(int number, ColorScheme c) {
    final DateTime date = DateTime(_month.year, _month.month, number);
    final bool on = date == _picked;

    return Semantics(
      button: true,
      selected: on,
      label: '$number ${_months[date.month - 1]} ${date.year}',
      excludeSemantics: true,
      onTap: () => _pick(date),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _pick(date),
        child: TweenAnimationBuilder<double>(
          key: ValueKey<bool>(on),
          tween: Tween<double>(begin: on ? 0.5 : 1, end: 1),
          duration: const Duration(milliseconds: 450),
          curve: _spring,
          builder: (BuildContext context, double t, Widget? child) =>
              Transform.scale(scale: t, child: child),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? c.primary : null,
              borderRadius: BorderRadius.circular(widget.radius),
              border: date == _today
                  ? Border.all(color: c.primary, width: 2)
                  : null,
            ),
            child: Text(
              '$number',
              style: TextStyle(
                color: on ? c.onPrimary : c.onSurface,
                fontSize: 15,
                fontWeight: on ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _grid(ColorScheme c) {
    final int count = DateUtils.getDaysInMonth(_month.year, _month.month);
    final int blanks = _month.weekday - 1;

    return GridView.count(
      key: ValueKey<DateTime>(_month),
      crossAxisCount: 7,
      childAspectRatio: 1.15,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (int i = 0; i < blanks; i++) const SizedBox.shrink(),
        for (int day = 1; day <= count; day++) _day(day, c),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Container(
      width: 344,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(widget.radius + 10),
        border: Border.all(color: c.outlineVariant, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Bulan sebelumnya',
                onPressed: () => _move(-1),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              Expanded(
                child: Text(
                  '${_months[_month.month - 1]} ${_month.year}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Bulan berikutnya',
                onPressed: () => _move(1),
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final String day in _days)
                Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.2),
                    style: TextStyle(color: c.onSurfaceVariant, fontSize: 13),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 240,
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 340),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (Widget child, Animation<double> a) {
                  final bool incoming = child.key == ValueKey<DateTime>(_month);
                  final double from = incoming ? _dir * 1.0 : _dir * -1.0;
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(from, 0),
                      end: Offset.zero,
                    ).animate(a),
                    child: child,
                  );
                },
                child: _grid(c),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FmsUploadItem {
  const FmsUploadItem({
    required this.name,
    required this.size,
    this.progress = 0,
    this.error,
  });

  final String name;
  final String size;

  /// From 0 to 1. The row turns green at 1.
  final double progress;
  final String? error;
}

/// Upload box plus one row per file. Bring your own file picker in [onPick].
class FmsUpload extends StatelessWidget {
  const FmsUpload({
    super.key,
    required this.files,
    required this.onPick,
    required this.onRemove,
    this.title = 'Pilih berkas',
    this.caption = 'PDF atau foto, maksimal 5 MB',
    this.radius = 14,
  });

  final List<FmsUploadItem> files;
  final VoidCallback onPick;
  final ValueChanged<int> onRemove;
  final String title;
  final String caption;
  final double radius;

  static const Color _success = Color(0xFF16794A);

  Widget _row(int i, ColorScheme c) {
    final FmsUploadItem file = files[i];
    final String? error = file.error;
    final bool done = file.progress >= 1;
    final Color bar = error != null
        ? c.error
        : done
        ? _success
        : c.primary;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: ColoredBox(
          color: c.primaryContainer,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 9, 6, 11),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            file.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.onSurface,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${file.size}, '
                            '${error ?? (done ? 'selesai' : 'mengunggah')}',
                            style: TextStyle(
                              fontSize: 13,
                              color: error == null
                                  ? c.onSurfaceVariant
                                  : c.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Hapus ${file.name}',
                      onPressed: () => onRemove(i),
                      icon: Icon(Icons.close_rounded, color: c.onSurface),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 4,
                child: AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 250),
                  alignment: Alignment.centerLeft,
                  widthFactor: error != null
                      ? 1
                      : file.progress.clamp(0.0, 1.0),
                  heightFactor: 1,
                  child: ColoredBox(color: bar),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          child: CustomPaint(
            painter: _DashedBorderPainter(color: c.outline, radius: radius + 4),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(radius + 4),
                onTap: onPick,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.upload_rounded,
                        size: 48,
                        color: c.onPrimaryContainer,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        caption,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        for (int i = 0; i < files.length; i++) _row(i, c),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final Path outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1.25),
          Radius.circular(radius),
        ),
      );
    for (final PathMetric metric in outline.computeMetrics()) {
      for (double at = 0; at < metric.length; at += 15) {
        canvas.drawPath(metric.extractPath(at, at + 8), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}

class FmsTab {
  const FmsTab(this.label, {required this.child, this.badge});

  final String label;
  final String? badge;
  final Widget child;
}

/// Tabs whose underline stretches toward the next tab.
class FmsTabs extends StatefulWidget {
  const FmsTabs({
    super.key,
    required this.tabs,
    this.initial = 0,
    this.onChanged,
    this.radius = 14,
  });

  final List<FmsTab> tabs;
  final int initial;
  final ValueChanged<int>? onChanged;
  final double radius;

  @override
  State<FmsTabs> createState() => _FmsTabsState();
}

class _FmsTabsState extends State<FmsTabs> {
  static const Duration _fast = Duration(milliseconds: 260);
  static const Duration _slow = Duration(milliseconds: 480);

  late int _index = widget.initial;
  bool _forward = true;

  void _select(int next) {
    if (next == _index) return;
    setState(() {
      _forward = next > _index;
      _index = next;
    });
    widget.onChanged?.call(next);
  }

  Widget _tab(int i, ColorScheme c) {
    final FmsTab tab = widget.tabs[i];
    final String? badge = tab.badge;
    final bool on = i == _index;

    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _select(i),
          child: SizedBox(
            height: 52,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      color: on ? c.onSurface : c.onSurfaceVariant,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    child: Text(
                      tab.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.primaryContainer,
                      borderRadius: BorderRadius.circular(
                        (widget.radius * 0.8).clamp(5.0, 11.0),
                      ),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        color: c.onPrimaryContainer,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _underline(double slot, ColorScheme c) {
    final double left = slot * _index;

    // Each edge has its own speed: the leading one runs ahead.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: left),
      duration: _forward ? _slow : _fast,
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double start, _) {
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: left + slot),
          duration: _forward ? _fast : _slow,
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double end, _) => Positioned(
            left: start,
            width: end - start,
            bottom: 0,
            height: 5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(5),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) => Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 2,
                child: ColoredBox(color: c.outlineVariant),
              ),
              Row(
                children: [
                  for (int i = 0; i < widget.tabs.length; i++) _tab(i, c),
                ],
              ),
              _underline(box.maxWidth / widget.tabs.length, c),
            ],
          ),
        ),
        const SizedBox(height: 18),
        // The page enters from the side the underline is heading to.
        TweenAnimationBuilder<double>(
          key: ValueKey<int>(_index),
          tween: Tween<double>(begin: 1, end: 0),
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double t, Widget? child) => Opacity(
            opacity: 1 - t,
            child: Transform.translate(
              offset: Offset((_forward ? 60 : -60) * t, 0),
              child: child,
            ),
          ),
          child: widget.tabs[_index].child,
        ),
      ],
    );
  }
}

class FmsNavItem {
  const FmsNavItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// Bottom navigation. The active item widens to show its label.
class FmsBottomNav extends StatelessWidget {
  const FmsBottomNav({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    this.radius = 14,
  });

  final List<FmsNavItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final double radius;

  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Duration _time = Duration(milliseconds: 420);

  Widget _item(int i, double width, ColorScheme c) {
    final FmsNavItem item = items[i];
    final bool on = i == index;
    final Color ink = on ? c.onPrimary : c.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: on,
      label: item.label,
      excludeSemantics: true,
      onTap: () => onChanged(i),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(i),
        child: AnimatedContainer(
          duration: _time,
          curve: Curves.easeOutQuint,
          width: width,
          height: 54,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: on ? c.primary : c.primary.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(radius * 1.4),
          ),
          child: OverflowBox(
            minWidth: 0,
            maxWidth: double.infinity,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  key: ValueKey<bool>(on),
                  tween: Tween<double>(begin: on ? 0 : 1, end: 1),
                  duration: _time,
                  curve: _spring,
                  builder: (BuildContext context, double t, Widget? child) =>
                      Transform.translate(
                        offset: Offset(0, 9 * (1 - t)),
                        child: Transform.scale(
                          scale: 0.6 + 0.4 * t,
                          child: child,
                        ),
                      ),
                  child: Icon(item.icon, size: 25, color: ink),
                ),
                AnimatedSize(
                  duration: _time,
                  curve: Curves.easeOutQuint,
                  child: on
                      ? Padding(
                          padding: const EdgeInsets.only(left: 9),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            style: TextStyle(
                              color: ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : const SizedBox(height: 25),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(radius * 1.4 + 8),
          border: Border.all(color: c.outlineVariant, width: 2),
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            // The active item takes 2.3 shares, every other item takes one.
            final double share = box.maxWidth / (items.length + 1.3);
            return Row(
              children: [
                for (int i = 0; i < items.length; i++)
                  _item(i, i == index ? share * 2.3 : share, c),
              ],
            );
          },
        ),
      ),
    );
  }
}

class FmsAccordionItem {
  const FmsAccordionItem(this.title, this.body);

  final String title;
  final String body;
}

/// Accordion that keeps one row open. The plus turns into a minus.
class FmsAccordion extends StatefulWidget {
  const FmsAccordion({
    super.key,
    required this.items,
    this.initial = 0,
    this.radius = 14,
  });

  final List<FmsAccordionItem> items;

  /// Row that starts open. Pass null to start with every row closed.
  final int? initial;
  final double radius;

  @override
  State<FmsAccordion> createState() => _FmsAccordionState();
}

class _FmsAccordionState extends State<FmsAccordion> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  late int? _open = widget.initial;

  Widget _sign(bool open, Color color) {
    return SizedBox.square(
      dimension: 18,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: open ? 1 : 0),
        duration: const Duration(milliseconds: 450),
        curve: _spring,
        builder: (BuildContext context, double t, _) => Stack(
          alignment: Alignment.center,
          children: [
            for (final double start in const [0.0, 0.5])
              Transform.rotate(
                angle: math.pi * (start + (1 - start) * t),
                child: Container(
                  width: 17,
                  height: 3,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(int i, ColorScheme c) {
    final FmsAccordionItem item = widget.items[i];
    final bool open = i == _open;

    return Padding(
      padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
      child: Material(
        color: c.primaryContainer,
        borderRadius: BorderRadius.circular(widget.radius),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: open,
              child: InkWell(
                onTap: () => setState(() => _open = open ? null : i),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(17, 15, 19, 15),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _sign(open, c.onPrimaryContainer),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 360),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: open
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(17, 0, 17, 17),
                      child: Text(
                        item.body,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [for (int i = 0; i < widget.items.length; i++) _row(i, c)],
    );
  }
}

/// Horizontal steps. The line fills before the next number turns active.
class FmsSteps extends StatelessWidget {
  const FmsSteps({
    super.key,
    required this.labels,
    required this.current,
    this.radius = 14,
  });

  final List<String> labels;
  final int current;
  final double radius;

  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  Widget _line(bool visible, bool filled, ColorScheme c) {
    if (!visible) return const Expanded(child: SizedBox.shrink());
    return Expanded(
      child: ColoredBox(
        color: c.outlineVariant,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: filled ? 1 : 0),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
          builder: (BuildContext context, double t, Widget? child) =>
              Transform.scale(
                alignment: Alignment.centerLeft,
                scaleX: t,
                child: child,
              ),
          child: Container(height: 4, color: c.primary),
        ),
      ),
    );
  }

  Widget _step(int i, ColorScheme c) {
    final bool finished = current >= labels.length - 1;
    final bool done = i < current || finished;
    final bool active = i == current && !done;

    return Expanded(
      child: Semantics(
        label: 'Langkah ${i + 1}, ${labels[i]}',
        selected: active,
        excludeSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _line(i > 0, i <= current, c),
                AnimatedScale(
                  scale: active ? 1.2 : 1,
                  duration: const Duration(milliseconds: 450),
                  curve: _spring,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: done ? c.primary : c.surface,
                      border: Border.all(
                        width: 3,
                        color: done || active ? c.primary : c.outlineVariant,
                      ),
                      borderRadius: BorderRadius.circular(
                        (radius * 1.2).clamp(6.0, 19.0),
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      transitionBuilder: (Widget child, Animation<double> a) =>
                          ScaleTransition(scale: a, child: child),
                      child: done
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<String>('check'),
                              size: 22,
                              color: c.onPrimary,
                            )
                          : Text(
                              '${i + 1}',
                              key: const ValueKey<String>('number'),
                              style: TextStyle(
                                color: active
                                    ? c.onSurface
                                    : c.onSurfaceVariant,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ),
                _line(i < labels.length - 1, i < current, c),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              labels[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: done || active ? c.onSurface : c.onSurfaceVariant,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Row(children: [for (int i = 0; i < labels.length; i++) _step(i, c)]);
  }
}

/// Page numbers in five fixed slots, so the bar never changes width.
class FmsPagination extends StatelessWidget {
  const FmsPagination({
    super.key,
    required this.total,
    required this.page,
    required this.onChanged,
    this.radius = 14,
  });

  final int total;
  final int page;
  final ValueChanged<int> onChanged;
  final double radius;

  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _slot = 46;

  /// Zero stands for the gap between numbers.
  List<int> get _slots {
    if (total <= 5) return [for (int i = 1; i <= total; i++) i];
    if (page < 4) return [1, 2, 3, 0, total];
    if (page > total - 3) return [1, 0, total - 2, total - 1, total];
    return [1, 0, page, 0, total];
  }

  Widget _arrow(int dir, ColorScheme c) {
    final int to = page + dir;
    final bool enabled = to >= 1 && to <= total;

    return SizedBox.square(
      dimension: _slot,
      child: IconButton(
        tooltip: dir < 0 ? 'Halaman sebelumnya' : 'Halaman berikutnya',
        onPressed: enabled ? () => onChanged(to) : null,
        color: c.onSurface,
        icon: Icon(
          dir < 0 ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
        ),
      ),
    );
  }

  Widget _number(int n, ColorScheme c) {
    if (n == 0) {
      return SizedBox.square(
        dimension: _slot,
        child: Center(
          child: Text(
            '…',
            style: TextStyle(color: c.onSurfaceVariant, fontSize: 16),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      selected: n == page,
      label: 'Halaman $n',
      excludeSemantics: true,
      onTap: () => onChanged(n),
      child: InkResponse(
        radius: 24,
        onTap: () => onChanged(n),
        child: SizedBox.square(
          dimension: _slot,
          child: Center(
            child: Text(
              '$n',
              style: TextStyle(
                color: n == page ? c.onPrimary : c.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w700,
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
    final List<int> slots = _slots;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _arrow(-1, c),
            Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 450),
                  curve: _spring,
                  left: slots.indexOf(page) * _slot,
                  top: 0,
                  width: _slot,
                  height: _slot,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(radius),
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [for (final int n in slots) _number(n, c)],
                ),
              ],
            ),
            _arrow(1, c),
          ],
        ),
      ),
    );
  }
}

class FmsSideItem {
  const FmsSideItem(this.icon, this.label, {this.badge});

  final IconData icon;
  final String label;
  final String? badge;
}

/// Side menu for tablets and desktop that shrinks to a column of icons.
class FmsSidebar extends StatefulWidget {
  const FmsSidebar({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    this.radius = 14,
  });

  final List<FmsSideItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final double radius;

  @override
  State<FmsSidebar> createState() => _FmsSidebarState();
}

class _FmsSidebarState extends State<FmsSidebar> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _row = 50;
  static const double _gap = 4;
  bool _small = false;

  Widget _item(int i, ColorScheme c) {
    final FmsSideItem item = widget.items[i];
    final bool on = i == widget.index;
    final String? badge = item.badge;
    final Color ink = on ? c.onPrimary : c.onSurfaceVariant;

    return Tooltip(
      message: _small ? item.label : '',
      child: Semantics(
        button: true,
        selected: on,
        label: item.label,
        excludeSemantics: true,
        onTap: () => widget.onChanged(i),
        child: InkWell(
          borderRadius: BorderRadius.circular(widget.radius),
          onTap: () => widget.onChanged(i),
          child: SizedBox(
            height: _row,
            child: Row(
              children: [
                const SizedBox(width: 13),
                Icon(item.icon, size: 25, color: ink),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: TextStyle(
                      color: ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    margin: const EdgeInsets.only(right: 13),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        color: c.onPrimaryContainer,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutQuint,
        width: _small ? 75 : 250,
        padding: const EdgeInsets.all(10),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(widget.radius + 10),
          border: Border.all(color: c.outlineVariant, width: 2),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                tooltip: _small ? 'Lebarkan menu' : 'Ciutkan menu',
                onPressed: () => setState(() => _small = !_small),
                icon: AnimatedRotation(
                  turns: _small ? 0.5 : 0,
                  duration: const Duration(milliseconds: 420),
                  curve: _spring,
                  child: Icon(Icons.arrow_back_rounded, color: c.onSurface),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: widget.items.length * (_row + _gap),
                child: ClipRect(
                  // Rows keep their full width: labels are cut, not squeezed.
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: 226,
                    maxWidth: 226,
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 420),
                          curve: _spring,
                          top: widget.index * (_row + _gap),
                          left: 0,
                          width: _small ? 51 : 226,
                          height: _row,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: c.primary,
                              borderRadius: BorderRadius.circular(
                                widget.radius,
                              ),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (int i = 0; i < widget.items.length; i++) ...[
                              _item(i, c),
                              const SizedBox(height: _gap),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Page with a large title that shrinks between the icons while scrolling.
class FmsCollapsingPage extends StatelessWidget {
  const FmsCollapsingPage({
    super.key,
    required this.title,
    required this.slivers,
    this.actions = const [],
    this.onBack,
    this.radius = 14,
  });

  final String title;
  final List<Widget> slivers;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _CollapsingHeader(
            title: title,
            actions: actions,
            onBack: onBack ?? () => Navigator.maybePop(context),
            radius: radius,
            top: MediaQuery.paddingOf(context).top,
          ),
        ),
        ...slivers,
      ],
    );
  }
}

class _CollapsingHeader extends SliverPersistentHeaderDelegate {
  const _CollapsingHeader({
    required this.title,
    required this.actions,
    required this.onBack,
    required this.radius,
    required this.top,
  });

  final String title;
  final List<Widget> actions;
  final VoidCallback onBack;
  final double radius;
  final double top;

  @override
  double get minExtent => 56 + top;

  @override
  double get maxExtent => 124 + top;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double t = (shrink / (maxExtent - minExtent)).clamp(0.0, 1.0);
    // Move sideways first, so the title never crosses the back arrow.
    final double side = (t * 1.8).clamp(0.0, 1.0);

    return Material(
      color: c.primary,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(radius * 1.5 * (1 - t)),
      ),
      child: IconTheme(
        data: IconThemeData(color: c.onPrimary),
        child: Stack(
          children: [
            Positioned(
              left: 4,
              top: top + 4,
              child: IconButton(
                tooltip: 'Kembali',
                onPressed: onBack,
                icon: Icon(Icons.arrow_back_rounded, color: c.onPrimary),
              ),
            ),
            Positioned(
              right: 4,
              top: top + 4,
              child: Row(children: actions),
            ),
            Positioned(
              left: 20 + 40 * side,
              top: top + 62 - 56 * t,
              height: 44,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: c.onPrimary,
                    fontSize: 36 - 17 * t,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1 + 0.7 * t,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_CollapsingHeader old) =>
      old.title != title ||
      old.actions != actions ||
      old.radius != radius ||
      old.top != top;
}

/// Stacked toasts with an optional undo action. Call [FmsToast.show].
class FmsToast {
  const FmsToast._({
    required this.id,
    required this.message,
    required this.danger,
    required this.life,
    this.actionLabel,
    this.onAction,
  });

  final int id;
  final String message;
  final bool danger;
  final Duration life;
  final String? actionLabel;
  final VoidCallback? onAction;

  static final ValueNotifier<List<FmsToast>> _queue =
      ValueNotifier<List<FmsToast>>(const []);
  static OverlayEntry? _entry;
  static int _next = 0;

  static void show(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    bool danger = false,
    Duration life = const Duration(seconds: 5),
  }) {
    if (_entry == null) {
      _entry = OverlayEntry(builder: (_) => const _ToastStack());
      Overlay.of(context, rootOverlay: true).insert(_entry!);
    }
    _queue.value = [
      ..._queue.value,
      FmsToast._(
        id: _next++,
        message: message,
        danger: danger,
        life: life,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    ];
  }

  static void _remove(int id) {
    _queue.value = [
      for (final FmsToast toast in _queue.value)
        if (toast.id != id) toast,
    ];
    if (_queue.value.isNotEmpty) return;
    _entry?.remove();
    _entry = null;
  }
}

class _ToastStack extends StatelessWidget {
  const _ToastStack();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 18 + MediaQuery.paddingOf(context).bottom,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: ValueListenableBuilder<List<FmsToast>>(
            valueListenable: FmsToast._queue,
            builder: (BuildContext context, List<FmsToast> all, _) => Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                for (final (int i, FmsToast toast) in all.indexed)
                  _ToastCard(
                    key: ValueKey<int>(toast.id),
                    toast: toast,
                    depth: all.length - 1 - i,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastCard extends StatefulWidget {
  const _ToastCard({super.key, required this.toast, required this.depth});

  final FmsToast toast;

  /// Zero for the newest toast, one for the toast behind it, and so on.
  final int depth;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Color _success = Color(0xFF16794A);

  late final AnimationController _life =
      AnimationController(vsync: this, duration: widget.toast.life)
        ..addStatusListener((AnimationStatus status) {
          if (status == AnimationStatus.completed) _close();
        });
  bool _entered = false;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _life.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _entered = true);
    });
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  void _close() {
    if (_leaving) return;
    setState(() => _leaving = true);
    Timer(
      const Duration(milliseconds: 220),
      () => FmsToast._remove(widget.toast.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsToast toast = widget.toast;
    final String? action = toast.actionLabel;
    final Color mark = toast.danger ? c.error : _success;

    return AnimatedSlide(
      offset: Offset(0, _entered ? widget.depth * -0.22 : 1.6),
      duration: const Duration(milliseconds: 450),
      curve: _spring,
      child: AnimatedScale(
        scale: 1 - widget.depth.clamp(0, 3) * 0.06,
        duration: const Duration(milliseconds: 450),
        curve: _spring,
        child: AnimatedOpacity(
          opacity: _leaving || widget.depth > 2 ? 0 : 1,
          duration: const Duration(milliseconds: 220),
          child: Dismissible(
            key: ValueKey<int>(toast.id),
            onDismissed: (_) => FmsToast._remove(toast.id),
            child: Material(
              color: c.onSurface,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: Semantics(
                liveRegion: true,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                      child: Row(
                        children: [
                          CircleAvatar(radius: 6, backgroundColor: mark),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                toast.message,
                                style: TextStyle(
                                  color: c.surface,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          if (action != null)
                            TextButton(
                              onPressed: () {
                                toast.onAction?.call();
                                _close();
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: c.primary,
                              ),
                              child: Text(
                                action,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // The shrinking line is the timer.
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 4,
                      child: AnimatedBuilder(
                        animation: _life,
                        builder: (BuildContext context, Widget? child) =>
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: 1 - _life.value,
                              child: child,
                            ),
                        child: ColoredBox(color: mark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Confirmation dialog that grows out of the widget that opened it.
/// Completes with true only when the main button is pressed.
Future<bool> showFmsDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batal',
  bool danger = false,
  double radius = 14,
}) async {
  // Turn the opener's center into an alignment on the screen.
  final RenderBox? box = context.findRenderObject() as RenderBox?;
  final Size screen = MediaQuery.sizeOf(context);
  Alignment origin = Alignment.center;
  if (box != null && box.hasSize) {
    final Offset at = box.localToGlobal(box.size.center(Offset.zero));
    origin = Alignment(
      at.dx / screen.width * 2 - 1,
      at.dy / screen.height * 2 - 1,
    );
  }

  final bool? answer = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: cancelLabel,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 420),
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> a,
          Animation<double> _,
          Widget child,
        ) {
          const Curve spring = Cubic(0.34, 1.55, 0.64, 1);
          final double t = a.status == AnimationStatus.reverse
              ? a.value
              : spring.transform(a.value);
          return Opacity(
            opacity: (a.value * 3).clamp(0.0, 1.0),
            child: Transform.scale(
              alignment: origin,
              scale: 0.3 + 0.7 * t,
              child: child,
            ),
          );
        },
    pageBuilder:
        (
          BuildContext context,
          Animation<double> enter,
          Animation<double> exit,
        ) {
          final ColorScheme c = Theme.of(context).colorScheme;
          final RoundedRectangleBorder shape = RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          );

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 390),
                child: Material(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(radius * 1.6),
                  child: Padding(
                    padding: const EdgeInsets.all(26),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: TextStyle(
                              color: c.onSurface,
                              fontSize: 24,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          message,
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.end,
                            children: [
                              OutlinedButton(
                                onPressed: () => Navigator.pop(context, false),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(64, 48),
                                  foregroundColor: c.onSurface,
                                  side: BorderSide(
                                    color: c.outlineVariant,
                                    width: 2,
                                  ),
                                  shape: shape,
                                ),
                                child: Text(cancelLabel),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(64, 48),
                                  backgroundColor: danger ? c.error : c.primary,
                                  foregroundColor: danger
                                      ? c.onError
                                      : c.onPrimary,
                                  shape: shape,
                                ),
                                child: Text(confirmLabel),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
  );
  return answer ?? false;
}

class FmsSheetAction {
  const FmsSheetAction(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// Action sheet from the bottom. Drag it down or tap outside to close.
/// Completes with the index of the picked action, or null.
Future<int?> showFmsSheet(
  BuildContext context, {
  required String title,
  required List<FmsSheetAction> actions,
  double radius = 14,
}) {
  return showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 460),
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(radius * 1.8)),
    ),
    builder: (BuildContext context) {
      final ColorScheme c = Theme.of(context).colorScheme;

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Text(
                  title,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              for (final (int i, FmsSheetAction action) in actions.indexed)
                _SheetRow(
                  action: action,
                  index: i,
                  radius: radius,
                  onTap: () => Navigator.pop(context, i),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.action,
    required this.index,
    required this.radius,
    required this.onTap,
  });

  final FmsSheetAction action;
  final int index;
  final double radius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    // Rows arrive one after another while the sheet slides up.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, Widget? child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 26 * (1 - t)),
          child: child,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(action.icon, size: 25, color: c.onSurface),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  action.label,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum FmsAlertTone { success, warning, danger }

/// Message inside the page. It folds away when dismissed.
class FmsAlert extends StatefulWidget {
  const FmsAlert({
    super.key,
    required this.title,
    required this.message,
    this.tone = FmsAlertTone.success,
    this.onDismissed,
    this.radius = 14,
  });

  final String title;
  final String message;
  final FmsAlertTone tone;
  final VoidCallback? onDismissed;
  final double radius;

  @override
  State<FmsAlert> createState() => _FmsAlertState();
}

class _FmsAlertState extends State<FmsAlert>
    with SingleTickerProviderStateMixin {
  late final AnimationController _show = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );
  late final Animation<double> _size = CurvedAnimation(
    parent: _show,
    curve: Curves.easeOutCubic,
  );

  Future<void> _dismiss() async {
    await _show.reverse();
    widget.onDismissed?.call();
  }

  @override
  void dispose() {
    _show.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool dark = c.brightness == Brightness.dark;
    final (Color tone, IconData icon) = switch (widget.tone) {
      FmsAlertTone.success => (
        dark ? const Color(0xFF5FD697) : const Color(0xFF16794A),
        Icons.check_rounded,
      ),
      FmsAlertTone.warning => (
        dark ? const Color(0xFFFFC65C) : const Color(0xFF9A5700),
        Icons.warning_amber_rounded,
      ),
      FmsAlertTone.danger => (c.error, Icons.info_outline_rounded),
    };

    return SizeTransition(
      sizeFactor: _size,
      child: FadeTransition(
        opacity: _show,
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
            decoration: BoxDecoration(
              color: Color.alphaBlend(tone.withValues(alpha: 0.13), c.surface),
              borderRadius: BorderRadius.circular(widget.radius),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: tone,
                    borderRadius: BorderRadius.circular(
                      widget.radius.clamp(6.0, 19.0),
                    ),
                  ),
                  child: Icon(icon, size: 22, color: c.surface),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        widget.message,
                        style: TextStyle(color: c.onSurface, fontSize: 15),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup pesan',
                  onPressed: _dismiss,
                  icon: Icon(Icons.close_rounded, color: c.onSurface),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Progress ring. The percentage turns into a check mark at 100%.
class FmsProgressRing extends StatelessWidget {
  const FmsProgressRing({super.key, required this.value, this.size = 132});

  /// From 0 to 1.
  final double value;
  final double size;

  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Color _success = Color(0xFF16794A);

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double progress = value.clamp(0.0, 1.0);
    final bool done = progress >= 1;
    final String text = '${(progress * 100).round()}%';

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        label: 'Progres',
        value: text,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _RingPainter(
              progress: progress,
              track: c.outlineVariant,
              color: done ? _success : c.primary,
              width: size * 0.11,
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: _spring,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (Widget child, Animation<double> a) =>
                    ScaleTransition(scale: a, child: child),
                child: done
                    ? Icon(
                        Icons.check_rounded,
                        key: const ValueKey<bool>(true),
                        size: size * 0.52,
                        color: _success,
                      )
                    : Text(
                        text,
                        key: const ValueKey<bool>(false),
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: size * 0.21,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.color,
    required this.width,
  });

  final double progress;
  final Color track;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(width / 2);
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

/// Placeholder bar. Use it inside [FmsSkeleton].
class FmsBone extends StatelessWidget {
  const FmsBone({super.key, this.width, required this.height, this.corner = 7});

  final double? width;
  final double height;
  final double corner;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(corner),
      ),
    );
  }
}

/// Sweeps one light across every bone in [child] while [loading] is true.
class FmsSkeleton extends StatefulWidget {
  const FmsSkeleton({super.key, required this.loading, required this.child});

  final bool loading;
  final Widget child;

  @override
  State<FmsSkeleton> createState() => _FmsSkeletonState();
}

class _FmsSkeletonState extends State<FmsSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.loading) return widget.child;
    final ColorScheme c = Theme.of(context).colorScheme;

    return Semantics(
      label: 'Memuat',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _sweep,
        builder: (BuildContext context, Widget? child) => ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (Rect bounds) => LinearGradient(
            begin: const Alignment(-1, -0.3),
            end: const Alignment(1, 0.3),
            colors: [
              c.outlineVariant,
              c.surfaceContainerHighest,
              c.outlineVariant,
            ],
            stops: const [0.35, 0.5, 0.65],
            transform: _Slide(_sweep.value * 3 - 1.5),
          ).createShader(bounds),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

class _Slide extends GradientTransform {
  const _Slide(this.shift);

  final double shift;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * shift, 0, 0);
}

/// Twenty-five dots that spell F, M, S in a loop.
class FmsDotLoader extends StatefulWidget {
  const FmsDotLoader({super.key, this.size = 96, this.color});

  final double size;
  final Color? color;

  @override
  State<FmsDotLoader> createState() => _FmsDotLoaderState();
}

class _FmsDotLoaderState extends State<FmsDotLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3300),
  )..repeat();

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat',
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _DotPainter(
            loop: _loop,
            color: widget.color ?? Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter({required this.loop, required this.color}) : super(repaint: loop);

  final Animation<double> loop;
  final Color color;

  static const List<String> _letters = [
    '1111110000111101000010000',
    '1000111011101011000110001',
    '0111110000011100000111110',
  ];

  double _scale(int letter, int dot) =>
      _letters[letter % 3][dot] == '1' ? 1 : 0.28;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    final double cell = size.width / 5;
    for (int i = 0; i < 25; i++) {
      final int column = i % 5;
      final int row = i ~/ 5;
      // Dots switch in a diagonal wave, so each one runs slightly late.
      final double t = (loop.value - (column + row) * 0.007) % 1 * 3;
      final int letter = t.floor();
      final double move = Curves.easeInOutCubic.transform(
        ((t - letter - 0.6) / 0.4).clamp(0.0, 1.0),
      );
      final double from = _scale(letter, i);
      final double to = _scale(letter + 1, i);
      canvas.drawCircle(
        Offset((column + 0.5) * cell, (row + 0.5) * cell),
        cell * 0.4 * (from + (to - from) * move),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) => old.color != color;
}

/// Four bars that rise one after another.
class FmsBarLoader extends StatefulWidget {
  const FmsBarLoader({super.key, this.height = 62, this.color});

  final double height;
  final Color? color;

  @override
  State<FmsBarLoader> createState() => _FmsBarLoaderState();
}

class _FmsBarLoaderState extends State<FmsBarLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  double _rise(int i) {
    final double t = (_loop.value - i * 0.12) % 1;
    if (t < 0.4) return Curves.easeInOut.transform(t / 0.4);
    if (t < 0.8) return 1 - Curves.easeInOut.transform((t - 0.4) / 0.4);
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final Color color = widget.color ?? Theme.of(context).colorScheme.primary;

    return Semantics(
      label: 'Memuat',
      child: SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _loop,
          builder: (BuildContext context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < 4; i++)
                Container(
                  width: 12,
                  height: widget.height * (0.25 + 0.75 * _rise(i)),
                  margin: EdgeInsets.only(left: i == 0 ? 0 : 7),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class FmsTipItem {
  const FmsTipItem(this.icon, this.label, this.onPressed);

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// Icon bar with one shared tooltip that glides between the buttons.
class FmsTipBar extends StatefulWidget {
  const FmsTipBar({super.key, required this.items, this.radius = 14});

  final List<FmsTipItem> items;
  final double radius;

  @override
  State<FmsTipBar> createState() => _FmsTipBarState();
}

class _FmsTipBarState extends State<FmsTipBar> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _cell = 54;

  Timer? _timer;
  int _index = 0;
  bool _visible = false;

  void _show(int i) {
    _timer?.cancel();
    setState(() {
      _index = i;
      _visible = true;
    });
  }

  void _hide([int delay = 90]) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: delay), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _button(int i, ColorScheme c) {
    final FmsTipItem item = widget.items[i];
    final bool on = _visible && i == _index;

    return MouseRegion(
      onEnter: (_) => _show(i),
      onExit: (_) => _hide(),
      child: Semantics(
        button: true,
        label: item.label,
        child: InkWell(
          borderRadius: BorderRadius.circular(widget.radius),
          onTap: item.onPressed,
          // On touch screens a long press shows the name for a moment.
          onLongPress: () {
            _show(i);
            _hide(1600);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: _cell,
            height: _cell,
            decoration: BoxDecoration(
              color: on
                  ? c.primaryContainer
                  : c.primaryContainer.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(widget.radius),
            ),
            child: Icon(
              item.icon,
              size: 25,
              color: on ? c.onPrimaryContainer : c.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(widget.radius + 6),
            side: BorderSide(color: c.outlineVariant, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < widget.items.length; i++) _button(i, c),
              ],
            ),
          ),
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 420),
          curve: _spring,
          left: 8 + _cell * (_index + 0.5),
          top: -52,
          child: FractionalTranslation(
            translation: const Offset(-0.5, 0),
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: AnimatedOpacity(
                  opacity: _visible ? 1 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: AnimatedScale(
                    scale: _visible ? 1 : 0.8,
                    alignment: Alignment.bottomCenter,
                    duration: const Duration(milliseconds: 300),
                    curve: _spring,
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: c.onSurface,
                        borderRadius: BorderRadius.circular(widget.radius),
                      ),
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            widget.items[_index].label,
                            maxLines: 1,
                            style: TextStyle(
                              color: c.surface,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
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

/// Notification bell. It rings every time [count] goes up.
class FmsBell extends StatefulWidget {
  const FmsBell({
    super.key,
    required this.count,
    required this.onPressed,
    this.radius = 14,
  });

  final int count;
  final VoidCallback onPressed;
  final double radius;

  @override
  State<FmsBell> createState() => _FmsBellState();
}

class _FmsBellState extends State<FmsBell> with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
    value: 1,
  );

  @override
  void didUpdateWidget(FmsBell old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count) _ring.forward(from: 0);
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int count = widget.count;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        button: true,
        liveRegion: true,
        label: count == 0
            ? 'Notifikasi, semua sudah dibaca'
            : 'Notifikasi, $count belum dibaca',
        excludeSemantics: true,
        onTap: widget.onPressed,
        child: SizedBox.square(
          dimension: 104,
          child: Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(widget.radius * 2),
              side: BorderSide(color: c.outlineVariant, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onPressed,
              child: Stack(
                children: [
                  Center(
                    child: SizedBox.square(
                      dimension: 60,
                      child: CustomPaint(
                        painter: _BellPainter(
                          ring: _ring,
                          fill: c.primary,
                          ink: c.onSurface,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 10,
                    child: AnimatedScale(
                      scale: count == 0 ? 0 : 1,
                      duration: const Duration(milliseconds: 350),
                      curve: _spring,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 32),
                        height: 32,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: c.error,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: c.surface, width: 3),
                        ),
                        child: Text(
                          count > 99 ? '99+' : '$count',
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            color: c.onError,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BellPainter extends CustomPainter {
  _BellPainter({required this.ring, required this.fill, required this.ink})
    : super(repaint: ring);

  final Animation<double> ring;
  final Color fill;
  final Color ink;

  /// A swing that loses height over time.
  double _angle(double t) => math.sin(t * math.pi * 6) * 0.3 * (1 - t);

  void _swing(Canvas canvas, double angle, VoidCallback draw) {
    canvas
      ..save()
      ..translate(24, 6)
      ..rotate(angle)
      ..translate(-24, -6);
    draw();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    final double t = ring.value;
    final Paint line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    final Path body = Path()
      ..moveTo(12, 19)
      ..arcToPoint(const Offset(36, 19), radius: const Radius.circular(12))
      ..lineTo(36, 29)
      ..lineTo(40, 35)
      ..lineTo(8, 35)
      ..lineTo(12, 29)
      ..close();

    // The clapper follows a moment later than the bell.
    _swing(canvas, _angle(math.max(0, t - 0.06)) * 1.4, () {
      canvas.drawArc(
        const Rect.fromLTRB(19, 33, 29, 43),
        0,
        math.pi,
        true,
        Paint()..color = ink,
      );
    });
    _swing(canvas, _angle(t), () {
      canvas
        ..drawPath(body, Paint()..color = fill)
        ..drawPath(body, line);
    });
  }

  @override
  bool shouldRepaint(_BellPainter old) => old.fill != fill || old.ink != ink;
}

/// Pull to refresh. The list slides down and uncovers a turning arrow.
class FmsPullRefresh extends StatefulWidget {
  const FmsPullRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.radius = 14,
  });

  final Future<void> Function() onRefresh;

  /// A vertical scroll view, for example a ListView.
  final Widget child;
  final double radius;

  @override
  State<FmsPullRefresh> createState() => _FmsPullRefreshState();
}

class _FmsPullRefreshState extends State<FmsPullRefresh>
    with TickerProviderStateMixin {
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
      borderRadius: BorderRadius.circular(widget.radius + 6),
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
                borderRadius: BorderRadius.circular(widget.radius + 6),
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

/// Empty state with a box that opens once when it appears.
class FmsEmptyState extends StatefulWidget {
  const FmsEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.radius = 14,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double radius;

  @override
  State<FmsEmptyState> createState() => _FmsEmptyStateState();
}

class _FmsEmptyStateState extends State<FmsEmptyState>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final Animation<double> _lid = CurvedAnimation(
    parent: _open,
    curve: _spring,
  );

  @override
  void initState() {
    super.initState();
    _open.forward();
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String? action = widget.actionLabel;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => _open.forward(from: 0),
          child: CustomPaint(
            size: const Size(180, 126),
            painter: _BoxPainter(open: _lid, scheme: c),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: c.onSurface,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.message,
          textAlign: TextAlign.center,
          style: TextStyle(color: c.onSurfaceVariant, fontSize: 15),
        ),
        if (action != null) ...[
          const SizedBox(height: 16),
          FilledButton(
            onPressed: widget.onAction,
            style: FilledButton.styleFrom(
              minimumSize: const Size(64, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(widget.radius),
              ),
            ),
            child: Text(action),
          ),
        ],
      ],
    );
  }
}

class _BoxPainter extends CustomPainter {
  _BoxPainter({required this.open, required this.scheme})
    : super(repaint: open);

  final Animation<double> open;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200);
    final double t = open.value;
    final Paint line = Paint()
      ..color = scheme.onSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;

    void shape(List<Offset> points, Color color, {double turn = 0}) {
      final Path path = Path()..addPolygon(points, true);
      canvas
        ..save()
        ..translate(points.first.dx, points.first.dy)
        ..rotate(turn)
        ..translate(-points.first.dx, -points.first.dy)
        ..drawPath(path, Paint()..color = color)
        ..drawPath(path, line)
        ..restore();
    }

    canvas.drawOval(
      const Rect.fromLTRB(34, 121, 166, 135),
      Paint()..color = scheme.outlineVariant,
    );
    shape(const [
      Offset(48, 72),
      Offset(152, 72),
      Offset(140, 58),
      Offset(60, 58),
    ], scheme.onSurface);

    // The sheet rises out of the box and leans a little.
    canvas
      ..save()
      ..translate(100, 60 + 38 - 48 * t)
      ..rotate(-0.07 * t);
    final RRect sheet = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 52, height: 52),
      const Radius.circular(5),
    );
    canvas
      ..drawRRect(sheet, Paint()..color = scheme.surface)
      ..drawRRect(sheet, line);
    final Paint text = Paint()
      ..color = scheme.outlineVariant
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(-16, -12 + i * 12),
        Offset(i == 2 ? 4 : 16, -12 + i * 12),
        text,
      );
    }
    canvas.restore();

    shape(const [
      Offset(44, 72),
      Offset(156, 72),
      Offset(148, 126),
      Offset(52, 126),
    ], scheme.primary);
    final double lid = math.pi / 180 * 24 * t;
    shape(
      const [Offset(44, 72), Offset(100, 72), Offset(86, 92), Offset(32, 92)],
      scheme.primaryContainer,
      turn: lid,
    );
    shape(
      const [
        Offset(156, 72),
        Offset(100, 72),
        Offset(114, 92),
        Offset(168, 92),
      ],
      scheme.primaryContainer,
      turn: -lid,
    );
  }

  @override
  bool shouldRepaint(_BoxPainter old) => old.scheme != scheme;
}

/// Product card that tilts toward the pointer and counts what was added.
class FmsProductCard extends StatefulWidget {
  const FmsProductCard({
    super.key,
    required this.title,
    required this.price,
    this.art,
    this.onAdd,
    this.width = 260,
    this.radius = 14,
  });

  final String title;
  final String price;

  /// Picture at the top. Defaults to a simple cup.
  final Widget? art;
  final ValueChanged<int>? onAdd;
  final double width;
  final double radius;

  @override
  State<FmsProductCard> createState() => _FmsProductCardState();
}

class _FmsProductCardState extends State<FmsProductCard> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  Offset _tilt = Offset.zero;
  bool _live = false;
  int _count = 0;

  void _lean(Offset local, Size size) {
    setState(() {
      _live = true;
      _tilt = Offset(
        (local.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
        (local.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
      );
    });
  }

  void _rest() {
    setState(() {
      _live = false;
      _tilt = Offset.zero;
    });
  }

  void _add() {
    HapticFeedback.lightImpact();
    setState(() => _count++);
    widget.onAdd?.call(_count);
  }

  Widget _button(ColorScheme c) {
    return Semantics(
      button: true,
      label: _count == 0
          ? 'Tambah ${widget.title}'
          : 'Tambah ${widget.title}, sudah $_count',
      excludeSemantics: true,
      onTap: _add,
      child: Material(
        color: c.primary,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(widget.radius * 1.4),
          side: BorderSide(color: c.surface, width: 4),
        ),
        child: InkWell(
          onTap: _add,
          child: SizedBox.square(
            dimension: 56,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: _spring,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (Widget child, Animation<double> a) =>
                    ScaleTransition(scale: a, child: child),
                child: _count == 0
                    ? Icon(Icons.add_rounded, size: 28, color: c.onPrimary)
                    : Text(
                        '$_count',
                        key: ValueKey<int>(_count),
                        style: TextStyle(
                          color: c.onPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _picture(ColorScheme c) {
    final Widget? art = widget.art;
    if (art != null) return art;

    // Two layers move by different amounts, which reads as depth.
    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.translate(
          offset: Offset(56 - _tilt.dx * 10, -12 - _tilt.dy * 8),
          child: CircleAvatar(radius: 42, backgroundColor: c.primary),
        ),
        Transform.translate(
          offset: Offset(_tilt.dx * 12, _tilt.dy * 8),
          child: Icon(Icons.coffee_rounded, size: 100, color: c.onSurface),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    const double artHeight = 162;
    final Size size = Size(widget.width, artHeight + 78);

    return MouseRegion(
      onHover: (e) => _lean(e.localPosition, size),
      onExit: (_) => _rest(),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(end: _tilt),
        duration: Duration(milliseconds: _live ? 90 : 450),
        curve: _live ? Curves.linear : _spring,
        builder: (BuildContext context, Offset t, Widget? child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..rotateX(t.dy * -0.12)
            ..rotateY(t.dx * 0.16),
          child: child,
        ),
        child: SizedBox(
          width: size.width,
          child: Stack(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(widget.radius * 1.5),
                  border: Border.all(color: c.outlineVariant, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(widget.radius * 1.5),
                      ),
                      child: ColoredBox(
                        color: c.primaryContainer,
                        child: SizedBox(height: artHeight, child: _picture(c)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.onSurface,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            widget.price,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(right: 14, top: artHeight - 28, child: _button(c)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Overlapping initials that spread out when the last one is tapped.
class FmsAvatarGroup extends StatefulWidget {
  const FmsAvatarGroup({
    super.key,
    required this.names,
    this.visible = 4,
    this.size = 60,
    this.radius = 14,
  });

  final List<String> names;
  final int visible;
  final double size;
  final double radius;

  @override
  State<FmsAvatarGroup> createState() => _FmsAvatarGroupState();
}

class _FmsAvatarGroupState extends State<FmsAvatarGroup> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Duration _time = Duration(milliseconds: 450);
  bool _open = false;

  /// "Rani Wijaya" becomes "RW".
  String _initials(String name) => name
      .split(' ')
      .where((String part) => part.isNotEmpty)
      .take(2)
      .map((String part) => part[0].toUpperCase())
      .join();

  Widget _face(String text, Color fill, Color ink, ColorScheme c) {
    return Container(
      width: widget.size,
      height: widget.size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: c.surface, width: 4),
        borderRadius: BorderRadius.circular(
          (widget.radius * 1.5).clamp(12.0, 30.0),
        ),
      ),
      child: Text(
        text,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          color: ink,
          fontSize: widget.size * 0.3,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<(Color, Color)> colors = [
      (c.primary, c.onPrimary),
      (c.onSurface, c.surface),
      (c.primaryContainer, c.onPrimaryContainer),
      (c.onPrimaryContainer, c.surface),
    ];
    final int hidden = widget.names.length - widget.visible;
    final int shown = _open || hidden <= 0
        ? widget.names.length
        : widget.visible;
    final int slots = shown + (hidden > 0 ? 1 : 0);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double step = _open ? widget.size + 6 : widget.size - 16;
        final int perRow = _open
            ? ((box.maxWidth + 6) / step).floor().clamp(1, slots)
            : slots;
        final int rows = (slots / perRow).ceil();

        Offset place(int i) =>
            Offset((i % perRow) * step, (i ~/ perRow) * (widget.size + 6));

        return AnimatedContainer(
          duration: _time,
          curve: Curves.easeOutQuint,
          width: (perRow - 1) * step + widget.size,
          height: rows * widget.size + (rows - 1) * 6,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (int i = 0; i < widget.names.length; i++)
                AnimatedPositioned(
                  key: ValueKey<String>(widget.names[i]),
                  duration: _time,
                  curve: _spring,
                  left: place(i < shown ? i : shown).dx,
                  top: place(i < shown ? i : shown).dy,
                  child: AnimatedScale(
                    scale: i < shown ? 1 : 0,
                    duration: _time,
                    curve: _spring,
                    child: Tooltip(
                      message: widget.names[i],
                      child: _face(
                        _initials(widget.names[i]),
                        colors[i % 4].$1,
                        colors[i % 4].$2,
                        c,
                      ),
                    ),
                  ),
                ),
              if (hidden > 0)
                AnimatedPositioned(
                  duration: _time,
                  curve: _spring,
                  left: place(slots - 1).dx,
                  top: place(slots - 1).dy,
                  child: Semantics(
                    button: true,
                    expanded: _open,
                    label: _open ? 'Ciutkan' : 'Tampilkan $hidden orang lagi',
                    excludeSemantics: true,
                    onTap: () => setState(() => _open = !_open),
                    child: GestureDetector(
                      onTap: () => setState(() => _open = !_open),
                      child: _face(
                        _open ? '−' : '+$hidden',
                        c.onSurfaceVariant,
                        c.surface,
                        c,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Headline number with a trend line. Touch the line to read one point.
class FmsStatCard extends StatefulWidget {
  const FmsStatCard({
    super.key,
    required this.label,
    required this.values,
    required this.labels,
    required this.format,
    this.delta,
    this.radius = 14,
  });

  final String label;
  final List<double> values;
  final List<String> labels;
  final String Function(double value) format;
  final String? delta;
  final double radius;

  @override
  State<FmsStatCard> createState() => _FmsStatCardState();
}

class _FmsStatCardState extends State<FmsStatCard>
    with SingleTickerProviderStateMixin {
  static const Color _success = Color(0xFF16794A);

  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();
  int? _picked;

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  void _pick(double dx, double width) {
    final int last = widget.values.length - 1;
    final double t = ((dx - 20) / (width - 40)).clamp(0.0, 1.0);
    setState(() => _picked = (t * last).round());
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.values.length == widget.labels.length);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double total = widget.values.fold(0, (double a, double b) => a + b);
    final int? picked = _picked;
    final String? delta = widget.delta;
    final Color up = c.brightness == Brightness.dark
        ? const Color(0xFF5FD697)
        : _success;

    return Semantics(
      container: true,
      label: '${widget.label}, ${widget.format(total)}, ${delta ?? ''}',
      excludeSemantics: true,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(widget.radius + 8),
          border: Border.all(color: c.outlineVariant, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    picked == null ? widget.label : widget.labels[picked],
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _draw,
                    builder: (BuildContext context, _) {
                      final double t = Curves.easeOutQuart.transform(
                        _draw.value,
                      );
                      return FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.format(
                            picked == null ? total * t : widget.values[picked],
                          ),
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.2,
                          ),
                        ),
                      );
                    },
                  ),
                  if (delta != null)
                    Row(
                      children: [
                        Icon(Icons.arrow_upward_rounded, size: 17, color: up),
                        const SizedBox(width: 4),
                        Text(
                          delta,
                          style: TextStyle(
                            color: up,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) {
                return MouseRegion(
                  onHover: (e) => _pick(e.localPosition.dx, box.maxWidth),
                  onExit: (_) => setState(() => _picked = null),
                  child: GestureDetector(
                    onHorizontalDragUpdate: (DragUpdateDetails d) =>
                        _pick(d.localPosition.dx, box.maxWidth),
                    onHorizontalDragEnd: (_) => setState(() => _picked = null),
                    onTapDown: (TapDownDetails d) =>
                        _pick(d.localPosition.dx, box.maxWidth),
                    onTapUp: (_) => setState(() => _picked = null),
                    child: CustomPaint(
                      size: Size(box.maxWidth, 100),
                      painter: _TrendPainter(
                        values: widget.values,
                        progress: _draw,
                        picked: picked ?? widget.values.length - 1,
                        line: c.onPrimaryContainer,
                        fill: c.primaryContainer,
                        ring: c.surface,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.values,
    required this.progress,
    required this.picked,
    required this.line,
    required this.fill,
    required this.ring,
  }) : super(repaint: progress);

  final List<double> values;
  final Animation<double> progress;
  final int picked;
  final Color line;
  final Color fill;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final double low = values.reduce(math.min) * 0.8;
    final double high = values.reduce(math.max);
    final double step = (size.width - 40) / (values.length - 1);
    Offset at(int i) => Offset(
      20 + step * i,
      size.height - 16 - (values[i] - low) / (high - low) * 68,
    );

    final Path trend = Path()..moveTo(at(0).dx, at(0).dy);
    for (int i = 1; i < values.length; i++) {
      final Offset a = at(i - 1);
      final Offset b = at(i);
      final double mid = (a.dx + b.dx) / 2;
      trend.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    final Path area = Path.from(trend)
      ..lineTo(size.width, at(values.length - 1).dy)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, at(0).dy)
      ..close();

    // Uncover the chart from left to right.
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTWH(
          0,
          0,
          size.width * Curves.easeInOutCubic.transform(progress.value),
          size.height,
        ),
      )
      ..drawPath(area, Paint()..color = fill)
      ..drawPath(
        trend,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
    if (progress.value < 1) return;
    canvas
      ..drawCircle(at(picked), 7.5, Paint()..color = ring)
      ..drawCircle(at(picked), 5, Paint()..color = line);
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.picked != picked || old.values != values || old.line != line;
}

/// Bar chart with one highlighted bar and its value written large.
class FmsBarChart extends StatefulWidget {
  const FmsBarChart({
    super.key,
    required this.title,
    required this.values,
    required this.labels,
    this.unit = '',
    this.max,
    this.height = 170,
    this.radius = 14,
  });

  final String title;
  final List<double> values;
  final List<String> labels;
  final String unit;

  /// Top of the scale. Set it when two charts must share one scale.
  final double? max;
  final double height;
  final double radius;

  @override
  State<FmsBarChart> createState() => _FmsBarChartState();
}

class _FmsBarChartState extends State<FmsBarChart> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);

  late int _picked = widget.values.indexOf(widget.values.reduce(math.max));

  String _write(int i) {
    final double value = widget.values[i];
    final String number = value == value.roundToDouble()
        ? '${value.round()}'
        : '$value';
    return '$number ${widget.unit}'.trim();
  }

  Widget _bar(int i, double top, ColorScheme c) {
    final bool on = i == _picked;
    final double target = (widget.values[i] / top).clamp(0.0, 1.0);

    // The whole column is the hit area; the bar itself stays slim.
    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        label: '${widget.labels[i]}, ${_write(i)}',
        excludeSemantics: true,
        onTap: () => setState(() => _picked = i),
        child: MouseRegion(
          onEnter: (_) => setState(() => _picked = i),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _picked = i),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: widget.height,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: target),
                      duration: Duration(milliseconds: 450 + i * 45),
                      curve: _spring,
                      builder: (BuildContext context, double t, _) =>
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 30,
                            height: math.max(0, widget.height * 0.92 * t),
                            decoration: BoxDecoration(
                              color: on
                                  ? c.primary
                                  : Color.alphaBlend(
                                      c.onPrimaryContainer.withValues(
                                        alpha: 0.32,
                                      ),
                                      c.surface,
                                    ),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(
                                  math.min(8, widget.radius),
                                ),
                              ),
                            ),
                          ),
                    ),
                  ),
                ),
                Container(height: 2, color: c.outlineVariant),
                const SizedBox(height: 8),
                Text(
                  widget.labels[i],
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.2),
                  style: TextStyle(
                    color: on ? c.onSurface : c.onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.values.length == widget.labels.length);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double top = widget.max ?? widget.values.reduce(math.max);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: TextStyle(
            color: c.onSurfaceVariant,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          '${_write(_picked)}, ${widget.labels[_picked]}',
          style: TextStyle(
            color: c.onSurface,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (int i = 0; i < widget.values.length; i++) _bar(i, top, c),
          ],
        ),
      ],
    );
  }
}

class FmsCell {
  const FmsCell(this.text, {this.sort});

  final String text;

  /// Raw value used for sorting. Cells with a number align to the right.
  final num? sort;
}

/// Table whose rows slide to their new place when a column is sorted.
class FmsSortableTable extends StatefulWidget {
  const FmsSortableTable({
    super.key,
    required this.columns,
    required this.rows,
    this.sortColumn,
    this.radius = 14,
  });

  final List<String> columns;
  final List<List<FmsCell>> rows;
  final int? sortColumn;
  final double radius;

  @override
  State<FmsSortableTable> createState() => _FmsSortableTableState();
}

class _FmsSortableTableState extends State<FmsSortableTable> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _height = 50;

  late int? _column = widget.sortColumn;
  bool _ascending = true;

  void _sort(int column) {
    setState(() {
      _ascending = column != _column || !_ascending;
      _column = column;
    });
  }

  /// For every row, the position it should take on screen.
  List<int> get _places {
    final int? column = _column;
    final List<int> order = [for (int i = 0; i < widget.rows.length; i++) i];
    if (column != null) {
      order.sort((int a, int b) {
        final FmsCell x = widget.rows[a][column];
        final FmsCell y = widget.rows[b][column];
        final num? m = x.sort;
        final num? n = y.sort;
        final int result = m != null && n != null
            ? m.compareTo(n)
            : x.text.toLowerCase().compareTo(y.text.toLowerCase());
        return _ascending ? result : -result;
      });
    }
    return [for (int i = 0; i < order.length; i++) order.indexOf(i)];
  }

  /// Natural width of every column: its longest text plus padding.
  late List<double> _widths;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measure();
  }

  @override
  void didUpdateWidget(FmsSortableTable old) {
    super.didUpdateWidget(old);
    _measure();
  }

  void _measure() {
    final TextStyle base =
        Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    final TextPainter painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    double measure(String text, FontWeight weight) {
      painter.text = TextSpan(
        text: text,
        style: base.copyWith(fontSize: 15, fontWeight: weight),
      );
      painter.layout();
      return painter.width;
    }

    _widths = [
      for (int i = 0; i < widget.columns.length; i++)
        widget.rows.fold(
              // The head keeps room for the sort arrow.
              measure(widget.columns[i], FontWeight.w700) + 20,
              (double widest, List<FmsCell> row) =>
                  math.max(widest, measure(row[i].text, FontWeight.w400)),
            ) +
            22,
    ];
    painter.dispose();
  }

  int _flex(int column) => (_widths[column] * 10).ceil();

  bool _isNumber(int column) =>
      widget.rows.isNotEmpty && widget.rows.first[column].sort != null;

  Widget _head(int i, ColorScheme c) {
    final bool on = i == _column;
    final Color ink = on ? c.onSurface : c.onSurfaceVariant;

    return Expanded(
      flex: _flex(i),
      child: Semantics(
        button: true,
        label: 'Urutkan ${widget.columns[i]}',
        excludeSemantics: true,
        onTap: () => _sort(i),
        child: InkWell(
          onTap: () => _sort(i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: _isNumber(i)
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    widget.columns[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                AnimatedOpacity(
                  opacity: on ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: AnimatedRotation(
                    turns: _ascending ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(List<FmsCell> cells, ColorScheme c) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.outlineVariant)),
      ),
      child: Row(
        children: [
          for (final (int i, FmsCell cell) in cells.indexed)
            Expanded(
              flex: _flex(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  cell.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: cell.sort != null
                      ? TextAlign.end
                      : TextAlign.start,
                  style: TextStyle(
                    color: i == 0 ? c.onSurfaceVariant : c.onSurface,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<int> places = _places;

    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(widget.radius + 4),
        side: BorderSide(color: c.outlineVariant, width: 2),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double natural = _widths.fold(0, (double a, double b) => a + b);
          // Scrolls sideways instead of cutting numbers off on narrow phones.
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: math.max(
                natural,
                box.maxWidth.isFinite ? box.maxWidth : 0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: _height,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = 0; i < widget.columns.length; i++)
                          _head(i, c),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: _height * widget.rows.length,
                    child: Stack(
                      children: [
                        for (int i = 0; i < widget.rows.length; i++)
                          AnimatedPositioned(
                            key: ValueKey<int>(i),
                            duration: const Duration(milliseconds: 450),
                            curve: _spring,
                            top: places[i] * _height,
                            left: 0,
                            right: 0,
                            height: _height,
                            child: _row(widget.rows[i], c),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class FmsSwipeItem {
  const FmsSwipeItem(this.title, this.subtitle);

  final String title;
  final String subtitle;
}

/// List rows that open two actions. A long swipe deletes right away.
class FmsSwipeList extends StatefulWidget {
  const FmsSwipeList({
    super.key,
    required this.items,
    required this.onArchive,
    required this.onDelete,
    this.radius = 14,
  });

  final List<FmsSwipeItem> items;
  final ValueChanged<FmsSwipeItem> onArchive;
  final ValueChanged<FmsSwipeItem> onDelete;
  final double radius;

  @override
  State<FmsSwipeList> createState() => _FmsSwipeListState();
}

class _FmsSwipeListState extends State<FmsSwipeList> {
  late final List<FmsSwipeItem> _items = [...widget.items];
  FmsSwipeItem? _opened;

  void _remove(FmsSwipeItem item, ValueChanged<FmsSwipeItem> report) {
    setState(() => _items.remove(item));
    report(item);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(widget.radius + 4),
        side: BorderSide(color: c.outlineVariant, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final FmsSwipeItem item in _items)
            _SwipeRow(
              key: ObjectKey(item),
              item: item,
              opened: identical(item, _opened),
              onOpened: (bool open) =>
                  setState(() => _opened = open ? item : null),
              onArchive: () => _remove(item, widget.onArchive),
              onDelete: () => _remove(item, widget.onDelete),
            ),
        ],
      ),
    );
  }
}

class _SwipeRow extends StatefulWidget {
  const _SwipeRow({
    super.key,
    required this.item,
    required this.opened,
    required this.onOpened,
    required this.onArchive,
    required this.onDelete,
  });

  final FmsSwipeItem item;
  final bool opened;
  final ValueChanged<bool> onOpened;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  @override
  State<_SwipeRow> createState() => _SwipeRowState();
}

class _SwipeRowState extends State<_SwipeRow>
    with SingleTickerProviderStateMixin {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _open = -164;
  static const double _height = 76;

  late final AnimationController _fold = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );
  late final Animation<double> _size = CurvedAnimation(
    parent: _fold,
    curve: Curves.easeOutCubic,
  );
  double _x = 0;
  bool _dragging = false;

  @override
  void didUpdateWidget(_SwipeRow old) {
    super.didUpdateWidget(old);
    if (old.opened && !widget.opened) _x = 0;
  }

  @override
  void dispose() {
    _fold.dispose();
    super.dispose();
  }

  Future<void> _leave(double width, VoidCallback report) async {
    setState(() => _x = -width);
    await Future<void>.delayed(const Duration(milliseconds: 160));
    if (!mounted) return;
    await _fold.reverse();
    report();
  }

  void _release(double width) {
    _dragging = false;
    if (_x < -width * 0.62) {
      HapticFeedback.mediumImpact();
      _leave(width, widget.onDelete);
      return;
    }
    final bool open = _x < _open / 2;
    setState(() => _x = open ? _open : 0);
    widget.onOpened(open);
  }

  Widget _action(
    String label,
    IconData icon,
    Color fill,
    Color ink,
    VoidCallback onTap,
  ) {
    return Material(
      color: fill,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 82,
          height: _height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 23, color: ink),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  color: ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return SizeTransition(
      sizeFactor: _size,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double width = box.maxWidth;

          return SizedBox(
            height: _height,
            child: Stack(
              children: [
                // Hidden once closed, so no color shows through the corners.
                AnimatedOpacity(
                  opacity: _x == 0 ? 0 : 1,
                  duration: Duration(milliseconds: _x == 0 ? 420 : 1),
                  curve: const Interval(0.9, 1),
                  alwaysIncludeSemantics: true,
                  child: ColoredBox(
                    color: c.primary,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _action(
                            'Arsip',
                            Icons.archive_outlined,
                            c.primary,
                            c.onPrimary,
                            () => _leave(width, widget.onArchive),
                          ),
                          _action(
                            'Hapus',
                            Icons.delete_outline_rounded,
                            c.error,
                            c.onError,
                            () => _leave(width, widget.onDelete),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: Duration(milliseconds: _dragging ? 0 : 420),
                  curve: _spring,
                  left: _x,
                  width: width,
                  top: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onHorizontalDragStart: (_) => _dragging = true,
                    onHorizontalDragUpdate: (DragUpdateDetails d) {
                      setState(() {
                        _x = (_x + d.delta.dx).clamp(-width, 0.0);
                      });
                    },
                    onHorizontalDragEnd: (_) => _release(width),
                    onHorizontalDragCancel: () => _release(width),
                    child: Container(
                      decoration: BoxDecoration(
                        color: c.surface,
                        // Covers the left edge while the row bounces back.
                        boxShadow: [
                          BoxShadow(
                            color: c.surface,
                            offset: const Offset(-24, 0),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.onSurface,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            widget.item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class FmsSlide {
  const FmsSlide(this.title, this.caption);

  final String title;
  final String caption;
}

/// Carousel whose shapes drift at their own speed while a card travels.
class FmsCarousel extends StatefulWidget {
  const FmsCarousel({
    super.key,
    required this.slides,
    this.height = 170,
    this.radius = 14,
  });

  final List<FmsSlide> slides;
  final double height;
  final double radius;

  @override
  State<FmsCarousel> createState() => _FmsCarouselState();
}

class _FmsCarouselState extends State<FmsCarousel> {
  final PageController _pages = PageController(viewportFraction: 0.88);

  double get _at => _pages.hasClients && _pages.position.haveDimensions
      ? _pages.page ?? 0
      : 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int dir) {
    final int count = widget.slides.length;
    _pages.animateToPage(
      (_at.round() + dir + count) % count,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
    );
  }

  Widget _slide(int i, double away, ColorScheme c) {
    final FmsSlide slide = widget.slides[i];
    final (Color fill, Color ink) = switch (i % 3) {
      0 => (c.primary, c.onPrimary),
      1 => (c.onSurface, c.surface),
      _ => (c.primaryContainer, c.onPrimaryContainer),
    };
    final Color shape = ink.withValues(alpha: 0.16);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius * 1.6),
        child: ColoredBox(
          color: fill,
          child: Stack(
            children: [
              Positioned(
                right: -34 - away * 90,
                bottom: -58,
                child: CircleAvatar(radius: 90, backgroundColor: shape),
              ),
              Positioned(
                right: 104 - away * 260,
                bottom: 20,
                child: CircleAvatar(radius: 27, backgroundColor: shape),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slide.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontSize: 27,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.7,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Flexible(
                      child: Text(
                        slide.caption,
                        overflow: TextOverflow.fade,
                        style: TextStyle(
                          color: ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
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
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int count = widget.slides.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(widget.height),
          child: PageView.builder(
            controller: _pages,
            itemCount: count,
            itemBuilder: (BuildContext context, int i) => AnimatedBuilder(
              animation: _pages,
              builder: (BuildContext context, _) =>
                  _slide(i, (i - _at).clamp(-1.0, 1.0), c),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Sebelumnya',
              onPressed: () => _go(-1),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            AnimatedBuilder(
              animation: _pages,
              builder: (BuildContext context, _) => Row(
                children: [
                  for (int i = 0; i < count; i++) _dot(1 - (i - _at).abs(), c),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Berikutnya',
              onPressed: () => _go(1),
              icon: const Icon(Icons.arrow_forward_rounded),
            ),
          ],
        ),
      ],
    );
  }

  Widget _dot(double near, ColorScheme c) {
    final double on = near.clamp(0.0, 1.0);
    return Container(
      width: 10 + 24 * on,
      height: 10,
      margin: const EdgeInsets.symmetric(horizontal: 3.5),
      decoration: BoxDecoration(
        color: c.onSurface.withValues(alpha: 0.24 + 0.76 * on),
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}

class FmsTrackStep {
  const FmsTrackStep(this.title, this.caption);

  final String title;
  final String caption;
}

/// Tracking line that pours down to the current step and pulses there.
class FmsTimeline extends StatefulWidget {
  const FmsTimeline({
    super.key,
    required this.steps,
    required this.current,
    this.radius = 14,
  });

  final List<FmsTrackStep> steps;
  final int current;
  final double radius;

  @override
  State<FmsTimeline> createState() => _FmsTimelineState();
}

class _FmsTimelineState extends State<FmsTimeline>
    with TickerProviderStateMixin {
  late final AnimationController _pour = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 400 + widget.current * 400),
  )..forward();
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _pour.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Widget _node(int i, ColorScheme c) {
    final bool done = i < widget.current;
    final bool active = i == widget.current;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (BuildContext context, Widget? child) {
        final double t = _pulse.value;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius.clamp(5.0, 13.0)),
            boxShadow: [
              if (active)
                BoxShadow(
                  color: c.primary.withValues(alpha: 0.6 * (1 - t)),
                  spreadRadius: 16 * t,
                ),
            ],
          ),
          child: child,
        );
      },
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: done ? c.primary : c.surface,
          border: Border.all(
            color: done || active ? c.primary : c.outlineVariant,
            width: active ? 8 : 4,
          ),
          borderRadius: BorderRadius.circular(widget.radius.clamp(5.0, 13.0)),
        ),
        child: done
            ? Icon(Icons.check_rounded, size: 17, color: c.onPrimary)
            : null,
      ),
    );
  }

  Widget _row(int i, ColorScheme c) {
    final FmsTrackStep step = widget.steps[i];
    final bool last = i == widget.steps.length - 1;
    final bool active = i == widget.current;
    final bool reached = i <= widget.current;

    return Semantics(
      selected: active,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 26,
              child: Column(
                children: [
                  _node(i, c),
                  if (!last)
                    Expanded(
                      child: SizedBox(
                        width: 4,
                        child: ColoredBox(
                          color: c.outlineVariant,
                          child: AnimatedBuilder(
                            animation: _pour,
                            builder: (BuildContext context, _) {
                              // Each segment fills after the one above it.
                              final double all = _pour.value * widget.current;
                              return Transform.scale(
                                alignment: Alignment.topCenter,
                                scaleY: i < widget.current
                                    ? (all - i).clamp(0.0, 1.0)
                                    : 0,
                                child: ColoredBox(color: c.primary),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: last ? 0 : 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: TextStyle(
                        color: reached ? c.onSurface : c.onSurfaceVariant,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      step.caption,
                      style: TextStyle(
                        color: active
                            ? c.onPrimaryContainer
                            : c.onSurfaceVariant,
                        fontSize: 15,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [for (int i = 0; i < widget.steps.length; i++) _row(i, c)],
    );
  }
}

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
    this.radius = 14,
  });

  final List<FmsStackItem> items;
  final void Function(FmsStackItem item, bool approved) onAnswer;
  final double height;
  final double radius;

  @override
  State<FmsCardStack> createState() => _FmsCardStackState();
}

class _FmsCardStackState extends State<FmsCardStack> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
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
    await Future<void>.delayed(const Duration(milliseconds: 280));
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
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(widget.radius * 1.6),
        border: Border.all(color: c.outlineVariant, width: 2),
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
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.onSurface,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: c.onSurfaceVariant, fontSize: 16),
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
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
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
        borderRadius: BorderRadius.circular(widget.radius * 1.4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _answer(approve),
          child: SizedBox.square(
            dimension: 60,
            child: Icon(
              approve ? Icons.check_rounded : Icons.close_rounded,
              size: 30,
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
                    style: TextStyle(color: c.onSurfaceVariant, fontSize: 16),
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
                        curve: _thrown ? Curves.easeIn : _spring,
                        left: depth == 0 ? _x : 0,
                        right: depth == 0 ? -_x : 0,
                        top: depth * 13.0,
                        height: height,
                        child: AnimatedScale(
                          scale: 1 - depth * 0.06,
                          alignment: Alignment.bottomCenter,
                          duration: time,
                          curve: _spring,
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

class FmsReceiptLine {
  const FmsReceiptLine(this.name, this.amount);

  final String name;
  final String amount;
}

/// Thermal printer. The old receipt tears off, the new one feeds line by line.
class FmsReceipt extends StatefulWidget {
  const FmsReceipt({
    super.key,
    required this.store,
    required this.date,
    required this.lines,
    required this.total,
    this.onPrint,
    this.width = 290,
    this.radius = 14,
  });

  final String store;
  final String date;
  final List<FmsReceiptLine> lines;
  final String total;
  final VoidCallback? onPrint;
  final double width;
  final double radius;

  @override
  State<FmsReceipt> createState() => _FmsReceiptState();
}

class _FmsReceiptState extends State<FmsReceipt> with TickerProviderStateMixin {
  late final AnimationController _tear = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final AnimationController _feed = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
    value: 1,
  );
  bool _busy = false;

  @override
  void dispose() {
    _tear.dispose();
    _feed.dispose();
    super.dispose();
  }

  Future<void> _print() async {
    if (_busy) return;
    setState(() => _busy = true);
    widget.onPrint?.call();
    await _tear.forward(from: 0);
    _tear.value = 0;
    await _feed.forward(from: 0);
    if (mounted) setState(() => _busy = false);
  }

  /// Moves in jumps, one line of paper at a time.
  double get _fed {
    final double steps = _feed.value * 13;
    final int whole = steps.floor();
    return (whole + Curves.easeOutQuart.transform(steps - whole)) / 13;
  }

  Widget _line(String name, String amount, {bool strong = false}) {
    final TextStyle style = TextStyle(
      color: const Color(0xFF1D1A17),
      fontFamily: 'monospace',
      fontSize: strong ? 16 : 14,
      height: 1.55,
      fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(name, style: style)),
        const SizedBox(width: 10),
        Text(amount, style: style),
      ],
    );
  }

  Widget _paper() {
    const Color ink = Color(0xFF1D1A17);

    return PhysicalShape(
      clipper: const _TornEdge(),
      color: Colors.white,
      elevation: 1.5,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.store,
              style: const TextStyle(
                color: ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(widget.date, style: const TextStyle(color: ink, fontSize: 13)),
            const Divider(height: 26, color: Color(0xFFB9B2AA)),
            for (final FmsReceiptLine line in widget.lines)
              _line(line.name, line.amount),
            const SizedBox(height: 6),
            _line('Total', widget.total, strong: true),
            const Divider(height: 26, color: Color(0xFFB9B2AA)),
            const Text(
              'Terima kasih, sampai jumpa lagi',
              textAlign: TextAlign.center,
              style: TextStyle(color: ink, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _printer(ColorScheme c) {
    return Container(
      height: 88,
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 9),
      decoration: BoxDecoration(
        color: c.onSurface,
        borderRadius: BorderRadius.circular(widget.radius * 1.5),
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                FilledButton(
                  onPressed: _busy ? null : _print,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(64, 44),
                    backgroundColor: c.primary,
                    foregroundColor: c.onPrimary,
                    disabledBackgroundColor: c.primary.withValues(alpha: 0.5),
                    disabledForegroundColor: c.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(widget.radius),
                    ),
                  ),
                  child: Text(_busy ? 'Mencetak' : 'Cetak struk'),
                ),
                const Spacer(),
                CircleAvatar(
                  radius: 6,
                  backgroundColor: _busy ? c.primary : const Color(0xFF16794A),
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
          Container(
            height: 7,
            decoration: BoxDecoration(
              color: c.surface.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return SizedBox(
      width: widget.width,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 76, 24, 0),
            child: AnimatedBuilder(
              animation: Listenable.merge([_tear, _feed]),
              builder: (BuildContext context, Widget? child) {
                final double t = Curves.easeIn.transform(_tear.value);
                if (_tear.value > 0) {
                  return Opacity(
                    opacity: 1 - t,
                    child: Transform.translate(
                      offset: Offset(0, 260 * t),
                      child: Transform.rotate(angle: 0.22 * t, child: child),
                    ),
                  );
                }
                // The clip hides the part that is still inside the printer.
                return ClipRect(
                  child: FractionalTranslation(
                    translation: Offset(0, _fed - 1),
                    child: child,
                  ),
                );
              },
              child: _paper(),
            ),
          ),
          _printer(c),
        ],
      ),
    );
  }
}

/// Saw-tooth bottom edge, as if the paper was torn.
class _TornEdge extends CustomClipper<Path> {
  const _TornEdge();

  @override
  Path getClip(Size size) {
    const double tooth = 14;
    final int count = (size.width / tooth).ceil();
    final Path path = Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - 7);
    for (int i = count; i > 0; i--) {
      path
        ..lineTo((i - 0.5) * tooth, size.height)
        ..lineTo((i - 1) * tooth, size.height - 7);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_TornEdge old) => false;
}

/// Coupon whose right stub tears off when it is used.
class FmsVoucher extends StatefulWidget {
  const FmsVoucher({
    super.key,
    required this.title,
    required this.subtitle,
    this.caption,
    this.used = false,
    this.onChanged,
    this.radius = 14,
  });

  final String title;
  final String subtitle;
  final String? caption;
  final bool used;
  final ValueChanged<bool>? onChanged;
  final double radius;

  @override
  State<FmsVoucher> createState() => _FmsVoucherState();
}

class _FmsVoucherState extends State<FmsVoucher> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Duration _time = Duration(milliseconds: 450);
  static const Color _success = Color(0xFF16794A);

  late bool _used = widget.used;

  void _toggle() {
    HapticFeedback.mediumImpact();
    setState(() => _used = !_used);
    widget.onChanged?.call(_used);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String? caption = widget.caption;
    final double radius = widget.radius * 1.2;

    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(132),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipPath(
              clipper: _TicketClipper(radius: radius, notchOnRight: true),
              child: Container(
                color: c.primary,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.title,
                        style: TextStyle(
                          color: c.onPrimary,
                          fontSize: 31,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.9,
                        ),
                      ),
                    ),
                    Text(
                      widget.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.onPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (caption != null)
                      Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: c.onPrimary, fontSize: 14),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            toggled: _used,
            label: _used ? 'Kupon terpakai' : 'Pakai kupon',
            excludeSemantics: true,
            onTap: _toggle,
            child: GestureDetector(
              onTap: _toggle,
              child: AnimatedSlide(
                offset: _used ? const Offset(0.09, 0.05) : Offset.zero,
                duration: _time,
                curve: _spring,
                child: AnimatedRotation(
                  turns: _used ? 0.025 : 0,
                  alignment: Alignment.bottomLeft,
                  duration: _time,
                  curve: _spring,
                  child: ClipPath(
                    clipper: _TicketClipper(
                      radius: radius,
                      notchOnRight: false,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 104,
                      color: _used ? _success : c.primary,
                      alignment: Alignment.center,
                      child: CustomPaint(
                        painter: _DashPainter(
                          c.onPrimary.withValues(alpha: _used ? 0 : 0.55),
                        ),
                        child: Center(
                          child: Text(
                            _used ? 'Terpakai' : 'Pakai',
                            style: TextStyle(
                              color: _used ? Colors.white : c.onPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One half of the ticket: rounded outside, two bites on the torn side.
class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper({required this.radius, required this.notchOnRight});

  final double radius;
  final bool notchOnRight;

  @override
  Path getClip(Size size) {
    final Radius corner = Radius.circular(radius);
    final double x = notchOnRight ? size.width : 0;
    final Path card = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Offset.zero & size,
          topLeft: notchOnRight ? corner : Radius.zero,
          bottomLeft: notchOnRight ? corner : Radius.zero,
          topRight: notchOnRight ? Radius.zero : corner,
          bottomRight: notchOnRight ? Radius.zero : corner,
        ),
      );
    final Path bites = Path()
      ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: 13))
      ..addOval(Rect.fromCircle(center: Offset(x, size.height), radius: 13));
    return Path.combine(PathOperation.difference, card, bites);
  }

  @override
  bool shouldReclip(_TicketClipper old) => old.radius != radius;
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 3;
    for (double y = 20; y < size.height - 16; y += 12) {
      canvas.drawLine(Offset(1.5, y), Offset(1.5, y + 6), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// Countdown on flip boards, like the departure board at a station.
class FmsCountdown extends StatefulWidget {
  const FmsCountdown({
    super.key,
    required this.duration,
    this.onFinished,
    this.radius = 14,
  });

  final Duration duration;
  final VoidCallback? onFinished;
  final double radius;

  @override
  State<FmsCountdown> createState() => _FmsCountdownState();
}

class _FmsCountdownState extends State<FmsCountdown> {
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
          radius: widget.radius,
          fill: _left == Duration.zero ? c.primary : c.onSurface,
          ink: _left == Duration.zero ? c.onPrimary : c.surface,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: c.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w600,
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
            const SizedBox(width: 14),
            _panel('Menit', seconds ~/ 60 % 60, c),
            const SizedBox(width: 14),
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
  static const double _width = 94;
  static const double _height = 92;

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
              fontSize: 58,
              height: 1,
              fontWeight: FontWeight.w800,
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

/// Phone number, one-time code and welcome in one screen.
/// The circle climbs with every step and floods the screen at the end.
class FmsLoginScreen extends StatefulWidget {
  const FmsLoginScreen({
    super.key,
    required this.onSendCode,
    required this.onVerify,
    required this.onDone,
    this.name = 'Rani',
    this.radius = 14,
  });

  final Future<void> Function(String phone) onSendCode;

  /// Completes with true when the code is right.
  final Future<bool> Function(String code) onVerify;
  final VoidCallback onDone;
  final String name;
  final double radius;

  @override
  State<FmsLoginScreen> createState() => _FmsLoginScreenState();
}

class _FmsLoginScreenState extends State<FmsLoginScreen> {
  static const Color _success = Color(0xFF16794A);
  static const Duration _time = Duration(milliseconds: 600);

  final TextEditingController _phone = TextEditingController();
  final TextEditingController _code = TextEditingController();
  int _step = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_phone.text.length < 9 || _busy) return;
    setState(() => _busy = true);
    await widget.onSendCode('+62${_phone.text}');
    if (!mounted) return;
    setState(() {
      _busy = false;
      _step = 1;
    });
  }

  Future<void> _verify(String code) async {
    setState(() => _error = null);
    if (code.length < 6 || _busy) return;
    _busy = true;
    final bool ok = await widget.onVerify(code);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) {
        _step = 2;
        FocusScope.of(context).unfocus();
      } else {
        _error = 'Kode salah. Periksa SMS terakhir.';
        _code.clear();
        HapticFeedback.heavyImpact();
      }
    });
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required ColorScheme c,
    String? prefix,
    String? error,
    bool code = false,
    ValueChanged<String>? onChanged,
  }) {
    final UnderlineInputBorder border = UnderlineInputBorder(
      borderRadius: BorderRadius.circular(widget.radius),
      borderSide: BorderSide.none,
    );

    return TextField(
      controller: controller,
      onChanged: onChanged,
      cursorColor: c.onSurface,
      keyboardType: TextInputType.number,
      textAlign: code ? TextAlign.center : TextAlign.start,
      autofillHints: [
        if (code) AutofillHints.oneTimeCode else AutofillHints.telephoneNumber,
      ],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(code ? 6 : 12),
      ],
      style: TextStyle(
        color: c.onSurface,
        fontSize: code ? 26 : 18,
        letterSpacing: code ? 10 : 0,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: c.onSurfaceVariant, letterSpacing: 0),
        floatingLabelStyle: TextStyle(
          color: error == null ? c.onSurfaceVariant : c.error,
          letterSpacing: 0,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixText: prefix,
        errorText: error,
        filled: true,
        fillColor: c.surfaceContainerHighest,
        border: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: c.onSurface, width: 2),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(color: c.error, width: 2),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: BorderSide(color: c.error, width: 2),
        ),
      ),
    );
  }

  Widget _panel(
    int step,
    String title,
    String text,
    List<Widget> body,
    ColorScheme c,
  ) {
    final double inset = MediaQuery.paddingOf(context).bottom;

    return AnimatedSlide(
      offset: Offset((step - _step).toDouble(), 0),
      duration: _time,
      curve: Curves.easeInOutCubic,
      child: ExcludeFocus(
        excluding: step != _step,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 364 + inset,
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(26, 30, 26, 26 + inset),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(widget.radius * 2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  text,
                  style: TextStyle(color: c.onSurfaceVariant, fontSize: 16),
                ),
                const SizedBox(height: 24),
                ...body,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _welcome(ColorScheme c) {
    return AnimatedOpacity(
      opacity: _step == 2 ? 1 : 0,
      duration: _time,
      child: IgnorePointer(
        ignoring: _step != 2,
        child: SafeArea(
          minimum: const EdgeInsets.all(26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              AnimatedScale(
                scale: _step == 2 ? 1 : 0.4,
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutBack,
                child: const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 120,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Halo, ${widget.name}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Text(
                'Kasir siap dipakai.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              const Spacer(),
              _button('Buka kasir', widget.onDone, Colors.white, _success),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(String label, VoidCallback? onTap, Color fill, Color ink) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: fill,
        foregroundColor: ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(widget.radius),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final (Offset shift, double scale) = switch (_step) {
      0 => (const Offset(0, 0.27), 1.0),
      1 => (const Offset(0.5, -0.2), 0.7),
      _ => (Offset.zero, 12.0),
    };

    return Material(
      color: c.primary,
      clipBehavior: Clip.hardEdge,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 70,
            child: Center(
              child: AnimatedSlide(
                offset: shift,
                duration: _time,
                curve: Curves.easeInOutCubic,
                child: AnimatedScale(
                  scale: scale,
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeInOutCubic,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _step == 2 ? _success : c.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          _panel(0, 'Masuk ke kasir', 'Kami kirim kode 6 digit lewat SMS.', [
            _field(controller: _phone, label: 'Nomor HP', prefix: '+62 ', c: c),
            const Spacer(),
            _button(
              _busy ? 'Mengirim' : 'Kirim kode',
              _send,
              c.primary,
              c.onPrimary,
            ),
          ], c),
          _panel(1, 'Cek SMS kamu', 'Kode dikirim ke +62 ${_phone.text}', [
            _field(
              controller: _code,
              label: 'Kode 6 digit',
              code: true,
              error: _error,
              onChanged: _verify,
              c: c,
            ),
            const Spacer(),
            _button(
              'Ganti nomor',
              () => setState(() {
                _step = 0;
                _error = null;
                _code.clear();
              }),
              c.surfaceContainerHighest,
              c.onSurface,
            ),
          ], c),
          _welcome(c),
        ],
      ),
    );
  }
}

class FmsPosItem {
  const FmsPosItem(this.name, this.price);

  final String name;
  final int price;
}

/// Cashier screen. The bottom bar grows into the "Lunas" screen after paying.
class FmsPosScreen extends StatefulWidget {
  const FmsPosScreen({
    super.key,
    required this.title,
    required this.cashier,
    required this.items,
    required this.onPaid,
    this.radius = 14,
  });

  final String title;
  final String cashier;
  final List<FmsPosItem> items;
  final void Function(int total, Map<FmsPosItem, int> cart) onPaid;
  final double radius;

  @override
  State<FmsPosScreen> createState() => _FmsPosScreenState();
}

class _FmsPosScreenState extends State<FmsPosScreen> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Color _success = Color(0xFF16794A);
  static const Duration _grow = Duration(milliseconds: 550);

  final Map<FmsPosItem, int> _cart = {};
  bool _paid = false;

  int get _count => _cart.values.fold(0, (int a, int b) => a + b);
  int get _total => _cart.entries.fold(
    0,
    (int sum, MapEntry<FmsPosItem, int> e) => sum + e.key.price * e.value,
  );

  /// 1250000 becomes "1.250.000".
  String _rupiah(int value) => value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (Match _) => '.',
  );

  void _add(FmsPosItem item) {
    HapticFeedback.selectionClick();
    setState(() => _cart[item] = (_cart[item] ?? 0) + 1);
  }

  void _pay() {
    HapticFeedback.mediumImpact();
    setState(() => _paid = true);
    widget.onPaid(_total, {..._cart});
  }

  void _restart() {
    setState(() {
      _cart.clear();
      _paid = false;
    });
  }

  Widget _tile(FmsPosItem item, ColorScheme c) {
    final int count = _cart[item] ?? 0;
    final bool on = count > 0;
    final Color ink = on ? c.onPrimary : c.onSurface;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: on ? c.primary : c.surface,
        borderRadius: BorderRadius.circular(widget.radius * 1.2),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _add(item),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  style: TextStyle(
                    color: ink,
                    fontSize: 16,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _rupiah(item.price),
                        style: TextStyle(
                          color: on ? ink : c.onSurfaceVariant,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (on)
                      TweenAnimationBuilder<double>(
                        key: ValueKey<int>(count),
                        tween: Tween<double>(begin: 0.3, end: 1),
                        duration: const Duration(milliseconds: 400),
                        curve: _spring,
                        builder: (
                          BuildContext context,
                          double t,
                          Widget? child,
                        ) => Transform.scale(scale: t, child: child),
                        child: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.onPrimary,
                            borderRadius: BorderRadius.circular(widget.radius),
                          ),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              color: c.primary,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 38),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ButtonStyle _style(Color fill, Color ink) => FilledButton.styleFrom(
    minimumSize: const Size(96, 54),
    backgroundColor: fill,
    foregroundColor: ink,
    disabledBackgroundColor: fill.withValues(alpha: 0.4),
    disabledForegroundColor: ink,
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(widget.radius),
    ),
  );

  Widget _bar(ColorScheme c, double inset) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 0, 16, inset),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _count == 0 ? 'Belum ada barang' : '$_count barang',
                  style: TextStyle(color: c.surface, fontSize: 14),
                ),
                TweenAnimationBuilder<double>(
                  key: ValueKey<int>(_count),
                  tween: Tween<double>(begin: 1.16, end: 1),
                  duration: const Duration(milliseconds: 400),
                  curve: _spring,
                  builder: (BuildContext context, double t, Widget? child) =>
                      Transform.scale(
                        alignment: Alignment.centerLeft,
                        scale: t,
                        child: child,
                      ),
                  child: Text(
                    'Rp ${_rupiah(_total)}',
                    style: TextStyle(
                      color: c.surface,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: _count == 0 ? null : _pay,
            style: _style(c.primary, c.onPrimary),
            child: const Text('Bayar'),
          ),
        ],
      ),
    );
  }

  Widget _receipt() {
    return SafeArea(
      minimum: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: _spring,
            builder: (BuildContext context, double t, Widget? child) =>
                Transform.scale(scale: t, child: child),
            child: const Icon(
              Icons.check_rounded,
              size: 128,
              color: Colors.white,
            ),
          ),
          const Text(
            'Lunas',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'Rp ${_rupiah(_total)}, $_count barang',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 17),
          ),
          const Spacer(),
          FilledButton(
            onPressed: _restart,
            style: _style(Colors.white, _success),
            child: const Text('Transaksi baru'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double inset = MediaQuery.paddingOf(context).bottom;
    final double low = 88 + inset;

    return Material(
      color: c.surfaceContainerHighest,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) => Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SafeArea(
                  bottom: false,
                  minimum: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        'Kasir ${widget.cashier}',
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.3,
                    padding: EdgeInsets.fromLTRB(14, 0, 14, low + 16),
                    children: [
                      for (final FmsPosItem item in widget.items)
                        _tile(item, c),
                    ],
                  ),
                ),
              ],
            ),
            // The bar itself grows into the confirmation.
            AnimatedPositioned(
              duration: _grow,
              curve: Curves.easeInOutCubic,
              left: 0,
              right: 0,
              bottom: 0,
              height: _paid ? box.maxHeight : low,
              child: AnimatedContainer(
                duration: _grow,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _paid ? _success : c.onSurface,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(_paid ? 0 : widget.radius * 1.8),
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  // Each face keeps its own height while the bar is moving.
                  child: OverflowBox(
                    key: ValueKey<bool>(_paid),
                    alignment: Alignment.bottomCenter,
                    minHeight: _paid ? box.maxHeight : low,
                    maxHeight: _paid ? box.maxHeight : low,
                    child: _paid ? _receipt() : _bar(c, inset),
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

/// Read, sign and approve a document. The signature moves onto the paper
/// and a stamp drops next to it.
class FmsApprovalScreen extends StatefulWidget {
  const FmsApprovalScreen({
    super.key,
    required this.title,
    required this.body,
    required this.signer,
    required this.onAnswer,
    this.radius = 14,
  });

  final String title;
  final String body;
  final String signer;

  /// Receives the answer and the raw strokes of the signature.
  final void Function(bool approved, List<List<Offset>> strokes) onAnswer;
  final double radius;

  @override
  State<FmsApprovalScreen> createState() => _FmsApprovalScreenState();
}

class _FmsApprovalScreenState extends State<FmsApprovalScreen>
    with SingleTickerProviderStateMixin {
  static const Color _success = Color(0xFF16794A);

  late final AnimationController _stamp = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  final List<List<Offset>> _strokes = [];
  bool? _approved;

  double get _length {
    double total = 0;
    for (final List<Offset> stroke in _strokes) {
      for (int i = 1; i < stroke.length; i++) {
        total += (stroke[i] - stroke[i - 1]).distance;
      }
    }
    return total;
  }

  @override
  void dispose() {
    _stamp.dispose();
    super.dispose();
  }

  void _answer(bool approved) {
    HapticFeedback.heavyImpact();
    setState(() => _approved = approved);
    _stamp.forward(from: 0);
    widget.onAnswer(approved, [
      for (final List<Offset> stroke in _strokes) [...stroke],
    ]);
  }

  void _restart() {
    setState(() {
      _approved = null;
      _strokes.clear();
    });
    _stamp.value = 0;
  }

  Widget _paper(ColorScheme c) {
    final bool yes = _approved ?? true;
    final Color ink = yes ? _success : c.error;

    return AnimatedBuilder(
      animation: _stamp,
      builder: (BuildContext context, Widget? child) {
        // The paper shakes right after the stamp lands at 70%.
        final double after = ((_stamp.value - 0.7) / 0.3).clamp(0.0, 1.0);
        final double shake = math.sin(after * math.pi * 3) * 4 * (1 - after);
        return Transform.translate(offset: Offset(-shake, shake), child: child);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(widget.radius * 1.3),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Menunggu persetujuanmu',
                  style: TextStyle(
                    color: c.onPrimaryContainer,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.title,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: 26,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      widget.body,
                      style: TextStyle(
                        color: c.onSurfaceVariant,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 170,
                  height: 62,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: c.outlineVariant, width: 2),
                    ),
                  ),
                  child: _approved == true
                      ? CustomPaint(
                          painter: _InkPainter(
                            strokes: _strokes,
                            color: c.onSurface,
                            fit: true,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.signer,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Positioned(
              right: 0,
              bottom: 12,
              child: AnimatedBuilder(
                animation: _stamp,
                builder: (BuildContext context, Widget? child) {
                  final double t = Curves.easeIn.transform(
                    ((_stamp.value - 0.45) / 0.25).clamp(0.0, 1.0),
                  );
                  return Opacity(
                    opacity: t,
                    child: Transform.rotate(
                      angle: -0.19,
                      child: Transform.scale(
                        scale: 2.6 - 1.6 * t,
                        child: child,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: ink, width: 4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    yes ? 'Disetujui' : 'Ditolak',
                    style: TextStyle(
                      color: ink,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pad(ColorScheme c) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      height: _approved == null ? 180 : 0,
      padding: const EdgeInsets.only(top: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius * 1.3),
        child: ColoredBox(
          color: c.surface,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                label: 'Kotak tanda tangan',
                child: GestureDetector(
                  onPanStart: (DragStartDetails d) =>
                      setState(() => _strokes.add([d.localPosition])),
                  onPanUpdate: (DragUpdateDetails d) =>
                      setState(() => _strokes.last.add(d.localPosition)),
                  child: CustomPaint(
                    painter: _InkPainter(strokes: _strokes, color: c.onSurface),
                  ),
                ),
              ),
              if (_strokes.isEmpty)
                IgnorePointer(
                  child: Center(
                    child: Text(
                      'Tanda tangan di sini',
                      style: TextStyle(
                        color: c.onSurfaceVariant,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              else
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    tooltip: 'Hapus tanda tangan',
                    onPressed: () => setState(_strokes.clear),
                    icon: Icon(Icons.refresh_rounded, color: c.onSurface),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool closed = _approved != null;
    final RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(widget.radius),
    );
    const TextStyle label = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w800,
    );

    return Material(
      color: c.primary,
      child: SafeArea(
        minimum: const EdgeInsets.all(18),
        child: Column(
          children: [
            Expanded(child: _paper(c)),
            _pad(c),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: closed ? _restart : () => _answer(false),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      foregroundColor: c.onPrimary,
                      side: BorderSide(color: c.onPrimary, width: 2),
                      shape: shape,
                      textStyle: label,
                    ),
                    child: Text(closed ? 'Ulangi' : 'Tolak'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: !closed && _length > 60
                        ? () => _answer(true)
                        : null,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      backgroundColor: c.onPrimary,
                      foregroundColor: c.primary,
                      disabledBackgroundColor: c.onPrimary.withValues(
                        alpha: 0.35,
                      ),
                      disabledForegroundColor: c.primary,
                      shape: shape,
                      textStyle: label,
                    ),
                    child: const Text('Setujui'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InkPainter extends CustomPainter {
  const _InkPainter({
    required this.strokes,
    required this.color,
    this.fit = false,
  });

  final List<List<Offset>> strokes;
  final Color color;

  /// Scales the strokes down until they fit the canvas.
  final bool fit;

  @override
  void paint(Canvas canvas, Size size) {
    final List<Offset> all = [for (final List<Offset> s in strokes) ...s];
    if (all.isEmpty) return;
    if (fit) {
      Rect box = Rect.fromCircle(center: all.first, radius: 1);
      for (final Offset p in all) {
        box = box.expandToInclude(Rect.fromCircle(center: p, radius: 4));
      }
      final double scale = math.min(
        1,
        math.min(size.width / box.width, size.height / box.height),
      );
      canvas
        ..translate(0, size.height - box.height * scale)
        ..scale(scale)
        ..translate(-box.left, -box.top);
    }
    final Paint paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round;
    for (final List<Offset> stroke in strokes) {
      double width = 3.4;
      for (int i = 1; i < stroke.length; i++) {
        final double moved = (stroke[i] - stroke[i - 1]).distance;
        // Fast strokes get thinner, like a real pen.
        width += (math.max(1.6, 4.6 - moved * 0.22) - width) * 0.35;
        canvas.drawLine(stroke[i - 1], stroke[i], paint..strokeWidth = width);
      }
    }
  }

  @override
  bool shouldRepaint(_InkPainter old) => true;
}
