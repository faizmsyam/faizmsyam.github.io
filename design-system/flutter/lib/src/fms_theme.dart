// FMS Design System v2.1.0 | MIT License | (c) 2026 FMS Projects
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Dua gaya: Global yang penuh warna dan bergerak lincah, Corporate yang bersih dan padat.
enum FmsStyle { global, corporate }

/// Ukuran, sudut, garis, dan gerak yang dipakai semua widget FMS.
///
/// Seluruh aplikasi: `FmsTheme.light(tokens: const FmsTokens(buttonPad: 28))`.
/// Satu bagian: bungkus dengan `FmsScope(tokens: ..., child: ...)`.
@immutable
class FmsTokens extends ThemeExtension<FmsTokens> {
  const FmsTokens({
    this.style = FmsStyle.global,
    this.radius = 14,
    this.buttonHeight = 48,
    this.buttonPad = 22,
    this.fieldHeight = 56,
    this.fieldPad = 17,
    this.outlined = false,
    this.labelInside = true,
    this.boxPad = 18,
    this.line = 2,
    this.shadow = 1,
    this.cellHeight = 50,
    this.cellPad = 16,
    this.control = 28,
    this.chipHeight = 44,
    this.text = 16,
    this.gap = 10,
    this.space = 4,
    this.lively = true,
    this.duration = const Duration(milliseconds: 450),
    this.spring = const Cubic(0.34, 1.55, 0.64, 1),
    this.heavy = FontWeight.w800,
    this.bold = FontWeight.w700,
    this.semi = FontWeight.w600,
    this.edgeLight = const Color(0xFF8E8575),
    this.edgeDark = const Color(0xFF8B7E69),
    this.english = false,
    double? buttonRadius,
    double? fieldRadius,
    double? boxRadius,
    double? smallRadius,
  }) : _buttonRadius = buttonRadius,
       _fieldRadius = fieldRadius,
       _boxRadius = boxRadius,
       _smallRadius = smallRadius;

  /// Gaya Corporate. Ubah sebagian nilainya lewat `.copyWith()`.
  const FmsTokens.corporate()
    : this(
        style: FmsStyle.corporate,
        radius: 6,
        buttonHeight: 40,
        buttonPad: 16,
        fieldHeight: 40,
        fieldPad: 12,
        outlined: true,
        labelInside: false,
        boxPad: 16,
        line: 1,
        shadow: 0.6,
        cellHeight: 40,
        cellPad: 12,
        control: 18,
        chipHeight: 32,
        text: 15,
        gap: 8,
        space: 4,
        lively: false,
        duration: const Duration(milliseconds: 180),
        spring: const Cubic(0.2, 0, 0, 1),
        heavy: FontWeight.w600,
        bold: FontWeight.w600,
        semi: FontWeight.w500,
        edgeLight: const Color(0xFF83868B),
        edgeDark: const Color(0xFF7D8086),
        english: false,
      );

  /// Token yang berlaku di [context]. Tanpa tema FMS, nilainya gaya Global.
  static FmsTokens of(BuildContext context) =>
      Theme.of(context).extension<FmsTokens>() ?? const FmsTokens();

  /// Global atau Corporate.
  final FmsStyle style;

  /// Sudut dasar. Sudut tombol, kolom, kotak, dan chip mengikutinya kalau tidak diisi.
  final double radius;

  /// Tinggi dan padding tombol.
  final double buttonHeight;
  final double buttonPad;

  /// Tinggi dan padding kolom isian.
  final double fieldHeight;
  final double fieldPad;

  /// Kolom isian bergaris, bukan terisi warna.
  final bool outlined;

  /// Label di dalam kolom, bukan di atasnya.
  final bool labelInside;

  /// Padding kartu dan dialog.
  final double boxPad;

  /// Tebal garis.
  final double line;

  /// Kekuatan bayangan, 0 sampai 2.
  final double shadow;

  /// Tinggi baris tabel dan daftar.
  final double cellHeight;
  final double cellPad;

  /// Ukuran checkbox dan radio.
  final double control;
  final double chipHeight;

  /// Ukuran huruf dasar.
  final double text;
  final double gap;

  /// Satu langkah jarak utilitas: `.p(4)` berarti 4 x space, sama dengan `p-4` di Web.
  final double space;

  /// Gerak penuh dengan pantulan dan hiasan. false berarti singkat dan tenang.
  final bool lively;
  final Duration duration;
  final Curve spring;

  /// Tebal huruf judul, tombol, dan label.
  final FontWeight heavy;
  final FontWeight bold;
  final FontWeight semi;

  /// Garis kolom isian di mode terang dan gelap.
  final Color edgeLight;
  final Color edgeDark;

  /// Teks bawaan, nama bulan, dan format angka dalam bahasa Inggris.
  final bool english;
  final double? _buttonRadius;
  final double? _fieldRadius;
  final double? _boxRadius;
  final double? _smallRadius;

  double get buttonRadius => _buttonRadius ?? radius;
  double get fieldRadius => _fieldRadius ?? radius;
  double get boxRadius => _boxRadius ?? radius * 1.5;
  double get smallRadius => _smallRadius ?? radius * 0.6;

  bool get corporate => style == FmsStyle.corporate;

  /// Teks bawaan widget dalam bahasa yang dipilih.
  String say(String indonesia, String english) =>
      this.english ? english : indonesia;

  /// Angka dengan pemisah ribuan: 1.250,5 atau 1,250.5.
  String number(num value, {int decimals = 0}) {
    final List<String> parts = value.abs().toStringAsFixed(decimals).split('.');
    final String whole = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => english ? ',' : '.',
    );
    final String rest = parts.length > 1
        ? parts.last.replaceFirst(RegExp(r'0+$'), '')
        : '';
    return '${value < 0 ? '-' : ''}$whole'
        '${rest.isEmpty ? '' : (english ? '.' : ',')}$rest';
  }

  /// Nilai yang berbeda antara dua gaya, tapi bukan setelan.
  T by<T>(T global, T corporate) => this.corporate ? corporate : global;

  /// Ukuran huruf [size] di gaya Global. Judul besar mengecil di Corporate.
  double font(double size) {
    final double more = size - 16;
    return text + (corporate && more > 0 ? more * 0.4 : more);
  }

  /// Lama gerak: [ms] saat penuh, sekitar setengahnya saat tenang.
  Duration time(int ms) =>
      Duration(milliseconds: lively ? ms : (ms * 0.45).round());

  /// Skala saat ditekan. Gerak tenang tidak mengecil.
  double press(double scale) => lively ? scale : 1;

  Color edge(ColorScheme c) =>
      c.brightness == Brightness.dark ? edgeDark : edgeLight;

  /// Latar dan teks pilihan yang aktif: penuh di Global, lembut di Corporate.
  Color pick(ColorScheme c) => by(c.primary, c.primaryContainer);
  Color onPick(ColorScheme c) => by(c.onPrimary, c.onPrimaryContainer);

  /// Latar kolom isian.
  Color field(ColorScheme c) =>
      outlined ? c.surface : c.surfaceContainerHighest;

  /// Garis kolom isian: samar saat diam, tegas saat [active] atau [error].
  BorderSide fieldSide(
    ColorScheme c, {
    bool active = false,
    bool error = false,
  }) {
    if (error) return BorderSide(color: c.error, width: 2);
    if (active) return BorderSide(color: by(c.onSurface, c.primary), width: 2);
    return outlined ? BorderSide(color: edge(c), width: line) : BorderSide.none;
  }

  /// Ukuran yang cukup untuk jari. Dipakai otomatis di Android dan iOS.
  FmsTokens touch() => copyWith(
    text: math.max(text, 16),
    buttonHeight: math.max(buttonHeight, 44),
    fieldHeight: math.max(fieldHeight, 44),
    cellHeight: math.max(cellHeight, 46),
    chipHeight: math.max(chipHeight, 38),
    control: math.max(control, 22),
  );

  /// Bayangan kotak yang melayang, misalnya menu dan dialog.
  List<BoxShadow> lift([double level = 1]) => shadow == 0
      ? const <BoxShadow>[]
      : <BoxShadow>[
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.16 * (0.4 + shadow * 0.6).clamp(0, 1)),
            blurRadius: 40 * shadow * level,
            offset: Offset(0, 18 * shadow * level),
          ),
        ];

  @override
  FmsTokens copyWith({
    FmsStyle? style,
    double? radius,
    double? buttonHeight,
    double? buttonPad,
    double? fieldHeight,
    double? fieldPad,
    bool? outlined,
    bool? labelInside,
    double? boxPad,
    double? line,
    double? shadow,
    double? cellHeight,
    double? cellPad,
    double? control,
    double? chipHeight,
    double? text,
    double? gap,
    double? space,
    bool? lively,
    Duration? duration,
    Curve? spring,
    FontWeight? heavy,
    FontWeight? bold,
    FontWeight? semi,
    Color? edgeLight,
    Color? edgeDark,
    bool? english,
    double? buttonRadius,
    double? fieldRadius,
    double? boxRadius,
    double? smallRadius,
  }) => FmsTokens(
    style: style ?? this.style,
    radius: radius ?? this.radius,
    buttonHeight: buttonHeight ?? this.buttonHeight,
    buttonPad: buttonPad ?? this.buttonPad,
    fieldHeight: fieldHeight ?? this.fieldHeight,
    fieldPad: fieldPad ?? this.fieldPad,
    outlined: outlined ?? this.outlined,
    labelInside: labelInside ?? this.labelInside,
    boxPad: boxPad ?? this.boxPad,
    line: line ?? this.line,
    shadow: shadow ?? this.shadow,
    cellHeight: cellHeight ?? this.cellHeight,
    cellPad: cellPad ?? this.cellPad,
    control: control ?? this.control,
    chipHeight: chipHeight ?? this.chipHeight,
    text: text ?? this.text,
    gap: gap ?? this.gap,
    space: space ?? this.space,
    lively: lively ?? this.lively,
    duration: duration ?? this.duration,
    spring: spring ?? this.spring,
    heavy: heavy ?? this.heavy,
    bold: bold ?? this.bold,
    semi: semi ?? this.semi,
    edgeLight: edgeLight ?? this.edgeLight,
    edgeDark: edgeDark ?? this.edgeDark,
    english: english ?? this.english,
    buttonRadius: buttonRadius ?? _buttonRadius,
    fieldRadius: fieldRadius ?? _fieldRadius,
    boxRadius: boxRadius ?? _boxRadius,
    smallRadius: smallRadius ?? _smallRadius,
  );

  @override
  FmsTokens lerp(FmsTokens? other, double t) {
    if (other == null) return this;
    return (t < 0.5 ? this : other).copyWith(
      radius: lerpDouble(radius, other.radius, t),
      text: lerpDouble(text, other.text, t),
    );
  }
}

/// Memakai token lain untuk satu bagian layar saja.
class FmsScope extends StatelessWidget {
  const FmsScope({super.key, required this.tokens, required this.child});

  final FmsTokens tokens;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<ThemeExtension<dynamic>> all = theme.extensions.values.toList()
      ..removeWhere((ThemeExtension<dynamic> x) => x is FmsTokens)
      ..add(tokens);
    return Theme(data: theme.copyWith(extensions: all), child: child);
  }
}

/// Tema FMS. Pakai di MaterialApp:
/// `MaterialApp(theme: FmsTheme.light(), darkTheme: FmsTheme.dark())`, atau
/// `FmsTheme.corporate()` dan `FmsTheme.corporate(Brightness.dark)`.
abstract final class FmsTheme {
  /// Daftarkan font-nya di pubspec.yaml. Tanpa itu Flutter memakai font bawaan.
  static const String fontFamily = 'Plus Jakarta Sans';

  static const Color success = Color(0xFF16794A);
  static const Color warning = Color(0xFF9A5700);
  static const Color info = Color(0xFF1D5FB8);

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFFFB800),
    onPrimary: Color(0xFF2F1C00),
    primaryContainer: Color(0xFFFEECCE),
    onPrimaryContainer: Color(0xFF875F00),
    secondary: Color(0xFF241A07),
    onSecondary: Color(0xFFFFFFFF),
    error: Color(0xFFC8232C),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF241A07),
    onSurfaceVariant: Color(0xFF695F4E),
    surfaceContainerHighest: Color(0xFFF9F6F0),
    outline: Color(0xFF695F4E),
    outlineVariant: Color(0xFFE3DDD3),
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFFC527),
    onPrimary: Color(0xFF2F1C00),
    primaryContainer: Color(0xFF483207),
    onPrimaryContainer: Color(0xFFFFC527),
    secondary: Color(0xFFF7F3EC),
    onSecondary: Color(0xFF20180B),
    error: Color(0xFFFF8F87),
    onError: Color(0xFF3A0505),
    surface: Color(0xFF20180B),
    onSurface: Color(0xFFF7F3EC),
    onSurfaceVariant: Color(0xFFB9B0A0),
    surfaceContainerHighest: Color(0xFF2D2413),
    outline: Color(0xFFB9B0A0),
    outlineVariant: Color(0xFF493E2B),
  );

  static const ColorScheme corporateLight = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF1B4B91),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE5EFFF),
    onPrimaryContainer: Color(0xFF1B4B91),
    secondary: Color(0xFF191C21),
    onSecondary: Color(0xFFFFFFFF),
    error: Color(0xFFC8232C),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF191C21),
    onSurfaceVariant: Color(0xFF5D6165),
    surfaceContainerHighest: Color(0xFFF5F6F8),
    outline: Color(0xFF5D6165),
    outlineVariant: Color(0xFFDCDEE1),
  );

  static const ColorScheme corporateDark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8BB8F5),
    onPrimary: Color(0xFF0B2145),
    primaryContainer: Color(0xFF27374F),
    onPrimaryContainer: Color(0xFF8BB8F5),
    secondary: Color(0xFFF2F3F5),
    onSecondary: Color(0xFF171A1D),
    error: Color(0xFFFF8F87),
    onError: Color(0xFF3A0505),
    surface: Color(0xFF171A1D),
    onSurface: Color(0xFFF2F3F5),
    onSurfaceVariant: Color(0xFFAEB1B6),
    surfaceContainerHighest: Color(0xFF23252A),
    outline: Color(0xFFAEB1B6),
    outlineVariant: Color(0xFF3C4045),
  );

  /// [touch] kosong berarti mengikuti perangkat: Android dan iOS memakai target sentuh 44 px.
  static ThemeData light({
    FmsTokens tokens = const FmsTokens(),
    bool? touch,
  }) => _build(lightScheme, tokens, touch);

  static ThemeData dark({FmsTokens tokens = const FmsTokens(), bool? touch}) =>
      _build(darkScheme, tokens, touch);

  static ThemeData corporate([
    Brightness brightness = Brightness.light,
    FmsTokens tokens = const FmsTokens.corporate(),
    bool? touch,
  ]) => _build(
    brightness == Brightness.dark ? corporateDark : corporateLight,
    tokens,
    touch,
  );

  static bool get _onPhone =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  static ThemeData _build(ColorScheme scheme, FmsTokens tokens, bool? touch) {
    final FmsTokens t = touch ?? _onPhone ? tokens.touch() : tokens;
    OutlinedBorder shape(double radius, [BorderSide side = BorderSide.none]) =>
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: side,
        );
    final BorderSide line = BorderSide(
      color: scheme.outlineVariant,
      width: t.line,
    );
    OutlineInputBorder field(BorderSide side) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(t.fieldRadius),
      borderSide: side,
    );
    final TextStyle label = TextStyle(
      fontWeight: t.bold,
      fontSize: t.text - 1,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: scheme.surface,
      // Heights come from the tokens; desktop must not shrink them again.
      visualDensity: VisualDensity.standard,
      dividerColor: scheme.outlineVariant,
      extensions: <ThemeExtension<dynamic>>[t],
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size(64, t.buttonHeight),
          padding: EdgeInsets.symmetric(horizontal: t.buttonPad),
          shape: shape(t.buttonRadius),
          textStyle: label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size(64, t.buttonHeight),
          padding: EdgeInsets.symmetric(horizontal: t.buttonPad),
          foregroundColor: scheme.onSurface,
          shape: shape(t.buttonRadius),
          side: line,
          textStyle: label,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        shape: shape(t.boxRadius, line),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.field(scheme),
        contentPadding: EdgeInsets.symmetric(
          horizontal: t.fieldPad,
          vertical: ((t.fieldHeight - t.text * 1.5) / 2).clamp(4, 40),
        ),
        border: field(t.fieldSide(scheme)),
        enabledBorder: field(t.fieldSide(scheme)),
        focusedBorder: field(t.fieldSide(scheme, active: true)),
        errorBorder: field(t.fieldSide(scheme, error: true)),
        focusedErrorBorder: field(t.fieldSide(scheme, error: true)),
      ),
    );
  }
}

/* ---------- kerangka yang dipakai banyak widget ---------- */

/// Label, kotak, dan keterangan. Tampilannya mengikuti [FmsTokens].
class FmsFieldBox extends StatelessWidget {
  const FmsFieldBox({
    super.key,
    this.label,
    this.helper,
    this.error,
    this.active = false,
    this.enabled = true,
    this.onTap,
    this.padding,
    this.radius,
    this.minHeight,
    this.wrap,
    required this.child,
  });

  final String? label;
  final String? helper;

  /// Pesan galat. Kalau diisi, kotaknya merah dan pesannya dibacakan.
  final String? error;
  final bool active;
  final bool enabled;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final double? radius;
  final double? minHeight;

  /// Membungkus kotaknya saja, misalnya dengan [FmsPopover].
  final Widget Function(Widget box)? wrap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final String? note = error ?? helper;
    final Widget box = Material(
      color: fms.field(c),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius ?? fms.fieldRadius),
        side: fms.fieldSide(c, active: active, error: error != null),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        canRequestFocus: onTap != null,
        hoverColor: c.onSurface.withValues(alpha: 0.03),
        focusColor: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight ?? fms.fieldHeight),
          alignment: AlignmentDirectional.centerStart,
          padding: padding ?? EdgeInsets.symmetric(horizontal: fms.fieldPad),
          child: child,
        ),
      ),
    );
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null) ExcludeSemantics(child: FmsLabel(label!)),
          Semantics(
            container: onTap != null,
            button: onTap != null ? true : null,
            label: onTap != null ? label : null,
            child: wrap?.call(box) ?? box,
          ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Semantics(
                liveRegion: error != null,
                child: Text(
                  note,
                  style: TextStyle(
                    color: error == null ? c.onSurfaceVariant : c.error,
                    fontSize: fms.text - 2,
                    height: 1.35,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Label di atas kolom isian.
class FmsLabel extends StatelessWidget {
  const FmsLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: fms.by(8, 6)),
      child: Text(
        text,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: fms.by(fms.text, fms.text - 1),
          fontWeight: fms.by(fms.bold, fms.semi),
        ),
      ),
    );
  }
}

/// Panel yang terbuka di bawah [child], atau di atasnya kalau tempatnya kurang.
class FmsPopover extends StatefulWidget {
  const FmsPopover({
    super.key,
    required this.open,
    required this.onClose,
    required this.panel,
    required this.child,
    this.width,
    this.padding,
    this.arrow = false,
  });

  final bool open;

  /// Dipanggil saat menekan Escape atau di luar panel.
  final VoidCallback onClose;
  final WidgetBuilder panel;
  final Widget child;

  /// Lebar panel. Kosong berarti selebar [child].
  final double? width;
  final EdgeInsetsGeometry? padding;

  /// Panel di tengah [child] dengan panah yang menunjuk ke sana.
  final bool arrow;

  @override
  State<FmsPopover> createState() => _FmsPopoverState();
}

class _FmsPopoverState extends State<FmsPopover>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  final GlobalKey _panel = GlobalKey();
  final Object _group = Object();
  late final AnimationController _show = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    reverseDuration: const Duration(milliseconds: 120),
  );
  bool _up = false;
  Offset _shift = Offset.zero;

  double get _gap => widget.arrow ? 12 : 6;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.open) _later(_open);
  }

  @override
  void didUpdateWidget(FmsPopover old) {
    super.didUpdateWidget(old);
    if (old.open != widget.open) _later(widget.open ? _open : _close);
  }

  /// The on-screen keyboard and rotation change the room there is.
  @override
  void didChangeMetrics() => _later(_place);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _show.dispose();
    super.dispose();
  }

  void _later(VoidCallback action) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) action();
      });

  void _open() {
    if (!widget.open) return;
    setState(_portal.show);
    // Drawn invisible once, so its real size decides where it goes.
    _later(() {
      _place();
      _show.forward();
    });
  }

  Future<void> _close() async {
    await _show.reverse().orCancel.catchError((Object _) {});
    if (mounted && !widget.open) _portal.hide();
  }

  void _place() {
    final RenderObject? panel = _panel.currentContext?.findRenderObject();
    if (!widget.open || panel is! RenderBox || !panel.hasSize) return;
    final RenderBox box = context.findRenderObject()! as RenderBox;
    final Offset at = box.localToGlobal(Offset.zero);
    final MediaQueryData view = MediaQueryData.fromView(View.of(context));
    final double low = at.dy + box.size.height;
    final double room =
        view.size.height - view.viewInsets.bottom - low - panel.size.height;
    setState(() {
      _up = room < 14 && at.dy > panel.size.height + 14;
      // With no room on either side it slides over its own field.
      final double left = widget.arrow
          ? at.dx + (box.size.width - panel.size.width) / 2
          : at.dx;
      _shift = Offset(
        math.max(
          8 - left,
          math.min(0, view.size.width - 8 - left - panel.size.width),
        ),
        _up ? 0 : math.max(math.min(0, room - 14), 8 - low),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        if (widget.open)
          const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
      },
      child: TapRegion(
        groupId: _group,
        onTapOutside: widget.open ? (_) => widget.onClose() : null,
        child: CompositedTransformTarget(
          link: _link,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) =>
                OverlayPortal(
                  controller: _portal,
                  overlayChildBuilder: (BuildContext context) => Positioned(
                    left: widget.arrow ? 0 : null,
                    top: widget.arrow ? 0 : null,
                    width: widget.arrow
                        ? widget.width
                        : widget.width ?? box.maxWidth,
                    child: CompositedTransformFollower(
                      link: _link,
                      showWhenUnlinked: false,
                      targetAnchor: Alignment(
                        widget.arrow ? 0 : -1,
                        _up ? -1 : 1,
                      ),
                      followerAnchor: Alignment(
                        widget.arrow ? 0 : -1,
                        _up ? 1 : -1,
                      ),
                      offset: Offset(0, _up ? -_gap : _gap) + _shift,
                      child: TapRegion(
                        groupId: _group,
                        child: AnimatedBuilder(
                          animation: _show,
                          builder: (BuildContext context, Widget? child) =>
                              Opacity(
                                opacity: (_show.value * 2).clamp(0.0, 1.0),
                                child: Transform(
                                  alignment: _up
                                      ? Alignment.bottomCenter
                                      : Alignment.topCenter,
                                  transform: Matrix4.diagonal3Values(
                                    1,
                                    fms.lively
                                        ? 0.6 +
                                              0.4 *
                                                  fms.spring.transform(
                                                    _show.value,
                                                  )
                                        : 1,
                                    1,
                                  ),
                                  child: child,
                                ),
                              ),
                          child: Container(
                            key: _panel,
                            constraints: BoxConstraints(
                              maxHeight:
                                  MediaQuery.sizeOf(context).height - 16,
                            ),
                            decoration: ShapeDecoration(
                              color: c.surface,
                              shape: FmsArrowBorder(
                                radius: fms.boxRadius,
                                side: BorderSide(
                                  color: c.outlineVariant,
                                  width: fms.line,
                                ),
                                up: !_up,
                                at: widget.arrow ? -_shift.dx : null,
                              ),
                              shadows: fms.lift(),
                            ),
                            child: Material(
                              type: MaterialType.transparency,
                              child: SingleChildScrollView(
                                primary: false,
                                padding:
                                    widget.padding ??
                                    EdgeInsets.all(fms.by(8, 6)),
                                child: widget.panel(context),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  child: widget.child,
                ),
          ),
        ),
      ),
    );
  }
}

/// Sudut tumpul dengan panah kecil di sisi atas atau bawah.
class FmsArrowBorder extends ShapeBorder {
  const FmsArrowBorder({
    required this.radius,
    this.side = BorderSide.none,
    this.up = true,
    this.at,
  });

  final double radius;
  final BorderSide side;

  /// Panah di sisi atas. false berarti di sisi bawah.
  final bool up;

  /// Letak panah dari tengah. Kosong berarti tanpa panah.
  final double? at;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width), textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final double corner = math.min(radius, rect.shortestSide / 2);
    final Path box = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(corner)));
    if (at == null) return box;
    // Never on the rounded corner, where it would come loose.
    final double room = math.max(0, rect.width / 2 - corner - 9);
    final double x = rect.center.dx + at!.clamp(-room, room);
    final double y = up ? rect.top + 1 : rect.bottom - 1;
    final Path tip = Path()
      ..moveTo(x - 9, y)
      ..quadraticBezierTo(x - 3, y, x, up ? y - 9 : y + 9)
      ..quadraticBezierTo(x + 3, y, x + 9, y)
      ..close();
    return Path.combine(PathOperation.union, box, tip);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(getOuterPath(rect.deflate(side.width / 2)), side.toPaint());
  }

  @override
  ShapeBorder scale(double t) => FmsArrowBorder(
    radius: radius * t,
    side: side.scale(t),
    up: up,
    at: at == null ? null : at! * t,
  );
}

/// Kotak centang. null berarti sebagian, digambar sebagai strip.
class FmsTick extends StatelessWidget {
  const FmsTick({super.key, required this.value, this.size, this.round = false});

  final bool? value;
  final double? size;
  final bool round;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double side = size ?? fms.control;
    final bool on = value ?? true;
    return AnimatedContainer(
      duration: fms.time(180),
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: on ? c.primary : c.primary.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(
          round ? side : fms.smallRadius.clamp(3.0, side / 2),
        ),
        border: Border.all(
          color: on ? c.primary : fms.edge(c),
          width: fms.line + 0.5,
        ),
      ),
      child: AnimatedScale(
        scale: on ? 1 : 0,
        duration: fms.duration,
        curve: fms.spring,
        child: Icon(
          value == null ? Icons.remove_rounded : Icons.check_rounded,
          size: side * 0.68,
          color: c.onPrimary,
        ),
      ),
    );
  }
}

/// Satu baris yang bisa ditekan di daftar, menu, atau panel.
class FmsRow extends StatelessWidget {
  const FmsRow({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.height,
    this.padding,
    this.leading,
    this.trailing,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected ? true : null,
      child: Material(
        color: selected ? fms.pick(c) : Colors.transparent,
        borderRadius: BorderRadius.circular(fms.buttonRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(
              minHeight: height ?? fms.buttonHeight - 6,
            ),
            padding:
                padding ?? EdgeInsets.symmetric(horizontal: fms.by(10, 8)),
            child: DefaultTextStyle.merge(
              style: TextStyle(
                color: selected ? fms.onPick(c) : c.onSurface,
                fontSize: fms.text,
                fontWeight: selected
                    ? fms.by(fms.bold, fms.semi)
                    : fms.by(fms.semi, FontWeight.w400),
              ),
              child: Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 10)],
                  Expanded(child: child),
                  if (trailing != null) ...[
                    const SizedBox(width: 10),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kolom pencarian kecil di dalam panel.
class FmsFindField extends StatelessWidget {
  const FmsFindField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    OutlineInputBorder edge(BorderSide side) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(fms.buttonRadius),
      borderSide: side,
    );
    return TextField(
      controller: controller,
      autofocus: autofocus,
      onChanged: onChanged,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      style: TextStyle(color: c.onSurface, fontSize: fms.text),
      cursorColor: c.onSurface,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: c.onSurfaceVariant),
        isDense: true,
        filled: true,
        fillColor: fms.field(c),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: (fms.buttonHeight - 6 - fms.text * 1.5) / 2,
        ),
        enabledBorder: edge(fms.fieldSide(c)),
        focusedBorder: edge(fms.fieldSide(c, active: true)),
      ),
    );
  }
}

/// Nama bulan dan hari dalam bahasa token, tanpa package intl.
abstract final class FmsDates {
  static const List<String> _id = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];
  static const List<String> _en = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static List<String> months(FmsTokens t) => t.english ? _en : _id;

  static List<String> week(FmsTokens t) => t.english
      ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
      : const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  static String long(DateTime d, FmsTokens t) =>
      '${d.day} ${months(t)[d.month - 1]} ${d.year}';

  static String short(DateTime d, FmsTokens t) =>
      '${d.day} ${months(t)[d.month - 1].substring(0, 3)} ${d.year}';

  static DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool same(DateTime? a, DateTime? b) =>
      a?.year == b?.year && a?.month == b?.month && a?.day == b?.day;

  /// Membaca 24/12/2026, 241226, 24 des, 2026-12-24, besok.
  static DateTime? parse(String input, FmsTokens t) {
    final String text = input.trim().toLowerCase();
    final DateTime now = day(DateTime.now());
    final int? near = const {
      'hari ini': 0, 'today': 0, 'besok': 1, 'tomorrow': 1, //
      'lusa': 2, 'kemarin': -1, 'yesterday': -1,
    }[text];
    if (near != null) return DateTime(now.year, now.month, now.day + near);

    final Match? iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(text);
    final Match? word = RegExp(
      r'^(\d{1,2})\s*([a-z]{3,})\.?\s*(\d{2,4})?$',
    ).firstMatch(text);
    final Match? plain =
        RegExp(r'^(\d{1,2})[/.\- ](\d{1,2})(?:[/.\- ](\d{2,4}))?$').firstMatch(text) ??
        RegExp(r'^(\d\d)(\d\d)(\d{4}|\d\d)?$').firstMatch(text);
    int year(String? y) =>
        y == null ? now.year : int.parse(y) + (y.length < 3 ? 2000 : 0);

    final (int, int, int)? found = iso != null
        ? (int.parse(iso[1]!), int.parse(iso[2]!), int.parse(iso[3]!))
        : word != null
        ? (
            year(word[3]),
            months(t).indexWhere(
                  (String m) =>
                      m.toLowerCase().startsWith(word[2]!.substring(0, 3)),
                ) +
                1,
            int.parse(word[1]!),
          )
        : plain != null
        ? (year(plain[3]), int.parse(plain[2]!), int.parse(plain[1]!))
        : null;
    if (found == null || found.$2 < 1) return null;
    final DateTime date = DateTime(found.$1, found.$2, found.$3);
    return date.month == found.$2 && date.day == found.$3 ? date : null;
  }
}

/// Satu bulan berisi tombol tanggal. Dipakai Date picker dan Rentang tanggal.
class FmsMonthGrid extends StatelessWidget {
  const FmsMonthGrid({
    super.key,
    required this.month,
    required this.onPick,
    this.from,
    this.to,
    this.first,
    this.last,
    this.holidays = const {},
  });

  final DateTime month;
  final ValueChanged<DateTime> onPick;

  /// Tanggal terpilih, atau ujung rentang kalau [to] juga diisi.
  final DateTime? from;
  final DateTime? to;
  final DateTime? first;
  final DateTime? last;
  final Map<DateTime, String> holidays;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double cell = fms.buttonHeight - 8;
    final int count = DateUtils.getDaysInMonth(month.year, month.month);
    final int blanks = DateTime(month.year, month.month).weekday - 1;
    final DateTime? end = to ?? from;

    Widget day(int number) {
      final DateTime date = DateTime(month.year, month.month, number);
      final bool edge = FmsDates.same(date, from) || FmsDates.same(date, end);
      final bool within =
          from != null && end != null && !date.isBefore(from!) && !date.isAfter(end);
      final bool span = to != null && !FmsDates.same(from, to);
      final bool off =
          (first != null && date.isBefore(first!)) ||
          (last != null && date.isAfter(last!));
      final String? holiday = holidays[date];
      final bool red = holiday != null || date.weekday == DateTime.sunday;
      final Color ink = edge
          ? c.onPrimary
          : red
          ? c.error
          : c.onSurface;
      return Semantics(
        button: true,
        selected: edge,
        enabled: !off,
        label: [
          FmsDates.long(date, fms),
          if (holiday != null) holiday,
        ].join(', '),
        excludeSemantics: true,
        child: InkWell(
          onTap: off ? null : () => onPick(date),
          borderRadius: BorderRadius.circular(fms.buttonRadius),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (within && span)
                Positioned.fill(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ColoredBox(
                          color: FmsDates.same(date, from)
                              ? Colors.transparent
                              : c.primaryContainer,
                        ),
                      ),
                      Expanded(
                        child: ColoredBox(
                          color: FmsDates.same(date, end)
                              ? Colors.transparent
                              : c.primaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              TweenAnimationBuilder<double>(
                key: ValueKey<bool>(edge),
                tween: Tween<double>(begin: edge ? 0.5 : 1, end: 1),
                duration: fms.duration,
                curve: fms.spring,
                builder: (BuildContext context, double t, Widget? child) =>
                    Transform.scale(scale: fms.lively ? t : 1, child: child),
                child: Container(
                  width: cell,
                  height: cell,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: edge ? c.primary : null,
                    borderRadius: BorderRadius.circular(
                      fms.buttonRadius.clamp(0, cell / 2),
                    ),
                    border: FmsDates.same(date, DateTime.now()) && !edge
                        ? Border.all(color: c.outlineVariant, width: fms.line)
                        : null,
                  ),
                  child: Text(
                    '$number',
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.3),
                    style: TextStyle(
                      color: off ? ink.withValues(alpha: 0.35) : ink,
                      fontSize: fms.text - 1,
                      fontWeight: edge
                          ? fms.by(fms.bold, fms.semi)
                          : fms.by(fms.semi, FontWeight.w400),
                      decoration: off ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (final String name in FmsDates.week(fms))
              Expanded(
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.2),
                  style: TextStyle(
                    color: c.onSurfaceVariant,
                    fontSize: fms.text - 3,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: cell * 6,
          child: GridView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: cell,
            ),
            itemCount: blanks + count,
            itemBuilder: (BuildContext context, int i) =>
                i < blanks ? const SizedBox.shrink() : day(i - blanks + 1),
          ),
        ),
      ],
    );
  }
}

/// Bulan dan tahun: dua belas tombol dengan panah untuk pindah tahun.
class FmsMonthPanel extends StatefulWidget {
  const FmsMonthPanel({
    super.key,
    required this.onPick,
    this.value,
    this.first,
    this.last,
  });

  final ValueChanged<DateTime> onPick;
  final DateTime? value;
  final DateTime? first;
  final DateTime? last;

  @override
  State<FmsMonthPanel> createState() => _FmsMonthPanelState();
}

class _FmsMonthPanelState extends State<FmsMonthPanel> {
  late int _year = (widget.value ?? DateTime.now()).year;
  int _dir = 1;

  bool _off(int month) {
    final DateTime? a = widget.first;
    final DateTime? b = widget.last;
    return (a != null && DateTime(_year, month + 1, 0).isBefore(a)) ||
        (b != null && DateTime(_year, month).isAfter(b));
  }

  void _turn(int step) => setState(() {
    _dir = step;
    _year += step;
  });

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final DateTime? value = widget.value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            FmsIconTap(
              Icons.chevron_left_rounded,
              label: fms.say('Tahun sebelumnya', 'Previous year'),
              onTap: (widget.first?.year ?? 0) < _year ? () => _turn(-1) : null,
            ),
            Expanded(
              child: ClipRect(
                child: AnimatedSwitcher(
                  duration: fms.time(260),
                  transitionBuilder: (Widget child, Animation<double> a) =>
                      FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: Offset(
                              0,
                              child.key == ValueKey<int>(_year)
                                  ? 0.8 * _dir
                                  : -0.8 * _dir,
                            ),
                            end: Offset.zero,
                          ).animate(a),
                          child: child,
                        ),
                      ),
                  child: Text(
                    '$_year',
                    key: ValueKey<int>(_year),
                    style: TextStyle(
                      fontSize: fms.text + 1,
                      fontWeight: fms.by(fms.heavy, fms.semi),
                    ),
                  ),
                ),
              ),
            ),
            FmsIconTap(
              Icons.chevron_right_rounded,
              label: fms.say('Tahun berikutnya', 'Next year'),
              onTap: (widget.last?.year ?? 9999) > _year
                  ? () => _turn(1)
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (int row = 0; row < 4; row++)
          Row(
            children: [
              for (int month = row * 3 + 1; month <= row * 3 + 3; month++)
                Expanded(
                  child: Opacity(
                    opacity: _off(month) ? 0.35 : 1,
                    child: FmsRow(
                      height: fms.buttonHeight - 4,
                      padding: EdgeInsets.zero,
                      selected: value?.year == _year && value?.month == month,
                      onTap: _off(month)
                          ? null
                          : () => widget.onPick(DateTime(_year, month)),
                      child: Text(
                        FmsDates.months(fms)[month - 1].substring(0, 3),
                        semanticsLabel:
                            '${FmsDates.months(fms)[month - 1]} $_year',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// Kalender satu bulan. Judulnya membuka pilihan bulan dan tahun.
class FmsCalendarView extends StatefulWidget {
  const FmsCalendarView({
    super.key,
    required this.month,
    required this.onPick,
    this.from,
    this.to,
    this.first,
    this.last,
    this.holidays = const {},
  });

  /// Bulan yang pertama kali tampil.
  final DateTime month;
  final ValueChanged<DateTime> onPick;
  final DateTime? from;
  final DateTime? to;
  final DateTime? first;
  final DateTime? last;
  final Map<DateTime, String> holidays;

  @override
  State<FmsCalendarView> createState() => _FmsCalendarViewState();
}

class _FmsCalendarViewState extends State<FmsCalendarView> {
  late DateTime _month = DateTime(widget.month.year, widget.month.month);
  int _dir = 1;
  bool _list = false;

  void _go(DateTime to) => setState(() {
    _dir = to.isBefore(_month) ? -1 : 1;
    _month = to;
    _list = false;
  });

  VoidCallback? _step(int by) {
    final DateTime to = DateTime(_month.year, _month.month + by);
    final DateTime? a = widget.first;
    final DateTime? b = widget.last;
    final bool off =
        (a != null && to.isBefore(DateTime(a.year, a.month))) ||
        (b != null && to.isAfter(b));
    return off ? null : () => _go(to);
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    if (_list) {
      return FmsMonthPanel(
        value: _month,
        first: widget.first,
        last: widget.last,
        onPick: _go,
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            FmsIconTap(
              Icons.chevron_left_rounded,
              label: fms.say('Bulan sebelumnya', 'Previous month'),
              onTap: _step(-1),
            ),
            Expanded(
              child: FmsRow(
                onTap: () => setState(() => _list = true),
                child: Text(
                  '${FmsDates.months(fms)[_month.month - 1]} ${_month.year}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: fms.text + 1,
                    fontWeight: fms.by(fms.heavy, fms.semi),
                  ),
                ),
              ),
            ),
            FmsIconTap(
              Icons.chevron_right_rounded,
              label: fms.say('Bulan berikutnya', 'Next month'),
              onTap: _step(1),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRect(
          child: AnimatedSwitcher(
            duration: fms.time(300),
            transitionBuilder: (Widget child, Animation<double> a) {
              final bool next = child.key == ValueKey<DateTime>(_month);
              return FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset(
                      fms.by(0.4, 0.06) * (next ? _dir : -_dir),
                      0,
                    ),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
                  child: child,
                ),
              );
            },
            child: FmsMonthGrid(
              key: ValueKey<DateTime>(_month),
              month: _month,
              from: widget.from,
              to: widget.to,
              first: widget.first,
              last: widget.last,
              holidays: widget.holidays,
              onPick: widget.onPick,
            ),
          ),
        ),
      ],
    );
  }
}

/// TextField tanpa bingkai, untuk dipakai di dalam [FmsFieldBox].
class FmsPlainInput extends StatelessWidget {
  const FmsPlainInput({
    super.key,
    required this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.formatters,
    this.style,
    this.textAlign = TextAlign.start,
    this.autofocus = false,
    this.lines = 1,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;

  /// Dibacakan pembaca layar.
  final String? label;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? formatters;
  final TextStyle? style;
  final TextAlign textAlign;
  final bool autofocus;
  final int lines;

  /// Gaya huruf isi kolom.
  static TextStyle styleOf(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    return TextStyle(
      color: Theme.of(context).colorScheme.onSurface,
      fontSize: fms.text,
      fontWeight: fms.by(fms.semi, FontWeight.w400),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        onChanged: onChanged,
        onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
        keyboardType: keyboardType,
        inputFormatters: formatters,
        textAlign: textAlign,
        minLines: lines,
        maxLines: lines,
        cursorColor: c.onSurface,
        style: styleOf(context).merge(style),
        decoration: InputDecoration(
          isCollapsed: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.zero,
          hintText: hint,
          hintStyle: TextStyle(
            color: c.onSurfaceVariant,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// Kolom isian untuk layar akun. Labelnya ikut setelan, galatnya di bawah,
/// dan kata sandi punya tombol untuk melihat isinya.
class FmsEntry extends StatefulWidget {
  const FmsEntry({
    super.key,
    required this.label,
    required this.controller,
    this.focusNode,
    this.error,
    this.secret = false,
    this.autofill,
    this.keyboardType,
    this.formatters,
    this.style,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;

  /// Pesan galat. Kalau diisi, kotaknya merah dan pesannya dibacakan.
  final String? error;
  final bool secret;

  /// Salah satu [AutofillHints], supaya pengelola kata sandi bisa mengisi.
  final String? autofill;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? formatters;
  final TextStyle? style;
  final ValueChanged<String>? onChanged;

  /// Kalau diisi, tombol di papan ketik menyelesaikan form, bukan pindah kolom.
  final VoidCallback? onSubmitted;

  @override
  State<FmsEntry> createState() => _FmsEntryState();
}

class _FmsEntryState extends State<FmsEntry> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool wrong = widget.error != null;
    InputBorder edge(BorderSide side) => fms.outlined || !fms.labelInside
        ? OutlineInputBorder(
            borderRadius: BorderRadius.circular(fms.fieldRadius),
            borderSide: side,
          )
        : UnderlineInputBorder(
            borderRadius: BorderRadius.circular(fms.fieldRadius),
            borderSide: side,
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!fms.labelInside) ExcludeSemantics(child: FmsLabel(widget.label)),
        Semantics(
          label: fms.labelInside ? null : widget.label,
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            obscureText: widget.secret && _hidden,
            autocorrect: false,
            enableSuggestions: !widget.secret,
            autofillHints: [if (widget.autofill != null) widget.autofill!],
            keyboardType: widget.keyboardType,
            inputFormatters: widget.formatters,
            textInputAction: widget.onSubmitted == null
                ? TextInputAction.next
                : TextInputAction.done,
            cursorColor: c.onSurface,
            style: FmsPlainInput.styleOf(context).merge(widget.style),
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted == null
                ? null
                : (_) => widget.onSubmitted!(),
            decoration: InputDecoration(
              labelText: fms.labelInside ? widget.label : null,
              labelStyle: TextStyle(
                color: c.onSurfaceVariant,
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
              ),
              filled: true,
              fillColor: fms.field(c),
              isDense: !fms.labelInside,
              contentPadding: fms.labelInside
                  ? EdgeInsets.fromLTRB(fms.fieldPad, 8, 8, 8)
                  : EdgeInsets.symmetric(
                      horizontal: fms.fieldPad,
                      vertical: (fms.fieldHeight - fms.text * 1.5) / 2,
                    ),
              border: edge(fms.fieldSide(c, error: wrong)),
              enabledBorder: edge(fms.fieldSide(c, error: wrong)),
              focusedBorder: edge(
                fms.fieldSide(c, active: true, error: wrong),
              ),
              suffixIcon: widget.secret
                  ? IconButton(
                      tooltip: _hidden
                          ? 'Tampilkan kata sandi'
                          : 'Sembunyikan kata sandi',
                      onPressed: () => setState(() => _hidden = !_hidden),
                      icon: Icon(
                        _hidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: fms.by(24, 20),
                        color: c.onSurfaceVariant,
                      ),
                    )
                  : null,
            ),
          ),
        ),
        if (wrong)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Semantics(
              liveRegion: true,
              child: Text(
                widget.error!,
                style: TextStyle(
                  color: c.error,
                  fontSize: fms.text - 2,
                  fontWeight: fms.by(fms.semi, FontWeight.w400),
                  height: 1.35,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Tombol ikon kecil di dalam komponen lain.
class FmsIconTap extends StatelessWidget {
  const FmsIconTap(
    this.icon, {
    super.key,
    required this.label,
    required this.onTap,
    this.size,
    this.iconSize,
    this.color,
    this.filled = false,
  });

  final IconData icon;

  /// Nama tombolnya, dibacakan dan muncul saat ditunjuk.
  final String label;
  final VoidCallback? onTap;
  final double? size;
  final double? iconSize;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      waitDuration: const Duration(milliseconds: 600),
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: label,
        child: Opacity(
          opacity: onTap == null ? 0.35 : 1,
          child: Material(
            color: filled ? c.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(fms.buttonRadius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox.square(
                dimension: size ?? fms.buttonHeight - 8,
                child: Icon(
                  icon,
                  size: iconSize ?? fms.by(22, 18),
                  color: color ?? (filled ? c.onPrimary : c.onSurfaceVariant),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol teks kecil, misalnya "Hari ini" di bawah kalender.
class FmsTextTap extends StatelessWidget {
  const FmsTextTap(this.text, {super.key, required this.onTap, this.color});

  final String text;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(fms.buttonRadius),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: fms.by(9, 7),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: (color ?? c.onPrimaryContainer).withValues(
                alpha: onTap == null ? 0.4 : 1,
              ),
              fontSize: fms.text - 1,
              fontWeight: fms.by(fms.bold, fms.semi),
            ),
          ),
        ),
      ),
    );
  }
}

/// Potongan kecil berisi teks dan tombol hapus.
class FmsTag extends StatelessWidget {
  const FmsTag(this.text, {super.key, this.onRemove, this.flash = false});

  final String text;
  final VoidCallback? onRemove;

  /// Menyala sebentar, misalnya saat isinya diketik dua kali.
  final bool flash;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double height = fms.chipHeight - fms.by(8, 4);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: fms.lively ? 0.6 : 1, end: 1),
      duration: fms.duration,
      curve: fms.spring,
      builder: (BuildContext context, double t, Widget? child) =>
          Transform.scale(scale: t, child: child),
      child: AnimatedContainer(
        duration: fms.time(200),
        height: height,
        padding: EdgeInsetsDirectional.only(
          start: 10,
          end: onRemove == null ? 10 : 0,
        ),
        decoration: BoxDecoration(
          color: flash ? c.primary : c.primaryContainer,
          borderRadius: BorderRadius.circular(fms.smallRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: flash ? c.onPrimary : c.onPrimaryContainer,
                  fontSize: fms.text - 1,
                  fontWeight: fms.semi,
                ),
              ),
            ),
            if (onRemove != null)
              FmsIconTap(
                Icons.close_rounded,
                label: fms.say('Hapus $text', 'Remove $text'),
                size: height,
                iconSize: 15,
                color: flash ? c.onPrimary : c.onPrimaryContainer,
                onTap: onRemove,
              ),
          ],
        ),
      ),
    );
  }
}

/// Teks yang menebalkan bagian yang cocok dengan [query].
class FmsMatch extends StatelessWidget {
  const FmsMatch(this.text, this.query, {super.key});

  final String text;
  final String query;

  @override
  Widget build(BuildContext context) {
    final int at = query.isEmpty
        ? -1
        : text.toLowerCase().indexOf(query.toLowerCase());
    if (at < 0) return Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, at)),
          TextSpan(
            text: text.substring(at, at + query.length),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              fontWeight: FmsTokens.of(context).heavy,
            ),
          ),
          TextSpan(text: text.substring(at + query.length)),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Arti warna: merek, berhasil, perlu perhatian, bermasalah, atau netral.
enum FmsTone {
  brand,
  ok,
  warn,
  bad,
  muted;

  /// Warna teks dan ikon untuk arti ini, cukup kontras di atas permukaan.
  Color of(ColorScheme c) {
    final bool dark = c.brightness == Brightness.dark;
    return switch (this) {
      FmsTone.brand => c.onPrimaryContainer,
      FmsTone.ok => dark ? const Color(0xFF5FD697) : const Color(0xFF16794A),
      FmsTone.warn => dark ? const Color(0xFFFFC65C) : const Color(0xFF9A5700),
      FmsTone.bad => c.error,
      FmsTone.muted => c.onSurfaceVariant,
    };
  }

  /// Latar lembut untuk teks berwarna [of].
  Color fill(ColorScheme c) =>
      Color.alphaBlend(of(c).withValues(alpha: 0.11), c.surface);
}
