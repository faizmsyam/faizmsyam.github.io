import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu foto di [FmsPhotoGrid].
@immutable
class FmsPhoto {
  const FmsPhoto({required this.image, required this.caption, this.full});

  final ImageProvider image;

  /// Keterangan di bawah foto, juga dibacakan pembaca layar.
  final String caption;

  /// Versi besarnya. Kosong berarti memakai [image].
  final ImageProvider? full;
}

/// Foto kecil yang membesar memenuhi layar saat ditekan.
class FmsPhotoGrid extends StatelessWidget {
  const FmsPhotoGrid({
    super.key,
    required this.photos,
    this.columns = 2,
    this.ratio = 4 / 3,
    this.width = 330,
  });

  final List<FmsPhoto> photos;
  final int columns;
  final double ratio;
  final double width;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final BorderRadius corner = BorderRadius.circular(fms.radius);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        crossAxisCount: columns,
        childAspectRatio: ratio,
        mainAxisSpacing: fms.by(8, 6),
        crossAxisSpacing: fms.by(8, 6),
        children: [
          for (int i = 0; i < photos.length; i++)
            Semantics(
              button: true,
              image: true,
              label: photos[i].caption,
              child: Hero(
                tag: photos[i],
                child: Material(
                  color: c.surfaceContainerHighest,
                  borderRadius: corner,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _open(context, i),
                    child: Ink.image(image: photos[i].image, fit: BoxFit.cover),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _open(BuildContext context, int at) {
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierDismissible: true,
        transitionDuration: FmsTokens.of(context).time(380),
        pageBuilder:
            (
              BuildContext context,
              Animation<double> enter,
              Animation<double> exit,
            ) => FadeTransition(
              opacity: enter,
              child: _FmsPhotoView(photos: photos, at: at),
            ),
      ),
    );
  }
}

class _FmsPhotoView extends StatefulWidget {
  const _FmsPhotoView({required this.photos, required this.at});

  final List<FmsPhoto> photos;
  final int at;

  @override
  State<_FmsPhotoView> createState() => _FmsPhotoViewState();
}

class _FmsPhotoViewState extends State<_FmsPhotoView>
    with SingleTickerProviderStateMixin {
  late final PageController _pages = PageController(initialPage: widget.at);
  late final AnimationController _glide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );
  final TransformationController _zoom = TransformationController();
  Animation<Matrix4>? _to;
  late int _at = widget.at;
  double _pull = 0;
  Offset _tap = Offset.zero;

  bool get _zoomed => _zoom.value.getMaxScaleOnAxis() > 1.01;

  @override
  void initState() {
    super.initState();
    _glide.addListener(() => _zoom.value = _to!.value);
    _zoom.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pages.dispose();
    _glide.dispose();
    _zoom.dispose();
    super.dispose();
  }

  /// Two taps zoom in on that spot, two more go back.
  void _toggle() {
    final Matrix4 next = _zoomed
        ? Matrix4.identity()
        : (Matrix4.translationValues(-_tap.dx * 1.5, -_tap.dy * 1.5, 0)
            ..multiply(Matrix4.diagonal3Values(2.5, 2.5, 1)));
    _to = Matrix4Tween(
      begin: _zoom.value,
      end: next,
    ).animate(CurvedAnimation(parent: _glide, curve: Curves.easeOut));
    _glide.forward(from: 0);
  }

  void _step(int by) => _pages.animateToPage(
    (_at + by).clamp(0, widget.photos.length - 1),
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final double shade = (1 - _pull.abs() / 420).clamp(0.2, 1);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _step(1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _step(-1),
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: Material(
          color: const Color(0xFF0E0E10).withValues(alpha: 0.94 * shade),
          child: Stack(
            children: [
              GestureDetector(
                onVerticalDragUpdate: _zoomed
                    ? null
                    : (DragUpdateDetails d) =>
                          setState(() => _pull += d.delta.dy),
                onVerticalDragEnd: _zoomed
                    ? null
                    : (_) => _pull.abs() > 110
                          ? Navigator.of(context).pop()
                          : setState(() => _pull = 0),
                onDoubleTapDown: (TapDownDetails d) => _tap = d.localPosition,
                onDoubleTap: _toggle,
                child: AnimatedContainer(
                  duration: _pull == 0 ? fms.time(260) : Duration.zero,
                  transform: Matrix4.translationValues(0, _pull, 0),
                  child: PageView.builder(
                    controller: _pages,
                    physics: _zoomed
                        ? const NeverScrollableScrollPhysics()
                        : null,
                    itemCount: widget.photos.length,
                    onPageChanged: (int i) => setState(() => _at = i),
                    itemBuilder: (BuildContext context, int i) {
                      final Widget photo = Image(
                        image: widget.photos[i].full ?? widget.photos[i].image,
                        fit: BoxFit.contain,
                        semanticLabel: widget.photos[i].caption,
                      );
                      return InteractiveViewer(
                        transformationController: i == _at ? _zoom : null,
                        maxScale: 5,
                        child: Center(
                          child: Hero(tag: widget.photos[i], child: photo),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                left: 18,
                top: safe.top + 20,
                child: AnimatedOpacity(
                  duration: fms.time(200),
                  opacity: _zoomed || _pull != 0 ? 0 : 1,
                  child: Text(
                    '${_at + 1} / ${widget.photos.length}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fms.text,
                      fontWeight: fms.by(fms.bold, FontWeight.w400),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 10,
                top: safe.top + 8,
                // The disc keeps the cross readable on top of a bright photo.
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0x66000000),
                    borderRadius: BorderRadius.circular(fms.radius),
                  ),
                  child: FmsIconTap(
                    Icons.close_rounded,
                    label: fms.say('Tutup', 'Close'),
                    onTap: () => Navigator.of(context).pop(),
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: safe.bottom + 24,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    duration: fms.time(200),
                    opacity: _zoomed || _pull != 0 ? 0 : 1,
                    child: Text(
                      widget.photos[_at].caption,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: fms.text,
                        height: 1.5,
                      ),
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
