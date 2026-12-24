import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu perhentian di tur panduan.
@immutable
class FmsTourStep {
  const FmsTourStep({
    required this.target,
    required this.title,
    required this.text,
  });

  /// Kunci widget yang disorot. Pasang juga di `key:` widget itu.
  final GlobalKey target;
  final String title;
  final String text;
}

/// Menyorot beberapa widget satu per satu. Selesai dengan true kalau sampai
/// langkah terakhir.
Future<bool> startFmsTour(BuildContext context, List<FmsTourStep> steps) async {
  final bool? finished = await Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<bool>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      pageBuilder:
          (
            BuildContext context,
            Animation<double> enter,
            Animation<double> exit,
          ) => FadeTransition(
            opacity: enter,
            child: _FmsTourView(steps: steps),
          ),
    ),
  );
  return finished ?? false;
}

class _FmsTourView extends StatefulWidget {
  const _FmsTourView({required this.steps});

  final List<FmsTourStep> steps;

  @override
  State<_FmsTourView> createState() => _FmsTourViewState();
}

class _FmsTourViewState extends State<_FmsTourView> {
  int _at = 0;

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  /// Scrolls the target into view, then measures it again.
  Future<void> _reveal() async {
    final BuildContext? target = widget.steps[_at].target.currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      alignment: 0.4,
      duration: const Duration(milliseconds: 200),
    );
    if (mounted) setState(() {});
  }

  void _go(int to) {
    if (to < 0 || to >= widget.steps.length) {
      return Navigator.of(context).pop(to >= widget.steps.length);
    }
    setState(() => _at = to);
    _reveal();
  }

  Rect _rect() {
    final RenderObject? box = widget.steps[_at].target.currentContext
        ?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return Rect.zero;
    return (box.localToGlobal(Offset.zero) & box.size).inflate(6);
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsTourStep step = widget.steps[_at];
    final bool last = _at == widget.steps.length - 1;
    final Size screen = MediaQuery.sizeOf(context);
    final Duration time = fms.time(480);
    final Curve curve = fms.lively ? fms.spring : Curves.easeOutCubic;
    final Rect rect = _rect();
    final bool above = rect.bottom + 230 > screen.height && rect.top > 230;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _go(_at + 1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
          if (_at > 0) _go(_at - 1);
        },
        const SingleActivator(LogicalKeyboardKey.escape): () => _go(-1),
      },
      child: Focus(
        autofocus: true,
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<Rect?>(
                  tween: RectTween(end: rect),
                  duration: time,
                  curve: curve,
                  builder: (BuildContext context, Rect? at, Widget? _) =>
                      CustomPaint(
                        painter: _TourLight(
                          at: at ?? rect,
                          radius: fms.by(fms.radius + 4, fms.radius),
                          shade: fms.by(0.62, 0.5),
                          edge: c.primary,
                        ),
                      ),
                ),
              ),
              AnimatedPositioned(
                duration: time,
                curve: curve,
                left: 0,
                right: 0,
                top: above ? null : rect.bottom + 14,
                bottom: above ? screen.height - rect.top + 14 : null,
                child: Align(
                  alignment: Alignment(
                    screen.width <= 324
                        ? 0
                        : ((rect.center.dx - 162) / (screen.width - 324) * 2 -
                                  1)
                              .clamp(-1.0, 1.0),
                    0,
                  ),
                  child: _card(context, fms, c, step, last),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    FmsTokens fms,
    ColorScheme c,
    FmsTourStep step,
    bool last,
  ) => Container(
    width: 300,
    margin: const EdgeInsets.symmetric(horizontal: 12),
    padding: EdgeInsets.all(fms.boxPad),
    decoration: BoxDecoration(
      color: c.surface,
      borderRadius: BorderRadius.circular(fms.boxRadius),
      boxShadow: fms.lift(),
    ),
    child: Semantics(
      container: true,
      liveRegion: true,
      label: fms.say(
        'Langkah ${_at + 1} dari ${widget.steps.length}',
        'Step ${_at + 1} of ${widget.steps.length}',
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            step.title,
            style: TextStyle(
              color: c.onSurface,
              fontSize: fms.by(fms.text + 2, fms.text),
              height: 1.3,
              fontWeight: fms.by(fms.heavy, fms.semi),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            step.text,
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: fms.by(fms.text, fms.text - 1),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (int i = 0; i < widget.steps.length; i++)
                AnimatedContainer(
                  duration: fms.time(300),
                  width: i == _at ? fms.by(22, 16) : fms.by(8, 6),
                  height: fms.by(8, 6),
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    color: i == _at ? c.primary : c.outlineVariant,
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              const Spacer(),
              FmsTextTap(
                _at == 0
                    ? fms.say('Lewati', 'Skip')
                    : fms.say('Kembali', 'Back'),
                onTap: () => _go(_at - 1),
              ),
              const SizedBox(width: 6),
              FilledButton(
                onPressed: () => _go(_at + 1),
                style: FilledButton.styleFrom(
                  minimumSize: Size(0, fms.buttonHeight - 8),
                  padding: EdgeInsets.symmetric(horizontal: fms.buttonPad - 6),
                  backgroundColor: c.primary,
                  foregroundColor: c.onPrimary,
                  textStyle: TextStyle(
                    fontSize: fms.by(fms.text, fms.text - 1),
                    fontWeight: fms.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(fms.buttonRadius),
                  ),
                ),
                child: Text(
                  last ? fms.say('Selesai', 'Done') : fms.say('Lanjut', 'Next'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Layar gelap dengan satu lubang terang.
class _TourLight extends CustomPainter {
  const _TourLight({
    required this.at,
    required this.radius,
    required this.shade,
    required this.edge,
  });

  final Rect at;
  final double radius;
  final double shade;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect hole = RRect.fromRectAndRadius(at, Radius.circular(radius));
    canvas.drawDRRect(
      RRect.fromRectAndRadius((Offset.zero & size).inflate(9), Radius.zero),
      hole,
      Paint()..color = Colors.black.withValues(alpha: shade),
    );
    canvas.drawRRect(
      hole,
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_TourLight old) => old.at != at;
}
