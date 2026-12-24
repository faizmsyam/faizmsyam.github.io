import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

enum FmsDeviceKind { browser, phone, tablet }

/// Bingkai browser, HP, atau tablet untuk gambar maupun layar asli.
class FmsDevice extends StatelessWidget {
  const FmsDevice({
    super.key,
    required this.child,
    this.kind = FmsDeviceKind.phone,
    this.url = '',
  });

  final Widget child;
  final FmsDeviceKind kind;

  /// Alamat di bilah browser.
  final String url;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final Widget screen = Material(
      color: c.surface,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: c.onSurface, fontSize: fms.text - 2),
        child: SizedBox.expand(child: child),
      ),
    );
    return AspectRatio(
      aspectRatio: switch (kind) {
        FmsDeviceKind.browser => 16 / 10.5,
        FmsDeviceKind.phone => 9 / 18.6,
        FmsDeviceKind.tablet => 4 / 3,
      },
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double w = box.maxWidth;
          if (kind == FmsDeviceKind.browser) {
            final BorderRadius corner = BorderRadius.circular(fms.by(12, 8));
            return DecoratedBox(
              decoration: BoxDecoration(
                color: c.surfaceContainerHighest,
                borderRadius: corner,
                border: Border.all(
                  color: c.outlineVariant,
                  width: fms.line,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
                boxShadow: fms.lift(),
              ),
              child: ClipRRect(
                borderRadius: corner,
                child: Column(
                  children: [
                    SizedBox(
                      height: 34,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        child: Row(
                          spacing: 6,
                          children: [
                            for (int i = 0; i < 3; i++)
                              CircleAvatar(
                                radius: 5,
                                backgroundColor: fms.edge(c),
                              ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Container(
                                height: 22,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: c.surface,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  url,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: c.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(child: screen),
                  ],
                ),
              ),
            );
          }
          final bool phone = kind == FmsDeviceKind.phone;
          final double pad = phone ? w * 0.034 : 13;
          final double corner = phone ? w * 0.14 : 24;
          return Container(
            padding: EdgeInsets.all(pad),
            decoration: BoxDecoration(
              color: c.onSurface,
              borderRadius: BorderRadius.circular(corner),
              boxShadow: fms.lift(),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(corner - pad),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  screen,
                  if (phone)
                    Container(
                      width: w * 0.34,
                      height: w * 0.075,
                      margin: EdgeInsets.only(top: w * 0.03),
                      decoration: BoxDecoration(
                        color: c.onSurface,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Dua bingkai bertumpuk. Ketuk yang di belakang untuk membawanya ke depan.
class FmsDevicePair extends StatefulWidget {
  const FmsDevicePair({super.key, required this.back, required this.front});

  /// Bingkai besar, biasanya browser.
  final FmsDevice back;

  /// Bingkai kecil, biasanya HP.
  final FmsDevice front;

  @override
  State<FmsDevicePair> createState() => _FmsDevicePairState();
}

class _FmsDevicePairState extends State<FmsDevicePair> {
  bool _swapped = false;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double wide = box.maxWidth * 0.86;
          final double small = (box.maxWidth * 0.27).clamp(128, 200);
          // On a narrow screen the phone is the taller one of the two.
          final double rise =
              math.max(0, small * 18.6 / 9 - wide * 10.5 / 16 - 30) / 2;
          Widget device(FmsDevice child, {required bool main}) {
            final bool behind = main != _swapped;
            return AnimatedPositioned(
              key: ValueKey<bool>(main),
              duration: fms.time(520),
              curve: fms.spring,
              left: main ? (_swapped ? 10 : 0) : null,
              right: main ? null : (_swapped ? 14 : 0),
              top: main ? (_swapped ? 8 : 0) + rise : null,
              bottom: main ? null : (_swapped ? 16 : 0),
              width: main ? wide : small,
              child: AnimatedScale(
                duration: fms.time(520),
                curve: fms.spring,
                scale: main ? (_swapped ? 1.03 : 1) : (_swapped ? 0.93 : 1),
                child: AnimatedRotation(
                  duration: fms.time(520),
                  curve: fms.spring,
                  turns: !main && _swapped && fms.lively ? 3 / 360 : 0,
                  child: Semantics(
                    button: behind,
                    hint: behind
                        ? fms.say('Bawa ke depan', 'Bring to front')
                        : null,
                    child: GestureDetector(
                      onTap: behind
                          ? () => setState(() => _swapped = !_swapped)
                          : null,
                      child: AbsorbPointer(absorbing: behind, child: child),
                    ),
                  ),
                ),
              ),
            );
          }

          final double tall = wide * 10.5 / 16;
          final Widget big = device(widget.back, main: true);
          final Widget little = device(widget.front, main: false);
          return SizedBox(
            height: math.max(tall + 30, small * 18.6 / 9),
            child: Stack(
              clipBehavior: Clip.none,
              children: _swapped ? [little, big] : [big, little],
            ),
          );
        },
      ),
    );
  }
}
