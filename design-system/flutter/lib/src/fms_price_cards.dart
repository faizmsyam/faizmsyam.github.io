import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu paket di [FmsPricing].
@immutable
class FmsPlan {
  const FmsPlan({
    required this.name,
    required this.month,
    required this.year,
    required this.action,
    this.note,
    this.features = const [],
    this.best = false,
  });

  final String name;
  final String? note;

  /// Harga per bulan kalau dibayar bulanan. 0 berarti gratis.
  final int month;

  /// Harga per bulan kalau dibayar setahun.
  final int year;
  final List<String> features;

  /// Teks tombolnya.
  final String action;

  /// Paket yang disarankan. Cukup satu.
  final bool best;
}

/// Paket berdampingan dengan pilihan bulanan atau tahunan.
class FmsPricing extends StatefulWidget {
  const FmsPricing({super.key, required this.plans, this.onPick});

  final List<FmsPlan> plans;

  /// Paket yang dipilih, dan true kalau dibayar tahunan.
  final void Function(FmsPlan plan, bool yearly)? onPick;

  @override
  State<FmsPricing> createState() => _FmsPricingState();
}

class _FmsPricingState extends State<FmsPricing> {
  bool _yearly = false;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;

    Widget choice(String label, bool yearly) {
      final bool on = _yearly == yearly;
      return Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        child: InkWell(
          onTap: () => setState(() => _yearly = yearly),
          borderRadius: BorderRadius.circular(fms.buttonRadius),
          child: AnimatedContainer(
            duration: fms.time(200),
            height: fms.buttonHeight - fms.by(6, 8),
            padding: EdgeInsets.symmetric(horizontal: fms.buttonPad - 5),
            decoration: BoxDecoration(
              color: on ? fms.by(c.onSurface, c.surface) : Colors.transparent,
              borderRadius: BorderRadius.circular(fms.buttonRadius),
              border: on && fms.corporate
                  ? Border.all(color: c.outlineVariant)
                  : null,
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: TextStyle(
                  color: on
                      ? fms.by(c.surface, c.onSurface)
                      : c.onSurfaceVariant,
                  fontSize: fms.by(fms.text, fms.text - 1),
                  fontWeight: on ? fms.semi : fms.by(fms.semi, FontWeight.w400),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 18,
      children: [
        Container(
          padding: EdgeInsets.all(fms.by(4, 3)),
          decoration: BoxDecoration(
            color: c.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(fms.buttonRadius + 4),
          ),
          child: Wrap(
            alignment: WrapAlignment.center,
            children: [
              choice(fms.say('Bulanan', 'Monthly'), false),
              choice(
                fms.say('Tahunan, hemat 2 bulan', 'Yearly, 2 months free'),
                true,
              ),
            ],
          ),
        ),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final double gap = fms.gap;
            final int count = widget.plans.length;
            final bool side = box.maxWidth >= 200 * count + gap * (count - 1);
            final List<Widget> cards = [
              for (final FmsPlan plan in widget.plans)
                _card(context, plan, side),
            ];
            return side
                ? IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: gap,
                      children: [
                        for (final Widget card in cards) Expanded(child: card),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap,
                    children: cards,
                  );
          },
        ),
      ],
    );
  }

  Widget _card(BuildContext context, FmsPlan plan, bool side) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool loud = plan.best && !fms.corporate;
    final Color front = loud ? c.onPrimary : c.onSurface;
    final Color soft = loud ? front : c.onSurfaceVariant;
    final int value = _yearly ? plan.year : plan.month;
    String money(int v) => '${fms.say('Rp', 'IDR')} ${fms.number(v)}';
    final String price = value == 0 ? fms.say('Gratis', 'Free') : money(value);
    return Container(
      padding: EdgeInsets.all(fms.boxPad + fms.by(2, 0)),
      decoration: BoxDecoration(
        color: loud ? c.primary : fms.by(c.surfaceContainerHighest, c.surface),
        borderRadius: BorderRadius.circular(fms.boxRadius),
        border: fms.corporate
            ? Border.all(
                color: plan.best ? c.primary : c.outlineVariant,
                width: plan.best ? 2 : 1,
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            plan.name,
            style: TextStyle(
              color: front,
              fontSize: fms.by(fms.text * 1.3, fms.text + 1),
              fontWeight: fms.by(fms.heavy, fms.semi),
            ),
          ),
          if (plan.note != null)
            Text(
              plan.note!,
              style: TextStyle(
                color: soft,
                fontSize: fms.text - fms.by(1, 2),
                height: 1.5,
              ),
            ),
          const SizedBox(height: 14),
          Semantics(
            label: price,
            excludeSemantics: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: _FmsReels(
                price,
                style: TextStyle(
                  color: front,
                  fontSize: fms.text * fms.by(1.9, 1.6),
                  height: 1.25,
                  letterSpacing: -0.4,
                  fontWeight: fms.by(fms.heavy, fms.semi),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          Text(
            value == 0
                ? fms.say('Tanpa batas waktu', 'No time limit')
                : _yearly
                ? fms.say(
                    'per bulan, ditagih ${money(value * 12)} setahun',
                    'per month, ${money(value * 12)} billed yearly',
                  )
                : fms.say('per bulan', 'per month'),
            style: TextStyle(color: soft, fontSize: fms.text - 2, height: 1.5),
          ),
          const SizedBox(height: 14),
          for (final String feature in plan.features)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Icon(
                    Icons.check_rounded,
                    size: fms.by(20, 17),
                    color: loud ? front : fms.by(front, c.onPrimaryContainer),
                  ),
                  Expanded(
                    child: Text(
                      feature,
                      style: TextStyle(
                        color: front,
                        fontSize: fms.by(fms.text, fms.text - 1),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (side) const Spacer(),
          const SizedBox(height: 11),
          FilledButton(
            onPressed: () => widget.onPick?.call(plan, _yearly),
            style: FilledButton.styleFrom(
              minimumSize: Size(0, fms.buttonHeight),
              backgroundColor: loud
                  ? c.onPrimary
                  : plan.best
                  ? c.primary
                  : c.surface,
              foregroundColor: loud
                  ? c.primary
                  : plan.best
                  ? c.onPrimary
                  : c.onSurface,
              side: fms.corporate && !plan.best
                  ? BorderSide(color: c.outlineVariant)
                  : null,
              textStyle: TextStyle(
                fontSize: fms.by(fms.text, fms.text - 1),
                fontWeight: fms.bold,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(fms.buttonRadius),
              ),
            ),
            child: Text(plan.action, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

/// Teks yang angkanya berputar satu per satu ke nilai baru.
class _FmsReels extends StatelessWidget {
  const _FmsReels(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final double height =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < text.length; i++)
          if (int.tryParse(text[i]) case final int digit)
            // Counted from the right, so the ones stay the ones.
            TweenAnimationBuilder<double>(
              key: ValueKey<int>(text.length - i),
              tween: Tween<double>(begin: 0, end: digit.toDouble()),
              duration: fms.time(
                560 + (fms.lively ? (text.length - i) * 60 : 0),
              ),
              curve: fms.spring,
              builder: (BuildContext context, double at, Widget? _) {
                final int low = at.floor();
                return ClipRect(
                  child: SizedBox(
                    height: height,
                    child: Stack(
                      children: [
                        Text(
                          '0',
                          style: style.copyWith(color: Colors.transparent),
                        ),
                        for (final int n in [low, low + 1])
                          Transform.translate(
                            offset: Offset(0, (n - at) * height),
                            child: Text('${(n + 10) % 10}', style: style),
                          ),
                      ],
                    ),
                  ),
                );
              },
            )
          else
            Text(text[i], style: style),
      ],
    );
  }
}
