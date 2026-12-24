import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

enum FmsPresence { on, away, off }

/// Foto orang, dengan inisial kalau fotonya tidak ada atau gagal dimuat.
class FmsAvatar extends StatelessWidget {
  const FmsAvatar({
    super.key,
    required this.name,
    this.image,
    this.size,
    this.status,
  });

  final String name;
  final ImageProvider? image;
  final double? size;
  final FmsPresence? status;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double side = size ?? fms.by(48, 38);
    final BorderRadius corner = BorderRadius.circular(
      fms.by(fms.radius * 1.3, side).clamp(8, side / 2),
    );
    // The same name always gets the same colour.
    final int at =
        name.runes.fold<int>(7, (int sum, int r) => (sum * 31 + r) % 997) % 4;
    final (Color fill, Color ink) = [
      (c.primaryContainer, c.onPrimaryContainer),
      (c.onSurface, c.surface),
      (c.primary, c.onPrimary),
      (c.outlineVariant, c.onSurface),
    ][at];
    final String letters = name
        .split(RegExp(r'\s+'))
        .where((String word) => word.isNotEmpty)
        .take(2)
        .map((String word) => word.characters.first)
        .join()
        .toUpperCase();
    final String? state = switch (status) {
      FmsPresence.on => fms.say('aktif', 'online'),
      FmsPresence.away => fms.say('sedang pergi', 'away'),
      FmsPresence.off => fms.say('tidak aktif', 'offline'),
      null => null,
    };
    final double dot = (side * 0.24).clamp(10, 18);
    return Semantics(
      image: true,
      label: [name, if (state != null) state].join(', '),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: side,
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: fill, borderRadius: corner),
              child: Center(
                child: Text(
                  letters,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: ink,
                    fontSize: side * 0.36,
                    height: 1,
                    fontWeight: fms.by(fms.heavy, fms.semi),
                  ),
                ),
              ),
            ),
            if (image != null)
              ClipRRect(
                borderRadius: corner,
                child: Image(
                  image: image!,
                  fit: BoxFit.cover,
                  errorBuilder: (
                    BuildContext context,
                    Object error,
                    StackTrace? stack,
                  ) => const SizedBox.shrink(),
                ),
              ),
            if (status != null)
              Positioned(
                right: fms.by(-3, -1),
                bottom: fms.by(-3, -1),
                child: Container(
                  width: dot + 5,
                  height: dot + 5,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    color: c.surface,
                    shape: BoxShape.circle,
                  ),
                  // Full, half or empty, so it reads without colour too.
                  child: CustomPaint(
                    painter: _PresencePainter(status!, switch (status!) {
                      FmsPresence.on => FmsTone.ok.of(c),
                      FmsPresence.away => FmsTone.warn.of(c),
                      FmsPresence.off => c.onSurfaceVariant,
                    }),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PresencePainter extends CustomPainter {
  const _PresencePainter(this.status, this.color);

  final FmsPresence status;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect all = Offset.zero & size;
    final Paint fill = Paint()..color = color;
    if (status == FmsPresence.on) return canvas.drawOval(all, fill);
    if (status == FmsPresence.away) {
      canvas.drawArc(all, 1.5708, 3.1416, true, fill);
    }
    canvas.drawOval(
      all.deflate(1.25),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_PresencePainter old) =>
      old.status != status || old.color != color;
}
