import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu baris di [FmsInvoiceScreen].
@immutable
class FmsBillLine {
  const FmsBillLine(this.name, this.count, this.price);

  final String name;
  final int count;

  /// Harga satuan.
  final int price;
}

/// Faktur yang menghitung sendiri subtotal, pajak, dan totalnya.
class FmsInvoiceScreen extends StatefulWidget {
  const FmsInvoiceScreen({
    super.key,
    required this.from,
    required this.to,
    required this.number,
    required this.date,
    required this.lines,
    this.due,
    this.tax = 0,
    this.note,
    this.paid = false,
    this.onPaid,
    this.onShare,
  });

  /// Nama penerbit, lalu alamat dan kontaknya.
  final List<String> from;
  final List<String> to;
  final String number;
  final String date;
  final String? due;
  final List<FmsBillLine> lines;

  /// Persen pajak. 0 berarti tidak ada.
  final double tax;

  /// Catatan cara bayar di bawah total.
  final String? note;
  final bool paid;
  final ValueChanged<bool>? onPaid;
  final VoidCallback? onShare;

  @override
  State<FmsInvoiceScreen> createState() => _FmsInvoiceScreenState();
}

class _FmsInvoiceScreenState extends State<FmsInvoiceScreen>
    with SingleTickerProviderStateMixin {
  late bool _paid = widget.paid;
  late final AnimationController _fall = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: widget.paid ? 1 : 0,
  );

  @override
  void dispose() {
    _fall.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _paid = !_paid);
    final bool still = MediaQuery.disableAnimationsOf(context);
    if (!_paid) {
      _fall.value = 0;
    } else if (still) {
      _fall.value = 1;
    } else {
      _fall.forward(from: 0);
    }
    widget.onPaid?.call(_paid);
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return ColoredBox(
      color: c.surfaceContainerHighest,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) => Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: box.maxWidth,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      spacing: 14,
                      children: [
                        _paper(context, box.maxWidth),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            FilledButton(
                              onPressed: _toggle,
                              child: Text(
                                _paid
                                    ? fms.say('Batalkan lunas', 'Undo')
                                    : fms.say('Tandai lunas', 'Mark as paid'),
                              ),
                            ),
                            if (widget.onShare != null)
                              FilledButton(
                                onPressed: widget.onShare,
                                style: FilledButton.styleFrom(
                                  backgroundColor: c.surface,
                                  foregroundColor: c.onSurface,
                                  side: fms.corporate
                                      ? BorderSide(color: c.outlineVariant)
                                      : null,
                                ),
                                child: Text(fms.say('Bagikan', 'Share')),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _paper(BuildContext context, double width) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool narrow = width < 480;
    final TextStyle body = TextStyle(
      color: c.onSurface,
      fontSize: fms.by(fms.text, fms.text - 1),
      height: 1.5,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final TextStyle soft = body.copyWith(
      color: c.onSurfaceVariant,
      fontSize: fms.text - 1,
    );
    final TextStyle strong = body.copyWith(
      fontSize: fms.text * fms.by(1.3, 1.15),
      fontWeight: fms.by(fms.heavy, fms.semi),
    );
    final double sum = widget.lines.fold(
      0,
      (double s, FmsBillLine l) => s + l.count * l.price,
    );
    final double tax = sum * widget.tax / 100;

    Widget line(
      Widget first,
      String count,
      String price,
      String total,
      TextStyle style, {
      bool rule = true,
    }) => Container(
      padding: EdgeInsets.symmetric(vertical: fms.by(11, 9)),
      decoration: BoxDecoration(
        border: rule
            ? Border(bottom: BorderSide(color: c.outlineVariant))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Expanded(child: first),
          if (!narrow) ...[
            SizedBox(
              width: 62,
              child: Text(count, textAlign: TextAlign.right, style: style),
            ),
            SizedBox(
              width: 82,
              child: Text(price, textAlign: TextAlign.right, style: style),
            ),
          ],
          SizedBox(
            width: 96,
            child: Text(total, textAlign: TextAlign.right, style: style),
          ),
        ],
      ),
    );

    Widget total(String label, String value, TextStyle style) => Padding(
      padding: EdgeInsets.symmetric(vertical: fms.by(6, 4)),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );

    final Widget sheet = Container(
      width: double.infinity,
      padding: EdgeInsets.all((width * 0.06).clamp(18, 48)),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(fms.boxRadius),
        border: fms.corporate ? Border.all(color: c.outlineVariant) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 20,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.from.first, style: strong),
                    for (final String t in widget.from.skip(1))
                      Text(t, style: soft),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    fms.say('Faktur', 'Invoice'),
                    style: strong.copyWith(color: c.onPrimaryContainer),
                  ),
                  Text(widget.number, style: soft),
                  Text(widget.date, style: soft),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 28,
            runSpacing: 12,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fms.say('Untuk', 'Billed to'),
                    style: soft.copyWith(fontSize: fms.text - 2),
                  ),
                  for (final String t in widget.to)
                    Text(t, style: body.copyWith(fontWeight: fms.semi)),
                ],
              ),
              if (widget.due != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fms.say('Jatuh tempo', 'Due'),
                      style: soft.copyWith(fontSize: fms.text - 2),
                    ),
                    Text(
                      widget.due!,
                      style: body.copyWith(fontWeight: fms.semi),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          line(
            Text(
              fms.say('Pesanan', 'Item'),
              style: soft.copyWith(fontWeight: fms.semi),
            ),
            fms.say('Jumlah', 'Qty'),
            fms.say('Harga', 'Price'),
            'Total',
            soft.copyWith(fontWeight: fms.semi),
          ),
          for (final FmsBillLine l in widget.lines)
            line(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.name, style: body),
                  if (narrow)
                    Text(
                      '${fms.number(l.price)} × ${fms.number(l.count)}',
                      style: soft.copyWith(fontSize: fms.text - 2),
                    ),
                ],
              ),
              fms.number(l.count),
              fms.number(l.price),
              fms.number(l.count * l.price),
              body,
            ),
          const SizedBox(height: 10),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                children: [
                  total('Subtotal', fms.number(sum), body),
                  if (widget.tax > 0)
                    total(
                      '${fms.say('Pajak', 'Tax')} ${fms.number(widget.tax, decimals: 1)}%',
                      fms.number(tax),
                      body,
                    ),
                  total(
                    'Total',
                    '${fms.say('Rp', 'IDR')} ${fms.number(sum + tax)}',
                    strong,
                  ),
                ],
              ),
              // The stamp lands on the empty part between label and amount.
              if (_paid)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment(narrow ? 0 : -0.16, -0.4),
                    child: _stamp(context, narrow),
                  ),
                ),
            ],
          ),
          if (widget.note != null)
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Text(widget.note!, style: soft),
            ),
        ],
      ),
    );

    // The rubber stamp comes down, and the paper feels it.
    return AnimatedBuilder(
      animation: _fall,
      builder: (BuildContext context, Widget? child) => Transform.translate(
        offset: Offset(
          0,
          fms.lively && _fall.value > 0.82 && _fall.value < 1 ? 5 : 0,
        ),
        child: child,
      ),
      child: sheet,
    );
  }

  Widget _stamp(BuildContext context, bool narrow) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color ok = FmsTone.ok.of(c);
    final Widget mark = Semantics(
      liveRegion: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: fms.by(18, 14),
          vertical: fms.by(4, 3),
        ),
        decoration: BoxDecoration(
          color: fms.by(null, c.surface),
          border: Border.all(color: ok, width: fms.by(narrow ? 4 : 5, 2)),
          borderRadius: BorderRadius.circular(fms.by(10, 6)),
        ),
        child: Text(
          fms.say('LUNAS', 'PAID'),
          style: TextStyle(
            color: ok,
            fontSize: fms.by(narrow ? 26 : 34, 20),
            height: 1.2,
            letterSpacing: 1.2,
            fontWeight: fms.by(fms.heavy, fms.semi),
          ),
        ),
      ),
    );
    return AnimatedBuilder(
      animation: _fall,
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeInCubic.transform(_fall.value);
        return Opacity(
          opacity: t * fms.by(0.82, 1),
          child: Transform.rotate(
            angle: fms.lively ? -0.19 + (1 - t) * 0.16 : 0,
            child: Transform.scale(
              scale: fms.lively ? 1 + (1 - t) * 1.6 : 1,
              child: child,
            ),
          ),
        );
      },
      child: mark,
    );
  }
}
