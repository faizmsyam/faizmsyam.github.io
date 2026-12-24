import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Kode QR yang dibuat langsung di perangkat, tanpa layanan luar.
///
/// Selalu gelap di atas putih, juga di mode gelap, supaya terbaca pemindai.
class FmsQrCode extends StatefulWidget {
  const FmsQrCode({
    super.key,
    required this.text,
    this.size = 200,
    this.strong = false,
  });

  final String text;

  /// Ukuran sisi, termasuk tepi putihnya.
  final double size;

  /// Lebih tahan rusak atau tertutup, kotaknya lebih rapat.
  final bool strong;

  @override
  State<FmsQrCode> createState() => _FmsQrCodeState();
}

class _FmsQrCodeState extends State<FmsQrCode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _grow = AnimationController(vsync: this);
  late List<List<bool>>? _grid = fmsQr(widget.text, strong: widget.strong);
  List<List<bool>>? _old;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_grow.isAnimating && _grow.value == 0) _play();
  }

  @override
  void didUpdateWidget(FmsQrCode old) {
    super.didUpdateWidget(old);
    if (old.text == widget.text && old.strong == widget.strong) return;
    _old = _grid;
    _grid = fmsQr(widget.text, strong: widget.strong);
    _play();
  }

  void _play() {
    final FmsTokens fms = FmsTokens.of(context);
    final bool still = !fms.lively || MediaQuery.disableAnimationsOf(context);
    _grow.duration = Duration(milliseconds: still ? 1 : 620);
    _grow.forward(from: 0);
  }

  @override
  void dispose() {
    _grow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<List<bool>>? grid = _grid;
    return Semantics(
      image: true,
      label: fms.say(
        'Kode QR untuk ${widget.text}',
        'QR code for ${widget.text}',
      ),
      child: Container(
        width: widget.size,
        height: widget.size,
        padding: EdgeInsets.all(widget.size * 0.07),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(fms.boxRadius),
          border: Border.all(
            color: c.outlineVariant,
            width: fms.line,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
        child: grid == null
            ? Center(
                child: Text(
                  fms.say('Isinya terlalu panjang', 'The text is too long'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF1B1408)),
                ),
              )
            : AnimatedBuilder(
                animation: _grow,
                builder: (BuildContext context, Widget? _) => CustomPaint(
                  painter: _QrPainter(
                    grid: grid,
                    old: _old?.length == grid.length ? _old : null,
                    t: _grow.value,
                    round: !fms.corporate,
                  ),
                ),
              ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter({
    required this.grid,
    required this.old,
    required this.t,
    required this.round,
  });

  final List<List<bool>> grid;
  final List<List<bool>>? old;
  final double t;
  final bool round;

  @override
  void paint(Canvas canvas, Size size) {
    final int n = grid.length;
    canvas.scale(size.width / n);
    final Paint ink = Paint()..color = const Color(0xFF1B1408);
    final double most = n * 0.71;
    bool eye(int x, int y) =>
        (x < 7 && y < 7) || (x > n - 8 && y < 7) || (x < 7 && y > n - 8);
    for (int y = 0; y < n; y++) {
      for (int x = 0; x < n; x++) {
        if (eye(x, y)) continue;
        final bool on = grid[y][x];
        final bool was = old != null && old![y][x];
        if (!on && !was) continue;
        // New squares appear from the middle outwards.
        final double far = Offset(x - n / 2, y - n / 2).distance / most;
        final double own = ((t - far * 0.5) / 0.5).clamp(0, 1);
        final double scale = on == was ? 1 : (on ? own : 1 - own);
        if (scale == 0) continue;
        final double side = (round ? 0.94 : 1.02) * scale;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x + 0.5, y + 0.5),
              width: side,
              height: side,
            ),
            Radius.circular(round ? 0.32 * scale : 0),
          ),
          ink,
        );
      }
    }
    // The three eyes are drawn whole.
    for (final Offset at in [Offset.zero, Offset(n - 7, 0), Offset(0, n - 7)]) {
      RRect box(double inset, double side, double radius) =>
          RRect.fromRectAndRadius(
            Rect.fromLTWH(at.dx + inset, at.dy + inset, side, side),
            Radius.circular(round ? radius : 0),
          );
      canvas
        ..drawDRRect(box(0, 7, 2.2), box(1, 5, 1.5), ink)
        ..drawRRect(box(2, 3, 1), ink);
    }
  }

  @override
  bool shouldRepaint(_QrPainter other) => other.t != t || other.grid != grid;
}

/// Kotak gelap dan terang untuk [text], sampai versi 20, menurut ISO/IEC 18004.
///
/// Mengembalikan null kalau [text] terlalu panjang.
List<List<bool>>? fmsQr(String text, {bool strong = false}) {
  // Correction words per block, and number of blocks, for versions 1 to 20.
  final List<int> extra = strong
      ? const [
          17,
          28,
          22,
          16,
          22,
          28,
          26,
          26,
          24,
          28,
          24,
          28,
          22,
          24,
          24,
          30,
          28,
          28,
          26,
          28,
        ]
      : const [
          10,
          16,
          26,
          18,
          24,
          16,
          18,
          22,
          22,
          26,
          30,
          22,
          22,
          24,
          24,
          28,
          28,
          26,
          26,
          26,
        ];
  final List<int> blocks = strong
      ? const [
          1,
          1,
          2,
          4,
          4,
          4,
          5,
          6,
          8,
          8,
          11,
          11,
          16,
          16,
          18,
          16,
          19,
          21,
          25,
          25,
        ]
      : const [
          1,
          1,
          1,
          2,
          2,
          4,
          4,
          4,
          5,
          5,
          5,
          8,
          9,
          9,
          10,
          10,
          11,
          13,
          14,
          16,
        ];
  final List<int> bytes = utf8.encode(text);
  int room(int v) {
    final int marks = v > 1 ? v ~/ 7 + 2 : 0;
    return ((16 * v + 128) * v +
            64 -
            (marks > 0 ? (25 * marks - 10) * marks - 55 : 0) -
            (v > 6 ? 36 : 0)) ~/
        8;
  }

  int data(int v) => room(v) - extra[v - 1] * blocks[v - 1];
  int version = 1;
  while (version <= 20 &&
      bytes.length + (version < 10 ? 2 : 3) > data(version)) {
    version++;
  }
  if (version > 20) return null;

  // Text to words: mode, length, bytes, then padding.
  final StringBuffer out = StringBuffer();
  void add(int value, int length) =>
      out.write(value.toRadixString(2).padLeft(length, '0'));
  add(4, 4);
  add(bytes.length, version < 10 ? 8 : 16);
  for (final int byte in bytes) {
    add(byte, 8);
  }
  out.write('0' * math.min(4, data(version) * 8 - out.length));
  out.write('0' * (-out.length & 7));
  final String bits = out.toString();
  final List<int> words = [
    for (int i = 0; i < bits.length; i += 8)
      int.parse(bits.substring(i, i + 8), radix: 2),
  ];
  for (int pad = 236; words.length < data(version); pad ^= 253) {
    words.add(pad);
  }

  // Reed-Solomon over GF(256).
  final List<int> power = List<int>.filled(255, 0);
  final List<int> log = List<int>.filled(256, 0);
  for (int i = 0, x = 1; i < 255; i++) {
    power[i] = x;
    log[x] = i;
    x = (x << 1) ^ (x > 127 ? 285 : 0);
  }
  int times(int a, int b) =>
      a == 0 || b == 0 ? 0 : power[(log[a] + log[b]) % 255];
  final int count = extra[version - 1];
  List<int> factor = [1];
  for (int i = 0; i < count; i++) {
    factor = [
      for (int j = 0; j <= factor.length; j++)
        (j < factor.length ? factor[j] : 0) ^
            (j > 0 ? times(factor[j - 1], power[i]) : 0),
    ];
  }
  List<int> correct(List<int> part) {
    final List<int> rest = [...part, ...List<int>.filled(count, 0)];
    for (int i = 0; i < part.length; i++) {
      final int lead = rest[i];
      for (int j = 0; j < factor.length; j++) {
        rest[i + j] ^= times(factor[j], lead);
      }
    }
    return rest.sublist(part.length);
  }

  final int total = blocks[version - 1];
  final int short = total - room(version) % total;
  final int size = room(version) ~/ total - count;
  final List<List<int>> parts = [];
  for (int i = 0, from = 0; i < total; i++) {
    final int end = from + size + (i >= short ? 1 : 0);
    parts.add(words.sublist(from, end));
    from = end;
  }
  final List<List<int>> checks = parts.map(correct).toList();
  final List<int> stream = [
    for (int i = 0; i <= size; i++)
      for (final List<int> part in parts)
        if (i < part.length) part[i],
    for (int i = 0; i < count; i++)
      for (final List<int> check in checks) check[i],
  ];

  // The fixed marks: three eyes, timing lines, small eyes, format and version.
  final int n = version * 4 + 17;
  final List<List<bool>> grid = List.generate(n, (_) => List.filled(n, false));
  final List<List<bool>> fixed = List.generate(n, (_) => List.filled(n, false));
  void set(int x, int y, bool on) {
    if (x < 0 || y < 0 || x >= n || y >= n) return;
    grid[y][x] = on;
    fixed[y][x] = true;
  }

  for (int i = 0; i < n; i++) {
    set(6, i, i.isEven);
    set(i, 6, i.isEven);
  }
  for (final (int cx, int cy) in [(3, 3), (n - 4, 3), (3, n - 4)]) {
    for (int dy = -4; dy <= 4; dy++) {
      for (int dx = -4; dx <= 4; dx++) {
        final int far = math.max(dx.abs(), dy.abs());
        set(cx + dx, cy + dy, far != 2 && far != 4);
      }
    }
  }
  final List<int> eyes = [];
  if (version > 1) {
    final int many = version ~/ 7 + 2;
    final int step = ((version * 4 + 4) / (many * 2 - 2)).ceil() * 2;
    for (int at = n - 7; eyes.length < many - 1; at -= step) {
      eyes.insert(0, at);
    }
    eyes.insert(0, 6);
  }
  final int edge = eyes.length - 1;
  for (int i = 0; i < eyes.length; i++) {
    for (int j = 0; j < eyes.length; j++) {
      if ((i == 0 && j == 0) ||
          (i == 0 && j == edge) ||
          (i == edge && j == 0)) {
        continue;
      }
      for (int dy = -2; dy <= 2; dy++) {
        for (int dx = -2; dx <= 2; dx++) {
          set(eyes[i] + dx, eyes[j] + dy, math.max(dx.abs(), dy.abs()) != 1);
        }
      }
    }
  }
  void format(int mask) {
    final int value = ((strong ? 2 : 0) << 3) | mask;
    int rest = value;
    for (int i = 0; i < 10; i++) {
      rest = (rest << 1) ^ ((rest >> 9) * 0x537);
    }
    final int code = ((value << 10) | rest) ^ 0x5412;
    bool bit(int i) => (code >> i) & 1 == 1;
    for (int i = 0; i < 6; i++) {
      set(8, i, bit(i));
    }
    set(8, 7, bit(6));
    set(8, 8, bit(7));
    set(7, 8, bit(8));
    for (int i = 9; i < 15; i++) {
      set(14 - i, 8, bit(i));
    }
    for (int i = 0; i < 8; i++) {
      set(n - 1 - i, 8, bit(i));
    }
    for (int i = 8; i < 15; i++) {
      set(8, n - 15 + i, bit(i));
    }
    set(8, n - 8, true);
  }

  format(0);
  if (version > 6) {
    int rest = version;
    for (int i = 0; i < 12; i++) {
      rest = (rest << 1) ^ ((rest >> 11) * 0x1f25);
    }
    final int code = (version << 12) | rest;
    for (int i = 0; i < 18; i++) {
      final int a = n - 11 + i % 3;
      set(a, i ~/ 3, (code >> i) & 1 == 1);
      set(i ~/ 3, a, (code >> i) & 1 == 1);
    }
  }

  // The words, snaking up and down in columns of two.
  int i = 0;
  for (int right = n - 1; right > 0; right -= 2) {
    if (right == 6) right = 5;
    for (int line = 0; line < n; line++) {
      for (final int x in [right, right - 1]) {
        final int y = (right + 1) & 2 == 0 ? n - 1 - line : line;
        if (fixed[y][x]) continue;
        grid[y][x] =
            i >> 3 < stream.length &&
            (stream[i >> 3] >> (7 - (i & 7))) & 1 == 1;
        i++;
      }
    }
  }

  // Eight masks; keep the one that looks least like a mark.
  bool masked(int mask, int x, int y) => switch (mask) {
    0 => (x + y).isEven,
    1 => y.isEven,
    2 => x % 3 == 0,
    3 => (x + y) % 3 == 0,
    4 => (x ~/ 3 + y ~/ 2).isEven,
    5 => x * y % 2 + x * y % 3 == 0,
    6 => (x * y % 2 + x * y % 3).isEven,
    _ => ((x + y) % 2 + x * y % 3).isEven,
  };
  void flip(int mask) {
    for (int y = 0; y < n; y++) {
      for (int x = 0; x < n; x++) {
        if (!fixed[y][x] && masked(mask, x, y)) grid[y][x] = !grid[y][x];
      }
    }
  }

  int score() {
    int points = 0;
    int dark = 0;
    final RegExp runs = RegExp('0{5,}|1{5,}');
    final RegExp marks = RegExp('00001011101|10111010000');
    final List<String> lines = [
      for (int y = 0; y < n; y++)
        [for (int x = 0; x < n; x++) grid[y][x] ? '1' : '0'].join(),
      for (int x = 0; x < n; x++)
        [for (int y = 0; y < n; y++) grid[y][x] ? '1' : '0'].join(),
    ];
    for (final String line in lines) {
      for (final Match run in runs.allMatches(line)) {
        points += run[0]!.length - 2;
      }
      for (int at = 0; at < n - 10; at++) {
        if (marks.matchAsPrefix(line, at) != null) points += 40;
      }
    }
    for (int y = 0; y < n; y++) {
      for (int x = 0; x < n; x++) {
        if (grid[y][x]) dark++;
        if (x > 0 &&
            y > 0 &&
            grid[y][x] == grid[y - 1][x] &&
            grid[y][x] == grid[y][x - 1] &&
            grid[y][x] == grid[y - 1][x - 1]) {
          points += 3;
        }
      }
    }
    return points + (dark / (n * n) * 20 - 10).abs().floor() * 10;
  }

  int best = 0;
  int least = 1 << 30;
  for (int mask = 0; mask < 8; mask++) {
    format(mask);
    flip(mask);
    final int points = score();
    if (points < least) {
      least = points;
      best = mask;
    }
    flip(mask);
  }
  format(best);
  flip(best);
  return grid;
}
