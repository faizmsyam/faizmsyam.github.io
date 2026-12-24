import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Ukuran layar, sama dengan kelas di Web: `md:` mulai 768 px.
enum FmsScreen {
  sm(640),
  md(768),
  lg(1024),
  xl(1280),
  xxl(1536);

  const FmsScreen(this.width);

  final double width;
}

extension FmsScreenContext on BuildContext {
  /// `if (context.up(FmsScreen.md))` sama dengan menulis `md:` di Web.
  bool up(FmsScreen screen) => MediaQuery.sizeOf(this).width >= screen.width;

  /// Satu nilai per ukuran layar: `context.at(1, md: 2, lg: 3)`.
  T at<T>(T base, {T? sm, T? md, T? lg, T? xl}) {
    if (xl != null && up(FmsScreen.xl)) return xl;
    if (lg != null && up(FmsScreen.lg)) return lg;
    if (md != null && up(FmsScreen.md)) return md;
    if (sm != null && up(FmsScreen.sm)) return sm;
    return base;
  }

  /// Jarak dalam piksel: `context.space(4)` adalah 16 px.
  double space(double steps) => FmsTokens.of(this).space * steps;
}

/// Kelas utilitas Web dalam bentuk method. `mb-4` menjadi `.mb(4)`, dengan
/// langkah yang sama dari [FmsTokens.space].
///
/// Ditulis dari dalam ke luar, jadi padding sebelum latar dan margin sesudahnya:
/// `Text('Halo').p(4).bg(warna).rounded().mb(4)`.
extension FmsUtilities on Widget {
  Widget p(double n) =>
      _FmsSpace(start: n, top: n, end: n, bottom: n, child: this);
  Widget px(double n) => _FmsSpace(start: n, end: n, child: this);
  Widget py(double n) => _FmsSpace(top: n, bottom: n, child: this);
  Widget pt(double n) => _FmsSpace(top: n, child: this);
  Widget pb(double n) => _FmsSpace(bottom: n, child: this);
  Widget ps(double n) => _FmsSpace(start: n, child: this);
  Widget pe(double n) => _FmsSpace(end: n, child: this);

  /// Margin sama dengan padding, hanya ditulis setelah latarnya.
  Widget m(double n) => p(n);
  Widget mx(double n) => px(n);
  Widget my(double n) => py(n);
  Widget mt(double n) => pt(n);
  Widget mb(double n) => pb(n);
  Widget ms(double n) => ps(n);
  Widget me(double n) => pe(n);

  /// Ukuran dalam langkah: `.w(20)` adalah 80 px.
  Widget w(double n) => _FmsSize(width: n, child: this);
  Widget h(double n) => _FmsSize(height: n, child: this);
  Widget size(double n) => _FmsSize(width: n, height: n, child: this);
  Widget wFull() => SizedBox(width: double.infinity, child: this);

  /// Lebar maksimum dalam piksel, seperti `max-w-[480px]`.
  Widget maxW(double px) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: px),
    child: this,
  );

  Widget center() => Center(child: this);
  Widget alignStart() =>
      Align(alignment: AlignmentDirectional.centerStart, child: this);
  Widget alignEnd() =>
      Align(alignment: AlignmentDirectional.centerEnd, child: this);

  /// Mengisi sisa tempat di Row atau Column, seperti `flex-1`.
  Widget expanded([int flex = 1]) => Expanded(flex: flex, child: this);

  Widget bg(Color color) => ColoredBox(color: color, child: this);

  /// Sudut tumpul. Kosong berarti mengikuti rounded tema.
  Widget rounded([double? radius]) => _FmsRound(radius: radius, child: this);
  Widget roundedFull() =>
      ClipRRect(borderRadius: BorderRadius.circular(999), child: this);

  /// Latar, garis, sudut, dan bayangan sekaligus, seperti
  /// `bg-surface border rounded shadow`.
  Widget box({
    Color? color,
    double? radius,
    bool border = true,
    double shadow = 0,
  }) => _FmsBox(
    color: color,
    radius: radius,
    border: border,
    shadow: shadow,
    child: this,
  );

  Widget opacity(double value) => Opacity(opacity: value, child: this);

  /// Tampil mulai ukuran layar ini, seperti `d-none d-md-block`.
  Widget showFrom(FmsScreen screen) =>
      _FmsShow(screen: screen, from: true, child: this);

  /// Hilang mulai ukuran layar ini, seperti `d-md-none`.
  Widget hideFrom(FmsScreen screen) =>
      _FmsShow(screen: screen, from: false, child: this);

  /// Ukuran huruf, dihitung dari ukuran dasar tema. Berlaku untuk semua [Text]
  /// di dalamnya yang tidak punya gaya sendiri.
  Widget textXs() => _FmsText(more: -4, child: this);
  Widget textSm() => _FmsText(more: -2, child: this);
  Widget textLg() => _FmsText(more: 2, child: this);
  Widget textXl() => _FmsText(more: 4, child: this);
  Widget text2xl() => _FmsText(more: 8, child: this);
  Widget text3xl() => _FmsText(more: 14, child: this);
  Widget text4xl() => _FmsText(more: 20, child: this);

  /// Tebal huruf dari tema, jadi Corporate lebih tipis dari Global.
  Widget semibold() => _FmsText(weight: _FmsWeight.semi, child: this);
  Widget bold() => _FmsText(weight: _FmsWeight.bold, child: this);
  Widget heavy() => _FmsText(weight: _FmsWeight.heavy, child: this);

  /// Warna teks pendukung, seperti `text-muted`.
  Widget muted() => _FmsText(muted: true, child: this);
  Widget textColor(Color color) => _FmsText(color: color, child: this);
  Widget textCenter() => _FmsText(align: TextAlign.center, child: this);
}

class _FmsSpace extends StatelessWidget {
  const _FmsSpace({
    this.start = 0,
    this.top = 0,
    this.end = 0,
    this.bottom = 0,
    required this.child,
  });

  final double start;
  final double top;
  final double end;
  final double bottom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double step = FmsTokens.of(context).space;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        start * step,
        top * step,
        end * step,
        bottom * step,
      ),
      child: child,
    );
  }
}

class _FmsSize extends StatelessWidget {
  const _FmsSize({this.width, this.height, required this.child});

  final double? width;
  final double? height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double step = FmsTokens.of(context).space;
    return SizedBox(
      width: width == null ? null : width! * step,
      height: height == null ? null : height! * step,
      child: child,
    );
  }
}

class _FmsRound extends StatelessWidget {
  const _FmsRound({this.radius, required this.child});

  final double? radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius ?? FmsTokens.of(context).radius),
    child: child,
  );
}

class _FmsBox extends StatelessWidget {
  const _FmsBox({
    this.color,
    this.radius,
    required this.border,
    required this.shadow,
    required this.child,
  });

  final Color? color;
  final double? radius;
  final bool border;
  final double shadow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final BorderRadius corner = BorderRadius.circular(radius ?? fms.boxRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: corner,
        boxShadow: shadow > 0 ? fms.lift(shadow) : null,
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: corner,
          border: border && fms.line > 0
              ? Border.all(color: c.outlineVariant, width: fms.line)
              : null,
        ),
        child: ClipRRect(borderRadius: corner, child: child),
      ),
    );
  }
}

class _FmsShow extends StatelessWidget {
  const _FmsShow({
    required this.screen,
    required this.from,
    required this.child,
  });

  final FmsScreen screen;
  final bool from;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      context.up(screen) == from ? child : const SizedBox.shrink();
}

enum _FmsWeight { semi, bold, heavy }

class _FmsText extends StatelessWidget {
  const _FmsText({
    this.more,
    this.weight,
    this.color,
    this.muted = false,
    this.align,
    required this.child,
  });

  final double? more;
  final _FmsWeight? weight;
  final Color? color;
  final bool muted;
  final TextAlign? align;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    return DefaultTextStyle.merge(
      textAlign: align,
      style: TextStyle(
        fontSize: more == null ? null : fms.text + more!,
        fontWeight: switch (weight) {
          _FmsWeight.semi => fms.semi,
          _FmsWeight.bold => fms.bold,
          _FmsWeight.heavy => fms.heavy,
          null => null,
        },
        color: muted ? Theme.of(context).colorScheme.onSurfaceVariant : color,
      ),
      child: child,
    );
  }
}

/// Jarak kosong di dalam Row atau Column: `FmsGap(4)` adalah 16 px.
class FmsGap extends StatelessWidget {
  const FmsGap(this.steps, {super.key});

  final double steps;

  @override
  Widget build(BuildContext context) =>
      SizedBox.square(dimension: context.space(steps));
}

/// Susunan ke bawah dengan jarak rata, seperti `vstack gap-4`.
class FmsVStack extends StatelessWidget {
  const FmsVStack({
    super.key,
    this.gap = 4,
    this.align = CrossAxisAlignment.stretch,
    required this.children,
  });

  final double gap;
  final CrossAxisAlignment align;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: align,
    spacing: context.space(gap),
    children: children,
  );
}

/// Susunan mendatar dengan jarak rata, seperti `hstack gap-2`.
class FmsHStack extends StatelessWidget {
  const FmsHStack({
    super.key,
    this.gap = 2,
    this.justify = MainAxisAlignment.start,
    this.align = CrossAxisAlignment.center,
    required this.children,
  });

  final double gap;
  final MainAxisAlignment justify;
  final CrossAxisAlignment align;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: justify,
    crossAxisAlignment: align,
    spacing: context.space(gap),
    children: children,
  );
}

/// Turun baris kalau tidak muat, seperti `layout-cluster`.
class FmsCluster extends StatelessWidget {
  const FmsCluster({super.key, this.gap = 2, required this.children});

  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: context.space(gap),
    runSpacing: context.space(gap),
    children: children,
  );
}

/// Pembungkus halaman yang berhenti melebar, seperti `container`.
class FmsContainer extends StatelessWidget {
  const FmsContainer({super.key, this.maxWidth, required this.child});

  /// Kosong berarti mengikuti ukuran layar terbesar yang sudah terlewati.
  final double? maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    double limit = double.infinity;
    for (final FmsScreen screen in FmsScreen.values) {
      if (context.up(screen)) limit = screen.width;
    }
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: child.px(4).maxW(maxWidth ?? limit),
    );
  }
}

/// Satu kolom di [FmsCols]. Lebarnya 1 sampai 12, per ukuran layar.
@immutable
class FmsCol {
  const FmsCol({
    this.span,
    this.sm,
    this.md,
    this.lg,
    this.xl,
    this.offset = 0,
    required this.child,
  });

  /// Lebar di layar terkecil, seperti `col-12`. Kosong berarti membagi sisa
  /// tempat dengan kolom kosong lainnya, seperti `col`.
  final int? span;
  final int? sm;
  final int? md;
  final int? lg;
  final int? xl;

  /// Kolom kosong di sebelah kiri, seperti `offset-2`.
  final int offset;
  final Widget child;
}

/// Grid 12 kolom, seperti `row` dan `col-md-6` di Web.
///
/// ```dart
/// FmsCols(children: [
///   FmsCol(span: 12, md: 8, child: isi),
///   FmsCol(span: 12, md: 4, child: samping),
/// ])
/// ```
class FmsCols extends StatelessWidget {
  const FmsCols({
    super.key,
    this.gap = 6,
    this.stretch = false,
    required this.children,
  });

  /// Jarak antar kolom dan baris, dalam langkah.
  final double gap;

  /// Menyamakan tinggi kolom di satu baris. Isinya tidak boleh memakai
  /// LayoutBuilder.
  final bool stretch;
  final List<FmsCol> children;

  @override
  Widget build(BuildContext context) {
    final double space = context.space(gap);
    int? spanOf(FmsCol col) => context
        .at<int?>(col.span, sm: col.sm, md: col.md, lg: col.lg, xl: col.xl)
        ?.clamp(1, 12);

    final List<List<FmsCol>> rows = <List<FmsCol>>[];
    int used = 13;
    for (final FmsCol col in children) {
      final int size = (spanOf(col) ?? 1) + col.offset;
      if (used + size > 12) {
        rows.add(<FmsCol>[]);
        used = 0;
      }
      rows.last.add(col);
      used += size;
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        // Satu dari dua belas bagian, sudah termasuk satu jarak.
        final double part = (box.maxWidth + space) / 12;
        Widget line(List<FmsCol> row) {
          int fixed = 0;
          int open = 0;
          for (final FmsCol col in row) {
            final int? span = spanOf(col);
            fixed += (span ?? 0) + col.offset;
            if (span == null) open++;
          }
          final double share = open == 0 ? 0 : (12 - fixed) / open;
          final Widget cells = Row(
            crossAxisAlignment: stretch
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.start,
            spacing: space,
            children: <Widget>[
              for (final FmsCol col in row)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: part * col.offset),
                  child: SizedBox(
                    width: part * (spanOf(col) ?? share) - space,
                    child: col.child,
                  ),
                ),
            ],
          );
          return stretch ? IntrinsicHeight(child: cells) : cells;
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: space,
          children: <Widget>[for (final List<FmsCol> row in rows) line(row)],
        );
      },
    );
  }
}
