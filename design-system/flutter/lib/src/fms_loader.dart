import 'package:material_ui/material_ui.dart';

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
