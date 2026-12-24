import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Menghapus, mengurungkan, dan mengambil gambar dari [FmsSignaturePad].
class FmsSignatureController extends ChangeNotifier {
  final List<List<Offset>> _lines = [];
  String _name = '';
  Size _size = Size.zero;

  bool get isEmpty => _lines.isEmpty && _name.isEmpty;

  void undo() {
    if (_lines.isNotEmpty) _lines.removeLast();
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    _name = '';
    notifyListeners();
  }

  void _changed() => notifyListeners();

  void _paint(Canvas canvas, Color color) {
    final Paint pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final List<Offset> line in _lines) {
      if (line.length == 1) {
        canvas.drawCircle(line.first, 1.8, Paint()..color = color);
        continue;
      }
      double width = 3;
      for (int i = 1; i < line.length; i++) {
        // Fast parts are thinner, like a real pen.
        final double speed = (line[i] - line[i - 1]).distance;
        width += ((4.2 - speed * 0.12).clamp(1.4, 4.2) - width) * 0.3;
        final Offset a = i == 1 ? line[0] : (line[i - 2] + line[i - 1]) / 2;
        final Offset b = (line[i - 1] + line[i]) / 2;
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..quadraticBezierTo(line[i - 1].dx, line[i - 1].dy, b.dx, b.dy),
          pen..strokeWidth = width,
        );
      }
    }
    if (_name.isEmpty) return;
    final TextPainter text = TextPainter(
      text: TextSpan(
        text: _name,
        style: TextStyle(
          color: color,
          fontSize: 34,
          fontStyle: FontStyle.italic,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: _size.width - 32);
    text.paint(
      canvas,
      Offset((_size.width - text.width) / 2, _size.height * 0.62 - text.height),
    );
  }

  /// PNG transparan seukuran bidangnya, atau null kalau masih kosong.
  Future<Uint8List?> toPng({
    Color color = const Color(0xFF241A07),
    double scale = 3,
  }) async {
    if (isEmpty) return null;
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    _paint(Canvas(recorder)..scale(scale), color);
    final ui.Image image = await recorder.endRecording().toImage(
      (_size.width * scale).round(),
      (_size.height * scale).round(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data?.buffer.asUint8List();
  }
}

/// Bidang tanda tangan. Yang sulit menggambar bisa mengetik namanya.
class FmsSignaturePad extends StatefulWidget {
  const FmsSignaturePad({
    super.key,
    required this.label,
    this.onChanged,
    this.controller,
    this.height = 170,
    this.radius,
  });

  final String label;

  /// Dipanggil dengan true kalau sudah ada tanda tangannya.
  final ValueChanged<bool>? onChanged;
  final FmsSignatureController? controller;
  final double height;
  final double? radius;

  @override
  State<FmsSignaturePad> createState() => _FmsSignaturePadState();
}

class _FmsSignaturePadState extends State<FmsSignaturePad> {
  FmsTokens get _fms => FmsTokens.of(context);

  late final FmsSignatureController _pen =
      widget.controller ?? FmsSignatureController();
  final TextEditingController _name = TextEditingController();
  bool _typing = false;

  @override
  void initState() {
    super.initState();
    _pen.addListener(_changed);
  }

  @override
  void dispose() {
    _pen.removeListener(_changed);
    if (widget.controller == null) _pen.dispose();
    _name.dispose();
    super.dispose();
  }

  void _changed() {
    if (_pen._name.isEmpty && _name.text.isNotEmpty) _name.clear();
    setState(() {});
    widget.onChanged?.call(!_pen.isEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FmsLabel(widget.label),
        Container(
          height: widget.height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: _fms.field(c),
            borderRadius: BorderRadius.circular(
              widget.radius ?? _fms.fieldRadius,
            ),
            border: Border.fromBorderSide(_fms.fieldSide(c)),
          ),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) {
              _pen._size = box.biggest;
              return Stack(
                children: [
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: 14,
                    child: Column(
                      children: [
                        Container(height: 1, color: c.outline),
                        const SizedBox(height: 8),
                        AnimatedOpacity(
                          opacity: _pen.isEmpty ? 1 : 0,
                          duration: _fms.time(200),
                          child: Text(
                            _fms.say('Tanda tangan di sini', 'Sign here'),
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: _fms.text - 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned.fill(
                    child: Semantics(
                      image: true,
                      label:
                          '${widget.label}, ${_pen.isEmpty ? _fms.say('masih kosong', 'empty') : _fms.say('sudah diisi', 'signed')}',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        // Taking the gesture at once keeps a list behind it still.
                        onPanDown: _typing
                            ? null
                            : (DragDownDetails d) {
                                _pen._lines.add([d.localPosition]);
                                _pen._changed();
                              },
                        onPanUpdate: _typing
                            ? null
                            : (DragUpdateDetails d) {
                                _pen._lines.last.add(d.localPosition);
                                _pen._changed();
                              },
                        child: CustomPaint(
                          painter: _SignaturePainter(_pen, c.onSurface),
                        ),
                      ),
                    ),
                  ),
                  if (_typing)
                    Positioned(
                      left: 24,
                      right: 24,
                      top: 12,
                      child: FmsPlainInput(
                        controller: _name,
                        autofocus: true,
                        label: _fms.say('Nama lengkap', 'Full name'),
                        hint: _fms.say(
                          'Ketik nama lengkap',
                          'Type your full name',
                        ),
                        onChanged: (String value) {
                          _pen._name = value.trim();
                          _pen._changed();
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            FmsTextTap(
              _fms.say('Urungkan', 'Undo'),
              color: c.onSurface,
              onTap: _pen._lines.isEmpty ? null : _pen.undo,
            ),
            FmsTextTap(
              _fms.say('Hapus', 'Clear'),
              color: c.onSurface,
              onTap: _pen.isEmpty ? null : _pen.clear,
            ),
            const Spacer(),
            FmsTextTap(
              _typing
                  ? _fms.say('Gambar saja', 'Draw instead')
                  : _fms.say('Ketik nama', 'Type my name'),
              onTap: () {
                _typing = !_typing;
                _pen.clear();
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.pen, this.color) : super(repaint: pen);

  final FmsSignatureController pen;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => pen._paint(canvas, color);

  @override
  bool shouldRepaint(_SignaturePainter old) => old.color != color;
}
