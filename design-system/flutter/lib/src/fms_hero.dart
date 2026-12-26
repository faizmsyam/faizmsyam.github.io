import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Menu yang bisa dicoba di [FmsHero].
@immutable
class FmsHeroItem {
  const FmsHeroItem(this.name, this.price);

  final String name;
  final int price;
}

/// Pembuka halaman depan dengan bon yang tercetak saat menunya diketuk.
class FmsHero extends StatefulWidget {
  const FmsHero({
    super.key,
    required this.title,
    required this.message,
    this.primary,
    this.onPrimary,
    this.secondary,
    this.onSecondary,
    this.items = const [],
    this.child,
  });

  final String title;
  final String message;
  final String? primary;
  final VoidCallback? onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;
  final List<FmsHeroItem> items;

  /// Pengganti bonnya, misalnya gambar.
  final Widget? child;

  @override
  State<FmsHero> createState() => _FmsHeroState();
}

class _FmsHeroState extends State<FmsHero> {
  /// Banyaknya per nama menu, urut sesuai yang diketuk.
  late final Map<String, int> _order = {
    if (widget.items.isNotEmpty) widget.items.first.name: 2,
  };

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color back = fms.by(c.primary, c.surface);
    final Color front = fms.by(c.onPrimary, c.onSurface);

    Widget button(String label, VoidCallback? onTap, {required bool main}) =>
        FilledButton(
          onPressed: onTap ?? () {},
          style: FilledButton.styleFrom(
            minimumSize: Size(0, fms.buttonHeight + fms.by(4, 0)),
            padding: EdgeInsets.symmetric(horizontal: fms.buttonPad),
            backgroundColor: main
                ? fms.by(c.onPrimary, c.primary)
                : Colors.transparent,
            foregroundColor: main ? fms.by(c.primary, c.onPrimary) : front,
            side: main
                ? null
                : BorderSide(
                    color: fms.by(
                      front.withValues(alpha: 0.34),
                      c.outlineVariant,
                    ),
                    width: fms.line,
                  ),
            textStyle: TextStyle(
              fontSize: fms.by(fms.text, fms.text - 1),
              fontWeight: fms.bold,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(fms.buttonRadius),
            ),
          ),
          child: Text(label),
        );

    return Container(
      color: back,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double pad = (box.maxWidth * 0.05).clamp(22, 56);
          final bool side = box.maxWidth - pad * 3 >= 560;
          final Widget words = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  widget.title,
                  style: TextStyle(
                    color: front,
                    fontSize: fms.text * fms.by(side ? 2.7 : 2.2, 2),
                    height: fms.by(1.05, 1.15),
                    letterSpacing: fms.by(-1.2, -0.5),
                    fontWeight: fms.by(fms.heavy, fms.semi),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.message,
                style: TextStyle(
                  color: fms.by(front, c.onSurfaceVariant),
                  fontSize: fms.text + fms.by(2, 1),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (widget.primary != null)
                    button(widget.primary!, widget.onPrimary, main: true),
                  if (widget.secondary != null)
                    button(widget.secondary!, widget.onSecondary, main: false),
                ],
              ),
            ],
          );
          final Widget proof = widget.child ?? _try(context, front);
          return Padding(
            padding: EdgeInsets.all(pad),
            child: side
                ? Row(
                    spacing: pad,
                    children: [
                      Expanded(child: words),
                      Expanded(child: proof),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 28,
                    children: [words, proof],
                  ),
          );
        },
      ),
    );
  }

  /// The visitor works the product instead of looking at a picture of it.
  Widget _try(BuildContext context, Color front) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    String money(int value) => '${fms.say('Rp', 'IDR')} ${fms.number(value)}';
    final Map<String, int> prices = {
      for (final FmsHeroItem item in widget.items) item.name: item.price,
    };
    final Map<String, int> lines = {
      for (final MapEntry<String, int> e in _order.entries)
        if (prices.containsKey(e.key))
          '${e.value} ${e.key}': prices[e.key]! * e.value,
    };
    final int total = lines.values.fold(0, (int sum, int v) => sum + v);
    final TextStyle ink = TextStyle(
      color: c.onSurface,
      fontSize: fms.text - 1,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget line(String name, int value, {bool sum = false}) => SizedBox(
      height: 26,
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: sum
                  ? ink.copyWith(
                      fontSize: fms.text + fms.by(2, 0),
                      fontWeight: fms.heavy,
                    )
                  : ink.copyWith(color: c.onSurfaceVariant),
            ),
          ),
          Text(
            money(value),
            style: sum
                ? ink.copyWith(
                    fontSize: fms.text + fms.by(2, 0),
                    fontWeight: fms.heavy,
                  )
                : ink,
          ),
        ],
      ),
    );

    final Widget trial = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          fms.say(
            'Ketuk menunya, bonnya langsung tercetak',
            'Tap an item and the receipt prints',
          ),
          style: TextStyle(
            color: front,
            fontSize: fms.text - 1,
            fontWeight: fms.semi,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final FmsHeroItem item in widget.items)
              Material(
                color: fms.by(
                  Color.alphaBlend(
                    c.onSurface.withValues(alpha: 0.12),
                    c.primary,
                  ),
                  c.surface,
                ),
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(fms.buttonRadius),
                  side: fms.corporate
                      ? BorderSide(color: c.outlineVariant)
                      : BorderSide.none,
                ),
                child: InkWell(
                  onTap: () => setState(
                    () => _order[item.name] = (_order[item.name] ?? 0) + 1,
                  ),
                  child: Container(
                    height: fms.by(44, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        item.name,
                        style: TextStyle(
                          color: front,
                          fontSize: fms.by(fms.text, fms.text - 1),
                          fontWeight: fms.by(fms.semi, FontWeight.w400),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 224,
          child: Stack(
            children: [
              Positioned.fill(
                top: fms.by(7, 3),
                left: fms.by(18, 12),
                right: fms.by(18, 12),
                child: ClipRect(
                  // The paper hangs from the slot; long orders keep rolling.
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints box) =>
                        SingleChildScrollView(
                          reverse: true,
                          physics: const NeverScrollableScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: box.maxHeight,
                            ),
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Semantics(
                                liveRegion: true,
                                child: ClipPath(
                                  clipper: const _FmsTornEdge(),
                                  child: AnimatedSize(
                                    duration: fms.time(320),
                                    curve: Curves.easeOut,
                                    alignment: Alignment.bottomCenter,
                                    child: Container(
                                      color: c.surface,
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        20,
                                        16,
                                        22,
                                      ),
                                      child: Column(
                                        children: [
                                          for (final MapEntry<String, int> e
                                              in lines.entries)
                                            line(e.key, e.value),
                                          Divider(
                                            height: 15,
                                            thickness: fms.line,
                                            color: c.outlineVariant,
                                          ),
                                          line('Total', total, sum: true),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                  ),
                ),
              ),
              Container(
                height: fms.by(14, 6),
                decoration: BoxDecoration(
                  color: fms.by(front, fms.edge(c)),
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    return fms.corporate
        ? Container(
            padding: EdgeInsets.all(fms.boxPad),
            decoration: BoxDecoration(
              color: c.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(fms.boxRadius),
            ),
            child: trial,
          )
        : trial;
  }
}

/// Tepi bawah kertas yang disobek.
class _FmsTornEdge extends CustomClipper<Path> {
  const _FmsTornEdge();

  @override
  Path getClip(Size size) {
    const int teeth = 12;
    final double step = size.width / teeth;
    final Path path = Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - 7);
    for (int i = teeth; i > 0; i--) {
      path
        ..lineTo((i - 0.5) * step, size.height)
        ..lineTo((i - 1) * step, size.height - 7);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_FmsTornEdge old) => false;
}
