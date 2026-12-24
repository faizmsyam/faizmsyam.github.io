import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

class FmsSlide {
  const FmsSlide(this.title, this.caption);

  final String title;
  final String caption;
}

/// Carousel whose shapes drift at their own speed while a card travels.
class FmsCarousel extends StatefulWidget {
  const FmsCarousel({
    super.key,
    required this.slides,
    this.height = 170,
    this.radius,
  });

  final List<FmsSlide> slides;
  final double height;
  final double? radius;

  @override
  State<FmsCarousel> createState() => _FmsCarouselState();
}

class _FmsCarouselState extends State<FmsCarousel> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  final PageController _pages = PageController(viewportFraction: 0.88);

  double get _at => _pages.hasClients && _pages.position.haveDimensions
      ? _pages.page ?? 0
      : 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int dir) {
    final int count = widget.slides.length;
    _pages.animateToPage(
      (_at.round() + dir + count) % count,
      duration: _fms.duration,
      curve: Curves.easeInOutCubic,
    );
  }

  Widget _slide(int i, double away, ColorScheme c) {
    final FmsSlide slide = widget.slides[i];
    final (Color fill, Color ink) = switch (i % 3) {
      0 => (c.primary, c.onPrimary),
      1 => (c.onSurface, c.surface),
      _ => (c.primaryContainer, c.onPrimaryContainer),
    };
    final Color shape = ink.withValues(alpha: 0.16);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius * 1.6),
        child: ColoredBox(
          color: fill,
          child: Stack(
            children: [
              Positioned(
                right: -34 - away * 90,
                bottom: -58,
                child: CircleAvatar(radius: 90, backgroundColor: shape),
              ),
              Positioned(
                right: 104 - away * 260,
                bottom: 20,
                child: CircleAvatar(radius: 27, backgroundColor: shape),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slide.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontSize: _fms.font(27),
                        height: 1.1,
                        fontWeight: _fms.heavy,
                        letterSpacing: -0.7,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Flexible(
                      child: Text(
                        slide.caption,
                        overflow: TextOverflow.fade,
                        style: TextStyle(
                          color: ink,
                          fontSize: _fms.text,
                          fontWeight: _fms.semi,
                        ),
                      ),
                    ),
                  ],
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
    final int count = widget.slides.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(widget.height),
          child: PageView.builder(
            controller: _pages,
            itemCount: count,
            itemBuilder: (BuildContext context, int i) => AnimatedBuilder(
              animation: _pages,
              builder: (BuildContext context, _) =>
                  _slide(i, (i - _at).clamp(-1.0, 1.0), c),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Sebelumnya',
              onPressed: () => _go(-1),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            AnimatedBuilder(
              animation: _pages,
              builder: (BuildContext context, _) => Row(
                children: [
                  for (int i = 0; i < count; i++) _dot(1 - (i - _at).abs(), c),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Berikutnya',
              onPressed: () => _go(1),
              icon: const Icon(Icons.arrow_forward_rounded),
            ),
          ],
        ),
      ],
    );
  }

  Widget _dot(double near, ColorScheme c) {
    final double on = near.clamp(0.0, 1.0);
    return Container(
      width: 10 + 24 * on,
      height: 10,
      margin: const EdgeInsets.symmetric(horizontal: 3.5),
      decoration: BoxDecoration(
        color: c.onSurface.withValues(alpha: 0.24 + 0.76 * on),
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}
