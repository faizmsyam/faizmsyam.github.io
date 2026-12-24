import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

import 'package:flutter/services.dart';

/// Read, sign and approve a document. The signature moves onto the paper
/// and a stamp drops next to it.
class FmsApprovalScreen extends StatefulWidget {
  const FmsApprovalScreen({
    super.key,
    required this.title,
    required this.body,
    required this.signer,
    required this.onAnswer,
    this.radius,
  });

  final String title;
  final String body;
  final String signer;

  /// Receives the answer and the raw strokes of the signature.
  final void Function(bool approved, List<List<Offset>> strokes) onAnswer;
  final double? radius;

  @override
  State<FmsApprovalScreen> createState() => _FmsApprovalScreenState();
}

class _FmsApprovalScreenState extends State<FmsApprovalScreen>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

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
          borderRadius: BorderRadius.circular(_radius * 1.3),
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
                    fontSize: _fms.font(15),
                    fontWeight: _fms.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.title,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: _fms.font(26),
                    height: 1.12,
                    fontWeight: _fms.heavy,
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
                        fontSize: _fms.font(15),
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
                      bottom: BorderSide(
                        color: c.outlineVariant,
                        width: _fms.line,
                      ),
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
                    fontSize: _fms.font(15),
                    fontWeight: _fms.bold,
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
                      fontSize: _fms.font(25),
                      fontWeight: _fms.heavy,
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
      duration: _fms.time(350),
      curve: Curves.easeOutCubic,
      height: _approved == null ? 180 : 0,
      padding: const EdgeInsets.only(top: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius * 1.3),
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
                        fontSize: _fms.text,
                        fontWeight: _fms.semi,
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
      borderRadius: BorderRadius.circular(_radius),
    );
    TextStyle label = TextStyle(fontSize: _fms.text, fontWeight: _fms.heavy);

    return Material(
      color: _fms.by(c.primary, c.surfaceContainerHighest),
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
                      minimumSize: Size.fromHeight(
                        _fms.buttonHeight + _fms.by(8, 0),
                      ),
                      foregroundColor: _fms.by(c.onPrimary, c.onSurface),
                      backgroundColor: _fms.by(Colors.transparent, c.surface),
                      side: BorderSide(
                        color: _fms.by(c.onPrimary, c.outlineVariant),
                        width: _fms.line,
                      ),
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
                      minimumSize: Size.fromHeight(
                        _fms.buttonHeight + _fms.by(8, 0),
                      ),
                      backgroundColor: _fms.by(c.onPrimary, c.primary),
                      foregroundColor: _fms.by(c.primary, c.onPrimary),
                      disabledBackgroundColor: _fms
                          .by(c.onPrimary, c.primary)
                          .withValues(alpha: 0.35),
                      disabledForegroundColor: _fms.by(c.primary, c.onPrimary),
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
