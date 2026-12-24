import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Memotong foto: geser, cubit, atau gulir. Foto selalu menutupi bingkainya.
class FmsImageCrop extends StatefulWidget {
  const FmsImageCrop({
    super.key,
    required this.image,
    required this.onChanged,
    this.aspectRatio = 1,
    this.round = false,
    this.height = 240,
    this.radius,
  });

  final ImageProvider image;

  /// Bagian foto yang terlihat, dari 0 sampai 1. Potong sendiri fotonya di
  /// server, atau dengan `canvas.drawImageRect`.
  final ValueChanged<Rect> onChanged;
  final double aspectRatio;

  /// Lubang bundar. Bagian yang terpotong tetap persegi.
  final bool round;
  final double height;
  final double? radius;

  @override
  State<FmsImageCrop> createState() => _FmsImageCropState();
}

class _FmsImageCropState extends State<FmsImageCrop> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TransformationController _view = TransformationController();
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener(
    (ImageInfo info, _) {
      if (!mounted) return;
      setState(() {
        _natural = Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        );
        _box = Size.zero;
      });
    },
    onError: (Object error, StackTrace? stack) =>
        setState(() => _failed = true),
  );
  Size? _natural;
  Size _box = Size.zero;
  Size _hole = Size.zero;
  Size _photo = Size.zero;
  bool _failed = false;
  double _zoom = 1;

  @override
  void initState() {
    super.initState();
    _view.addListener(
      () => setState(() => _zoom = _view.value.getMaxScaleOnAxis()),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void didUpdateWidget(FmsImageCrop old) {
    super.didUpdateWidget(old);
    if (widget.image != old.image) _load();
  }

  void _load() {
    final ImageStream next = widget.image.resolve(
      createLocalImageConfiguration(context),
    );
    if (next.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _failed = false;
    _stream = next..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _view.dispose();
    super.dispose();
  }

  /// Sizes the photo so it just covers the hole, then centres it.
  void _fit(Size box) {
    _box = box;
    final Size natural = _natural!;
    double w = box.width - 32;
    double h = w / widget.aspectRatio;
    if (h > box.height - 32) {
      h = box.height - 32;
      w = h * widget.aspectRatio;
    }
    _hole = Size(w, h);
    final double wide = w / natural.width;
    final double tall = h / natural.height;
    _photo = natural * (wide > tall ? wide : tall);
    // Start with the whole frame filled. Zooming out stops at the hole.
    final double zoom = math
        .max(box.width / _photo.width, box.height / _photo.height)
        .clamp(1, 4);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _view.value = Matrix4.translationValues(
        (box.width - _photo.width * zoom) / 2,
        (box.height - _photo.height * zoom) / 2,
        0,
      )..multiply(Matrix4.diagonal3Values(zoom, zoom, 1));
      _tell();
    });
  }

  void _tell() {
    final Offset hole = Offset(
      (_box.width - _hole.width) / 2,
      (_box.height - _hole.height) / 2,
    );
    final Offset a = _view.toScene(hole);
    final Offset b = _view.toScene(hole + _hole.bottomRight(Offset.zero));
    widget.onChanged(
      Rect.fromLTRB(
        (a.dx / _photo.width).clamp(0, 1),
        (a.dy / _photo.height).clamp(0, 1),
        (b.dx / _photo.width).clamp(0, 1),
        (b.dy / _photo.height).clamp(0, 1),
      ),
    );
  }

  void _setZoom(double zoom) {
    // Zooms around the middle of the hole and keeps it covered.
    final Offset middle = _box.center(Offset.zero);
    final Offset at = _view.toScene(middle);
    double keep(double t, double box, double hole, double photo) =>
        t.clamp((box + hole) / 2 - photo * zoom, (box - hole) / 2);
    final double x = middle.dx - at.dx * zoom;
    final double y = middle.dy - at.dy * zoom;
    _view.value = Matrix4.translationValues(
      keep(x, _box.width, _hole.width, _photo.width),
      keep(y, _box.height, _hole.height, _photo.height),
      0,
    )..multiply(Matrix4.diagonal3Values(zoom, zoom, 1));
    _tell();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius ?? _fms.boxRadius),
          child: ColoredBox(
            color: const Color(0xFF1B1A18),
            child: SizedBox(
              height: widget.height,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints box) {
                  if (_natural == null) {
                    return Center(
                      child: _failed
                          ? Text(
                              _fms.say(
                                'Foto tidak bisa dibuka.',
                                'The photo could not be opened.',
                              ),
                              style: const TextStyle(color: Colors.white),
                            )
                          : const CircularProgressIndicator(
                              color: Colors.white,
                            ),
                    );
                  }
                  if (_box != box.biggest) _fit(box.biggest);
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      InteractiveViewer(
                        transformationController: _view,
                        constrained: false,
                        minScale: 1,
                        maxScale: 4,
                        boundaryMargin: EdgeInsets.symmetric(
                          horizontal: (_box.width - _hole.width) / 2,
                          vertical: (_box.height - _hole.height) / 2,
                        ),
                        onInteractionEnd: (_) => _tell(),
                        child: Image(
                          image: widget.image,
                          width: _photo.width,
                          height: _photo.height,
                          fit: BoxFit.fill,
                        ),
                      ),
                      IgnorePointer(
                        child: CustomPaint(
                          painter: _HolePainter(
                            _hole,
                            widget.round,
                            _fms.smallRadius,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        Row(
          children: [
            Icon(Icons.image_outlined, size: 17, color: c.onSurfaceVariant),
            Expanded(
              child: Slider(
                min: 1,
                max: 4,
                value: _zoom.clamp(1, 4),
                activeColor: c.onPrimaryContainer,
                inactiveColor: c.outlineVariant,
                semanticFormatterCallback: (double v) =>
                    '${_fms.say('Perbesar', 'Zoom')} ${(v * 100).round()}%',
                onChanged: _natural == null ? null : _setZoom,
              ),
            ),
            Icon(Icons.image_outlined, size: 25, color: c.onSurfaceVariant),
          ],
        ),
      ],
    );
  }
}

/// Gelap di luar lubang, dengan garis putih di tepinya.
class _HolePainter extends CustomPainter {
  const _HolePainter(this.hole, this.round, this.radius);

  final Size hole;
  final bool round;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: hole.width,
      height: hole.height,
    );
    final Path cut = Path();
    round
        ? cut.addOval(rect)
        : cut.addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    canvas
      ..drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(Offset.zero & size),
          cut,
        ),
        Paint()..color = const Color(0x94100E0A),
      )
      ..drawPath(
        cut,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_HolePainter old) =>
      old.hole != hole || old.round != round || old.radius != radius;
}
