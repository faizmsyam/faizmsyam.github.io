import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Empty state with a box that opens once when it appears.
class FmsEmptyState extends StatefulWidget {
  const FmsEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.radius,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double? radius;

  @override
  State<FmsEmptyState> createState() => _FmsEmptyStateState();
}

class _FmsEmptyStateState extends State<FmsEmptyState>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final Animation<double> _lid = CurvedAnimation(
    parent: _open,
    curve: _fms.spring,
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
            fontSize: _fms.font(19),
            fontWeight: _fms.heavy,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.message,
          textAlign: TextAlign.center,
          style: TextStyle(color: c.onSurfaceVariant, fontSize: _fms.font(15)),
        ),
        if (action != null) ...[
          const SizedBox(height: 16),
          FilledButton(
            onPressed: widget.onAction,
            style: FilledButton.styleFrom(
              minimumSize: Size(64, _fms.buttonHeight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_radius),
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
