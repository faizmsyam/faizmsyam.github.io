import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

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
    this.radius,
  });

  final List<FmsUploadItem> files;
  final VoidCallback onPick;
  final ValueChanged<int> onRemove;
  final String title;
  final String caption;
  final double? radius;

  static const Color _success = Color(0xFF16794A);

  Widget _row(int i, ColorScheme c, FmsTokens fms) {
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
        borderRadius: BorderRadius.circular((radius ?? fms.radius)),
        child: ColoredBox(
          color: fms.by(c.primaryContainer, c.surfaceContainerHighest),
          child: Stack(
            children: [
              Padding(
                padding: fms.by(
                  const EdgeInsets.fromLTRB(14, 9, 6, 11),
                  const EdgeInsets.fromLTRB(12, 4, 2, 6),
                ),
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
                              fontSize: fms.font(15),
                              fontWeight: fms.bold,
                            ),
                          ),
                          Text(
                            '${file.size}, '
                            '${error ?? (done ? 'selesai' : 'mengunggah')}',
                            style: TextStyle(
                              fontSize: fms.font(13),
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
                      icon: Icon(
                        Icons.close_rounded,
                        size: fms.by(24, 18),
                        color: c.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: fms.by(4, 2),
                child: AnimatedFractionallySizedBox(
                  duration: fms.time(250),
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
    final FmsTokens fms = FmsTokens.of(context);
    final double radius = this.radius ?? fms.radius;
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          child: CustomPaint(
            painter: _DashedBorderPainter(
              color: c.outline,
              radius: radius + 4,
              width: fms.by(2.5, 1.2),
            ),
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
                        size: fms.by(48, 28),
                        color: fms.by(c.onPrimaryContainer, c.onSurfaceVariant),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: fms.text,
                          fontWeight: fms.bold,
                        ),
                      ),
                      Text(
                        caption,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: fms.font(14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        for (int i = 0; i < files.length; i++) _row(i, c, fms),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.width,
  });

  final Color color;
  final double radius;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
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
