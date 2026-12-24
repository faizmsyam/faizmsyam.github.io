// FMS Design System v2.0.0-beta.2 | MIT License | (c) 2026 FMS Projects
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui' show lerpDouble;
import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/foundation.dart' show setEquals;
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
  Color field(ColorScheme c) => outlined ? c.surface : c.surfaceContainerHighest;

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
  });

  final bool open;

  /// Dipanggil saat menekan Escape atau di luar panel.
  final VoidCallback onClose;
  final WidgetBuilder panel;
  final Widget child;

  /// Lebar panel. Kosong berarti selebar [child].
  final double? width;
  final EdgeInsetsGeometry? padding;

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
      _shift = Offset(
        math.max(
          8 - at.dx,
          math.min(0, view.size.width - 8 - at.dx - panel.size.width),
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
                    width: widget.width ?? box.maxWidth,
                    child: CompositedTransformFollower(
                      link: _link,
                      showWhenUnlinked: false,
                      targetAnchor: _up
                          ? Alignment.topLeft
                          : Alignment.bottomLeft,
                      followerAnchor: _up
                          ? Alignment.bottomLeft
                          : Alignment.topLeft,
                      offset: Offset(0, _up ? -6 : 6) + _shift,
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
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: BorderRadius.circular(
                                fms.boxRadius,
                              ),
                              border: Border.all(
                                color: c.outlineVariant,
                                width: fms.line,
                              ),
                              boxShadow: fms.lift(),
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

enum FmsButtonVariant { primary, soft, outline, danger }

/// Button with a springy press. Pass a null [onPressed] to disable it.
class FmsButton extends StatefulWidget {
  const FmsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = FmsButtonVariant.primary,
    this.radius,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final FmsButtonVariant variant;
  final double? radius;

  @override
  State<FmsButton> createState() => _FmsButtonState();
}

class _FmsButtonState extends State<FmsButton> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool outline = widget.variant == FmsButtonVariant.outline;
    final (Color fill, Color ink) = switch (widget.variant) {
      FmsButtonVariant.primary => (c.primary, c.onPrimary),
      FmsButtonVariant.soft => (c.primaryContainer, c.onPrimaryContainer),
      FmsButtonVariant.outline => (Colors.transparent, c.onSurface),
      FmsButtonVariant.danger => (c.error, c.onError),
    };

    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      child: AnimatedOpacity(
        opacity: widget.onPressed == null ? 0.45 : 1,
        duration: _fms.time(200),
        child: AnimatedScale(
          scale: _down ? _fms.press(0.93) : 1,
          duration: Duration(milliseconds: _down ? 90 : 450),
          curve: _down ? Curves.easeOut : _fms.spring,
          child: Material(
            color: fill,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_radius),
              side: outline
                  ? BorderSide(color: c.outlineVariant, width: _fms.line)
                  : BorderSide.none,
            ),
            child: InkWell(
              onTap: widget.onPressed,
              onHighlightChanged: (bool down) => setState(() => _down = down),
              splashColor: ink.withValues(alpha: 0.18),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: _fms.buttonHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: _fms.buttonPad),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, size: _fms.by(20, 18), color: ink),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: ink,
                          fontSize: _fms.font(15),
                          fontWeight: _fms.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _AsyncPhase { idle, busy, done, failed }

/// Runs [onPressed] and shows progress, success or failure inside the button.
class FmsAsyncButton extends StatefulWidget {
  const FmsAsyncButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.doneLabel = 'Berhasil',
    this.failedLabel = 'Gagal, coba lagi',
    this.width = 220,
    this.radius,
  });

  final String label;
  final Future<void> Function() onPressed;
  final String doneLabel;
  final String failedLabel;
  final double width;
  final double? radius;

  @override
  State<FmsAsyncButton> createState() => _FmsAsyncButtonState();
}

class _FmsAsyncButtonState extends State<FmsAsyncButton> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  static const Color _success = Color(0xFF16794A);
  double get _height => _fms.buttonHeight + _fms.by(8, 0);

  _AsyncPhase _phase = _AsyncPhase.idle;
  int _turn = 0;

  Future<void> _run() async {
    // After a failure the next press counts right away.
    if (_phase == _AsyncPhase.busy || _phase == _AsyncPhase.done) return;
    final int turn = ++_turn;
    setState(() => _phase = _AsyncPhase.busy);
    _AsyncPhase result = _AsyncPhase.done;
    try {
      await widget.onPressed();
    } catch (_) {
      result = _AsyncPhase.failed;
    }
    if (!mounted) return;
    setState(() => _phase = result);
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (mounted && turn == _turn) setState(() => _phase = _AsyncPhase.idle);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool busy = _phase == _AsyncPhase.busy;
    final (Color fill, Color ink, String label) = switch (_phase) {
      _AsyncPhase.done => (_success, Colors.white, widget.doneLabel),
      _AsyncPhase.failed => (c.error, c.onError, widget.failedLabel),
      _ => (c.primary, c.onPrimary, widget.label),
    };

    return Semantics(
      button: true,
      liveRegion: true,
      label: busy ? 'Memproses' : label,
      excludeSemantics: true,
      onTap: _run,
      child: GestureDetector(
        onTap: _run,
        child: AnimatedContainer(
          duration: _fms.duration,
          curve: _fms.spring,
          width: busy ? _height : widget.width,
          height: _height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(busy ? _height / 2 : _radius),
          ),
          child: AnimatedSwitcher(
            duration: _fms.time(220),
            child: busy
                ? SizedBox.square(
                    key: const ValueKey<String>('busy'),
                    dimension: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: ink,
                    ),
                  )
                : FittedBox(
                    key: ValueKey<_AsyncPhase>(_phase),
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_phase == _AsyncPhase.done) ...[
                          Icon(Icons.check_rounded, color: ink),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: TextStyle(
                            color: ink,
                            fontSize: _fms.text,
                            fontWeight: _fms.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Destructive action that only runs after a full press-and-hold.
class FmsHoldConfirm extends StatefulWidget {
  const FmsHoldConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.doneLabel = 'Terhapus',
    this.hold = const Duration(milliseconds: 1100),
    this.width = 236,
    this.radius,
  });

  final String label;
  final VoidCallback onConfirmed;
  final String doneLabel;
  final Duration hold;
  final double width;
  final double? radius;

  @override
  State<FmsHoldConfirm> createState() => _FmsHoldConfirmState();
}

class _FmsHoldConfirmState extends State<FmsHoldConfirm>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  late final AnimationController _fill = AnimationController(
    vsync: this,
    duration: widget.hold,
    reverseDuration: const Duration(milliseconds: 350),
  )..addStatusListener(_onStatus);

  bool _down = false;
  bool _done = false;

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _down = false;
      _done = true;
    });
    widget.onConfirmed();
  }

  void _press() {
    if (_done) return;
    setState(() => _down = true);
    _fill.forward();
  }

  void _release() {
    if (_done) return;
    setState(() => _down = false);
    _fill.reverse();
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  Widget _layer(Color background, Color ink) {
    return Container(
      height: _fms.buttonHeight + _fms.by(12, 0),
      width: widget.width,
      color: background,
      alignment: Alignment.center,
      child: Text(
        _done ? widget.doneLabel : widget.label,
        style: TextStyle(
          color: ink,
          fontSize: _fms.text,
          fontWeight: _fms.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color rest = Color.alphaBlend(
      c.error.withValues(alpha: 0.14),
      c.surface,
    );

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        button: true,
        label: _done ? widget.doneLabel : widget.label,
        excludeSemantics: true,
        onLongPress: _press,
        child: GestureDetector(
          onTapDown: (_) => _press(),
          onTapUp: (_) => _release(),
          onTapCancel: _release,
          child: AnimatedScale(
            scale: _down ? 0.96 : 1,
            duration: _fms.duration,
            curve: _fms.spring,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_radius),
              child: Stack(
                children: [
                  _layer(rest, c.error),
                  AnimatedBuilder(
                    animation: _fill,
                    builder: (BuildContext context, Widget? child) => ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: _fill.value,
                        heightFactor: 1,
                        child: child,
                      ),
                    ),
                    child: _layer(c.error, c.onError),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Slide the handle to the end to confirm a payment or another big step.
class FmsSwipeConfirm extends StatefulWidget {
  const FmsSwipeConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.doneLabel = 'Berhasil',
    this.radius,
  });

  final String label;
  final VoidCallback onConfirmed;
  final String doneLabel;
  final double? radius;

  @override
  State<FmsSwipeConfirm> createState() => _FmsSwipeConfirmState();
}

class _FmsSwipeConfirmState extends State<FmsSwipeConfirm>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  static const Color _success = Color(0xFF16794A);
  double get _height => _fms.by(68, 48);
  double get _thumb => _fms.by(56, 40);
  double get _gap => _fms.by(6, 4);

  late final AnimationController _back = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  double _x = 0;
  double _from = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _back.addListener(() {
      final double t = _fms.spring.transform(_back.value);
      setState(() => _x = (_from * (1 - t)).clamp(0.0, double.infinity));
    });
  }

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _finish(double limit) {
    HapticFeedback.mediumImpact();
    setState(() {
      _x = limit;
      _done = true;
    });
    widget.onConfirmed();
  }

  void _release(double limit) {
    if (_done) return;
    if (_x > limit * 0.82) {
      _finish(limit);
    } else {
      _from = _x;
      _back.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final BorderRadius outer = BorderRadius.circular(_radius + _gap);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double limit = box.maxWidth - _thumb - _gap * 2;
        final double progress = (_x / limit).clamp(0.0, 1.0);

        return Semantics(
          button: true,
          label: _done ? widget.doneLabel : widget.label,
          excludeSemantics: true,
          onTap: _done ? null : () => _finish(limit),
          child: Container(
            height: _height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.primaryContainer,
              borderRadius: outer,
            ),
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: Duration(milliseconds: _done ? 250 : 0),
                  width: _x + _thumb + _gap * 2,
                  decoration: BoxDecoration(
                    color: _done ? _success : c.primary,
                    borderRadius: outer,
                  ),
                ),
                Center(
                  child: Opacity(
                    opacity: _done ? 1 : (1 - progress * 1.7).clamp(0.0, 1.0),
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: _done ? 0 : _thumb,
                        right: _done ? _thumb : 0,
                      ),
                      child: Text(
                        _done ? widget.doneLabel : widget.label,
                        style: TextStyle(
                          color: _done ? Colors.white : c.onPrimaryContainer,
                          fontSize: _fms.text,
                          fontWeight: _fms.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: _gap + _x,
                  top: _gap,
                  child: GestureDetector(
                    onHorizontalDragUpdate: (DragUpdateDetails d) {
                      if (_done) return;
                      _back.stop();
                      setState(() {
                        _x = (_x + d.delta.dx).clamp(0.0, limit);
                      });
                    },
                    onHorizontalDragEnd: (_) => _release(limit),
                    onHorizontalDragCancel: () => _release(limit),
                    child: Container(
                      width: _thumb,
                      height: _thumb,
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(_radius),
                      ),
                      child: Icon(
                        _done
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        color: _done ? _success : c.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Like button with a popping heart, a burst and a rolling counter.
class FmsLikeButton extends StatefulWidget {
  const FmsLikeButton({
    super.key,
    required this.count,
    this.liked = false,
    this.onChanged,
    this.radius,
  });

  final int count;
  final bool liked;
  final ValueChanged<bool>? onChanged;
  final double? radius;

  @override
  State<FmsLikeButton> createState() => _FmsLikeButtonState();
}

class _FmsLikeButtonState extends State<FmsLikeButton>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
    value: 1,
  );
  late bool _liked = widget.liked;
  late int _count = widget.count;

  void _toggle() {
    HapticFeedback.selectionClick();
    setState(() {
      _liked = !_liked;
      _count += _liked ? 1 : -1;
    });
    if (_liked) _burst.forward(from: 0);
    widget.onChanged?.call(_liked);
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        button: true,
        toggled: _liked,
        label: 'Suka, $_count',
        excludeSemantics: true,
        onTap: _toggle,
        child: GestureDetector(
          onTap: _toggle,
          child: Container(
            height: _fms.buttonHeight + _fms.by(16, 0),
            padding: EdgeInsets.fromLTRB(
              _fms.by(20, 14),
              0,
              _fms.by(26, 16),
              0,
            ),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(_radius + 6),
              border: Border.all(color: c.outlineVariant, width: _fms.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _burst,
                  builder: (BuildContext context, Widget? child) {
                    final double pop = _fms.spring.transform(_burst.value);
                    return CustomPaint(
                      painter: _LikeBurstPainter(
                        progress: _burst.value,
                        colors: [c.error, c.onPrimaryContainer, c.onSurface],
                      ),
                      child: Transform.scale(
                        scale: _liked ? 0.3 + 0.7 * pop : 1,
                        child: child,
                      ),
                    );
                  },
                  child: Icon(
                    _liked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: _fms.by(34, 20),
                    color: _liked ? c.error : c.onSurface,
                  ),
                ),
                SizedBox(width: _fms.by(12, 8)),
                ClipRect(
                  child: AnimatedSwitcher(
                    duration: _fms.time(320),
                    transitionBuilder: (Widget child, Animation<double> a) {
                      final bool incoming = child.key == ValueKey<int>(_count);
                      final double from = incoming == _liked ? 1 : -1;
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: Offset(0, from),
                          end: Offset.zero,
                        ).animate(a),
                        child: child,
                      );
                    },
                    child: Text(
                      '$_count',
                      key: ValueKey<int>(_count),
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: _fms.font(20),
                        fontWeight: _fms.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LikeBurstPainter extends CustomPainter {
  const _LikeBurstPainter({required this.progress, required this.colors});

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final Offset center = size.center(Offset.zero);
    final double spread = Curves.easeOutCubic.transform(progress);
    final double fade = 1 - Curves.easeInCubic.transform(progress);
    for (int i = 0; i < 12; i++) {
      final double angle = i / 12 * math.pi * 2;
      final double reach = (i.isOdd ? 46 : 32) * spread;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * reach,
        4 * fade,
        Paint()..color = colors[i % colors.length],
      );
    }
  }

  @override
  bool shouldRepaint(_LikeBurstPainter old) => old.progress != progress;
}

class FmsFabAction {
  const FmsFabAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// Floating action button that fans its actions out in an arc.
class FmsFabMenu extends StatefulWidget {
  const FmsFabMenu({
    super.key,
    required this.actions,
    this.label = 'Buat baru',
    this.reach = 104,
    this.radius,
  });

  final List<FmsFabAction> actions;
  final String label;
  final double reach;
  final double? radius;

  @override
  State<FmsFabMenu> createState() => _FmsFabMenuState();
}

class _FmsFabMenuState extends State<FmsFabMenu>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    reverseDuration: const Duration(milliseconds: 220),
  );

  bool get _isOpen =>
      _open.status == AnimationStatus.forward ||
      _open.status == AnimationStatus.completed;

  void _toggle() {
    setState(() {
      _isOpen ? _open.reverse() : _open.forward();
    });
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  Widget _item(FmsFabAction action, int index, ColorScheme c) {
    final int last = math.max(1, widget.actions.length - 1);
    final double angle = (200 + 140 * index / last) * math.pi / 180;
    final double delay = index * 0.08;
    final Curve enter = Interval(
      delay,
      math.min(1.0, delay + 0.7),
      curve: _fms.spring,
    );

    return AnimatedBuilder(
      animation: _open,
      builder: (BuildContext context, Widget? child) {
        final double t = _open.status == AnimationStatus.reverse
            ? _open.value
            : enter.transform(_open.value);
        return Transform.translate(
          offset: Offset(math.cos(angle), math.sin(angle)) * widget.reach * t,
          child: Transform.scale(
            scale: math.max(0.0, 0.2 + 0.8 * t),
            child: Visibility(visible: _open.value > 0, child: child!),
          ),
        );
      },
      child: Tooltip(
        message: action.label,
        child: Material(
          color: c.surface,
          elevation: 2,
          borderRadius: BorderRadius.circular(_radius * 1.3),
          child: InkWell(
            borderRadius: BorderRadius.circular(_radius * 1.3),
            onTap: () {
              _toggle();
              action.onPressed();
            },
            child: SizedBox.square(
              dimension: _fms.by(54, 42),
              child: Icon(action.icon, color: c.onSurface),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    // The box is as large as the open fan, so every action stays tappable.
    return SizedBox(
      width: widget.reach * 2 + 60,
      height: widget.reach + 96,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          for (final (int i, FmsFabAction action) in widget.actions.indexed)
            _item(action, i, c),
          Semantics(
            button: true,
            expanded: _isOpen,
            label: widget.label,
            child: AnimatedBuilder(
              animation: _open,
              builder: (BuildContext context, Widget? child) {
                final double t = _fms.spring.transform(_open.value);
                return Material(
                  color: c.primary,
                  borderRadius: BorderRadius.circular(
                    _radius * 1.6 + (34 - _radius * 1.6) * _open.value,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _toggle,
                    child: SizedBox.square(
                      dimension: _fms.by(68, 48),
                      child: Transform.rotate(
                        angle: t * math.pi * 0.75,
                        child: child,
                      ),
                    ),
                  ),
                );
              },
              child: Icon(
                Icons.add_rounded,
                size: _fms.by(32, 22),
                color: c.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Segmented control whose pill stretches while it travels.
class FmsSegmented extends StatefulWidget {
  const FmsSegmented({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.radius,
  });

  final List<String> items;
  final int selected;
  final ValueChanged<int> onChanged;
  final double? radius;

  @override
  State<FmsSegmented> createState() => _FmsSegmentedState();
}

class _FmsSegmentedState extends State<FmsSegmented> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  static const Duration _fast = Duration(milliseconds: 260);
  static const Duration _slow = Duration(milliseconds: 480);
  bool _forward = true;

  @override
  void didUpdateWidget(FmsSegmented old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) {
      _forward = widget.selected > old.selected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double slot =
            (box.maxWidth - _fms.by(10, 6)) / widget.items.length;
        final double left = slot * widget.selected;

        return Container(
          height: _fms.buttonHeight + _fms.by(8, 0),
          padding: EdgeInsets.all(_fms.by(5, 3)),
          decoration: BoxDecoration(
            color: c.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(_radius + _fms.by(5, 3)),
          ),
          child: Stack(
            children: [
              // Each edge has its own speed: the leading one runs ahead.
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: left),
                duration: _forward ? _slow : _fast,
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double start, _) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: left + slot),
                    duration: _forward ? _fast : _slow,
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext context, double end, _) {
                      return Positioned(
                        left: start,
                        width: end - start,
                        top: 0,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _fms.by(c.onSurface, c.surface),
                            borderRadius: BorderRadius.circular(_radius),
                            border: _fms.corporate
                                ? Border.all(color: c.outlineVariant)
                                : null,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              Row(
                children: [
                  for (final (int i, String item) in widget.items.indexed)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == widget.selected,
                        inMutuallyExclusiveGroup: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => widget.onChanged(i),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: _fms.time(250),
                              style: TextStyle(
                                fontSize: _fms.font(15),
                                fontWeight: _fms.bold,
                                color: i == widget.selected
                                    ? _fms.by(c.surface, c.onSurface)
                                    : c.onSurfaceVariant,
                              ),
                              child: Text(item, maxLines: 1),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Shows a code with a button that copies it and confirms in place.
class FmsCopyField extends StatefulWidget {
  const FmsCopyField({super.key, required this.text, this.radius});

  final String text;
  final double? radius;

  @override
  State<FmsCopyField> createState() => _FmsCopyFieldState();
}

class _FmsCopyFieldState extends State<FmsCopyField> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  static const Color _success = Color(0xFF16794A);

  Timer? _timer;
  bool _done = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _done = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _done = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color ink = _done ? Colors.white : c.onPrimary;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 7, 7, 7),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(_radius + 7),
          border: Border.all(color: c.outlineVariant, width: _fms.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                widget.text,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.onSurface,
                  fontFamily: 'monospace',
                  fontSize: _fms.text,
                  fontWeight: _fms.semi,
                ),
              ),
            ),
            const SizedBox(width: 18),
            Semantics(
              button: true,
              liveRegion: true,
              child: AnimatedContainer(
                duration: _fms.time(250),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _done ? _success : c.primary,
                  borderRadius: BorderRadius.circular(_radius),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: _copy,
                    child: SizedBox(
                      height: _fms.buttonHeight - _fms.by(0, 6),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 18, 0),
                        child: Row(
                          children: [
                            AnimatedSwitcher(
                              duration: _fms.time(320),
                              switchInCurve: _fms.spring,
                              transitionBuilder: (
                                Widget child,
                                Animation<double> a,
                              ) => ScaleTransition(scale: a, child: child),
                              child: Icon(
                                _done
                                    ? Icons.check_rounded
                                    : Icons.copy_rounded,
                                key: ValueKey<bool>(_done),
                                size: 22,
                                color: ink,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _done ? 'Tersalin' : 'Salin',
                              style: TextStyle(
                                color: ink,
                                fontSize: _fms.font(15),
                                fontWeight: _fms.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Text field whose focus line grows from the point that was tapped.
class FmsTextField extends StatefulWidget {
  const FmsTextField({
    super.key,
    required this.label,
    this.helper,
    this.controller,
    this.validator,
    this.keyboardType,
    this.onChanged,
    this.radius,
  });

  final String label;
  final String? helper;
  final TextEditingController? controller;

  /// Returns an error message, or null when the value is fine.
  final String? Function(String value)? validator;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final double? radius;

  @override
  State<FmsTextField> createState() => _FmsTextFieldState();
}

class _FmsTextFieldState extends State<FmsTextField>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.fieldRadius;

  static const Color _success = Color(0xFF16794A);

  late final TextEditingController _text =
      widget.controller ?? TextEditingController();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  final FocusNode _focus = FocusNode();
  double _origin = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _focus.dispose();
    _shake.dispose();
    if (widget.controller == null) _text.dispose();
    super.dispose();
  }

  String? _check() {
    if (_text.text.isEmpty) return null;
    return widget.validator?.call(_text.text);
  }

  // Validate after leaving the field, not while the person is still typing.
  void _onFocus() {
    setState(() {
      if (_focus.hasFocus) return;
      _error = _check();
      if (_error != null) _shake.forward(from: 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool active = _focus.hasFocus || _error != null;
    final bool valid = _text.text.isNotEmpty && _check() == null;
    final String? note = _error ?? widget.helper;
    final InputBorder edge = _fms.outlined
        ? OutlineInputBorder(
            borderRadius: BorderRadius.circular(_radius),
            borderSide: _fms.fieldSide(
              c,
              active: _focus.hasFocus,
              error: _error != null,
            ),
          )
        : InputBorder.none;

    return AnimatedBuilder(
      animation: _shake,
      builder: (BuildContext context, Widget? child) {
        final double t = _shake.value;
        final double dx = math.sin(t * math.pi * 4) * 7 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_fms.labelInside)
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: _fms.text - 1,
                    fontWeight: _fms.semi,
                  ),
                ),
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(_radius),
            child: Listener(
              onPointerDown: (PointerDownEvent e) {
                final double width = context.size?.width ?? 1;
                _origin = (e.localPosition.dx / width).clamp(0.0, 1.0);
              },
              child: Stack(
                children: [
                  Semantics(
                    label: _fms.labelInside ? null : widget.label,
                    child: TextField(
                      cursorColor: c.onSurface,
                      controller: _text,
                      focusNode: _focus,
                      keyboardType: widget.keyboardType,
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: _fms.text,
                        fontWeight: _fms.by(_fms.semi, FontWeight.w400),
                      ),
                      onChanged: (String value) {
                        setState(() {
                          if (_check() == null) _error = null;
                        });
                        widget.onChanged?.call(value);
                      },
                      decoration: InputDecoration(
                        labelText: _fms.labelInside ? widget.label : null,
                        labelStyle: TextStyle(
                          color: c.onSurfaceVariant,
                          fontWeight: FontWeight.w400,
                        ),
                        filled: true,
                        fillColor: _fms.field(c),
                        isDense: !_fms.labelInside,
                        border: edge,
                        enabledBorder: edge,
                        focusedBorder: edge,
                        contentPadding: _fms.labelInside
                            ? EdgeInsets.fromLTRB(_fms.fieldPad, 10, 8, 10)
                            : EdgeInsets.symmetric(
                                horizontal: _fms.fieldPad,
                                vertical:
                                    (_fms.fieldHeight - _fms.text * 1.5) / 2,
                              ),
                        suffixIcon: AnimatedScale(
                          scale: valid ? 1 : 0,
                          duration: _fms.time(300),
                          curve: Curves.easeOutBack,
                          child: const Icon(
                            Icons.check_rounded,
                            color: _success,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!_fms.outlined)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 3,
                      child: AnimatedFractionallySizedBox(
                        duration: _fms.time(350),
                        curve: Curves.easeOut,
                        alignment: Alignment(_origin * 2 - 1, 0),
                        widthFactor: active ? 1 : 0,
                        heightFactor: 1,
                        child: ColoredBox(
                          color: _error == null ? c.onSurface : c.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (note != null)
            Semantics(
              liveRegion: _error != null,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  _fms.by(_fms.fieldPad, 0),
                  6,
                  _fms.by(_fms.fieldPad, 0),
                  0,
                ),
                child: Text(
                  note,
                  style: TextStyle(
                    fontSize: _fms.font(14),
                    color: _error == null ? c.onSurfaceVariant : c.error,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Multi-line field that grows with its text and shows what is left in a ring.
class FmsTextArea extends StatefulWidget {
  const FmsTextArea({
    super.key,
    required this.label,
    this.hint,
    this.maxLength = 120,
    this.controller,
    this.onChanged,
    this.radius,
  });

  final String label;
  final String? hint;
  final int maxLength;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final double? radius;

  @override
  State<FmsTextArea> createState() => _FmsTextAreaState();
}

class _FmsTextAreaState extends State<FmsTextArea> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.fieldRadius;

  static const Color _warning = Color(0xFF9A5700);

  late final TextEditingController _text =
      widget.controller ?? TextEditingController();

  @override
  void dispose() {
    if (widget.controller == null) _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int left = widget.maxLength - _text.text.characters.length;
    final double used = (1 - left / widget.maxLength).clamp(0.0, 1.0);
    final Color ring = switch (used) {
      >= 1 => c.error,
      >= 0.8 => _warning,
      _ => c.onPrimaryContainer,
    };
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(_radius),
      borderSide: _fms.fieldSide(c),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: TextStyle(
              color: c.onSurface,
              fontSize: _fms.text,
              fontWeight: _fms.bold,
            ),
          ),
        ),
        SizedBox(height: _fms.by(8, 6)),
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            AnimatedSize(
              duration: _fms.time(180),
              alignment: Alignment.topCenter,
              child: Semantics(
                label: widget.label,
                child: TextField(
                  cursorColor: c.onSurface,
                  controller: _text,
                  minLines: 2,
                  maxLines: null,
                  maxLength: widget.maxLength,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: _fms.text,
                    height: 1.5,
                  ),
                  onChanged: (String value) {
                    setState(() {});
                    widget.onChanged?.call(value);
                  },
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: TextStyle(color: c.onSurfaceVariant),
                    counterText: '',
                    filled: true,
                    fillColor: _fms.field(c),
                    contentPadding: EdgeInsets.fromLTRB(
                      _fms.fieldPad,
                      _fms.by(14, 10),
                      58,
                      _fms.by(14, 10),
                    ),
                    border: border,
                    enabledBorder: border,
                    focusedBorder: border.copyWith(
                      borderSide: _fms.fieldSide(c, active: true),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox.square(
                dimension: 34,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: used),
                      duration: _fms.time(200),
                      builder: (BuildContext context, double value, _) {
                        return CircularProgressIndicator(
                          value: value,
                          strokeWidth: 3.5,
                          color: ring,
                          backgroundColor: c.outlineVariant,
                        );
                      },
                    ),
                    Center(
                      child: Text(
                        '$left',
                        semanticsLabel: 'Sisa $left huruf',
                        style: TextStyle(
                          fontSize: _fms.font(12),
                          fontWeight: _fms.bold,
                          color: left == 0 ? c.error : c.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Password field with a reveal button and a four-step strength meter.
class FmsPasswordField extends StatefulWidget {
  const FmsPasswordField({
    super.key,
    required this.label,
    this.controller,
    this.onChanged,
    this.radius,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final double? radius;

  @override
  State<FmsPasswordField> createState() => _FmsPasswordFieldState();
}

class _FmsPasswordFieldState extends State<FmsPasswordField> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.fieldRadius;

  static const Color _success = Color(0xFF16794A);
  static const Color _warning = Color(0xFF9A5700);
  static const List<String> _levels = [
    'Minimal 8 karakter.',
    'Lemah. Minimal 8 karakter, campur huruf dan angka.',
    'Sedang. Tambah huruf besar atau simbol.',
    'Kuat.',
    'Sangat kuat.',
  ];

  late final TextEditingController _text =
      widget.controller ?? TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    if (widget.controller == null) _text.dispose();
    super.dispose();
  }

  // A hint for people, not a security check: always validate on the server.
  int _score(String value) {
    if (value.isEmpty) return 0;
    if (value.length < 8) return 1;
    final int kinds = [
      RegExp('[a-z]'),
      RegExp('[A-Z]'),
      RegExp(r'\d'),
      RegExp(r'[^\w\s]'),
    ].where((RegExp rule) => rule.hasMatch(value)).length;
    return math.min(4, kinds + (value.length >= 14 ? 1 : 0));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int level = _score(_text.text);
    final Color color = switch (level) {
      1 => c.error,
      2 => _warning,
      _ => _success,
    };
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(_radius),
      borderSide: _fms.fieldSide(c),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: TextStyle(
              color: c.onSurface,
              fontSize: _fms.text,
              fontWeight: _fms.bold,
            ),
          ),
        ),
        SizedBox(height: _fms.by(8, 6)),
        Semantics(
          label: widget.label,
          child: TextField(
            cursorColor: c.onSurface,
            controller: _text,
            obscureText: _hidden,
            autofillHints: const [AutofillHints.newPassword],
            style: TextStyle(
              color: c.onSurface,
              fontSize: _fms.by(_fms.font(17), _fms.text),
              fontWeight: _fms.by(_fms.semi, FontWeight.w400),
            ),
            onChanged: (String value) {
              setState(() {});
              widget.onChanged?.call(value);
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: _fms.field(c),
              contentPadding: EdgeInsets.symmetric(
                horizontal: _fms.fieldPad,
                vertical: _fms.by(17, (_fms.fieldHeight - _fms.text * 1.5) / 2),
              ),
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: _fms.fieldSide(c, active: true),
              ),
              suffixIcon: IconButton(
                tooltip: _hidden ? 'Tampilkan kata sandi' : 'Sembunyikan',
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: AnimatedSwitcher(
                  duration: _fms.time(200),
                  child: Icon(
                    _hidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    key: ValueKey<bool>(_hidden),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: _fms.by(8, 6)),
        Row(
          children: [
            for (int i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: ColoredBox(
                    color: c.outlineVariant,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: i < level ? 1 : 0),
                      duration: Duration(milliseconds: 300 + i * 60),
                      curve: Curves.easeOutCubic,
                      builder:
                          (BuildContext context, double t, Widget? child) =>
                              Transform.scale(
                                alignment: Alignment.centerLeft,
                                scaleX: t,
                                child: child,
                              ),
                      child: AnimatedContainer(
                        duration: _fms.time(300),
                        height: _fms.by(7, 4),
                        color: color,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: _fms.by(8, 6)),
        Semantics(
          liveRegion: true,
          child: Text(
            _levels[level],
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: _fms.font(14),
            ),
          ),
        ),
      ],
    );
  }
}

enum _OtpPhase { typing, checking, ok, error }

/// One-time code field. One real input behind the cells keeps autofill working.
class FmsOtpField extends StatefulWidget {
  const FmsOtpField({
    super.key,
    required this.label,
    required this.onCompleted,
    this.length = 6,
    this.radius,
  });

  final String label;

  /// Completes with true when the code is right.
  final Future<bool> Function(String code) onCompleted;
  final int length;
  final double? radius;

  @override
  State<FmsOtpField> createState() => _FmsOtpFieldState();
}

class _FmsOtpFieldState extends State<FmsOtpField>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.fieldRadius;

  static const Color _success = Color(0xFF16794A);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  _OtpPhase _phase = _OtpPhase.typing;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    _shake.dispose();
    super.dispose();
  }

  Future<void> _onChanged(String value) async {
    setState(() => _phase = _OtpPhase.typing);
    if (value.length < widget.length) return;
    setState(() => _phase = _OtpPhase.checking);
    final bool ok = await widget.onCompleted(value);
    if (!mounted) return;
    setState(() => _phase = ok ? _OtpPhase.ok : _OtpPhase.error);
    if (ok) {
      HapticFeedback.mediumImpact();
      return;
    }
    HapticFeedback.heavyImpact();
    _shake.forward(from: 0);
    await Future<void>.delayed(_fms.time(700));
    if (mounted) setState(_text.clear);
  }

  Widget _cell(int i, ColorScheme c) {
    final String digit = i < _text.text.length ? _text.text[i] : '';
    final int cursor = math.min(_text.text.length, widget.length - 1);
    final (Color fill, Color ink) = switch (_phase) {
      _OtpPhase.ok => (_success, Colors.white),
      _OtpPhase.error => (c.error.withValues(alpha: 0.16), c.error),
      _ => (_fms.field(c), c.onSurface),
    };

    return AnimatedContainer(
      duration: Duration(milliseconds: 250 + i * 45),
      height: _fms.fieldHeight + _fms.by(8, 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(
          width: _fms.outlined
              ? (_focus.hasFocus && i == cursor ? 2 : _fms.line)
              : 3,
          color: _focus.hasFocus && i == cursor
              ? _fms.by(c.onSurface, c.primary)
              : _fms.outlined
              ? _fms.edge(c)
              : Colors.transparent,
        ),
      ),
      child: AnimatedSwitcher(
        duration: _fms.time(280),
        switchInCurve: _fms.spring,
        transitionBuilder: (Widget child, Animation<double> a) =>
            ScaleTransition(scale: a, child: child),
        child: Text(
          digit,
          key: ValueKey<String>(digit),
          style: TextStyle(
            color: ink,
            fontSize: _fms.font(26),
            fontWeight: _fms.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String? note = switch (_phase) {
      _OtpPhase.ok => 'Kode cocok.',
      _OtpPhase.error => 'Kode salah. Periksa lagi pesan terakhir.',
      _ => null,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            color: c.onSurface,
            fontSize: _fms.text,
            fontWeight: _fms.bold,
          ),
        ),
        const SizedBox(height: 12),
        AnimatedBuilder(
          animation: _shake,
          builder: (BuildContext context, Widget? child) {
            final double t = _shake.value;
            final double dx = math.sin(t * math.pi * 5) * 10 * (1 - t);
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
          child: Stack(
            children: [
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (int i = 0; i < widget.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: _cell(i, c)),
                    ],
                  ],
                ),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  alwaysIncludeSemantics: true,
                  child: TextField(
                    controller: _text,
                    focusNode: _focus,
                    onChanged: _onChanged,
                    showCursor: false,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                    decoration: InputDecoration(labelText: widget.label),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: Text(
            note ?? '',
            style: TextStyle(
              fontSize: _fms.font(14),
              color: _phase == _OtpPhase.error ? c.error : _success,
            ),
          ),
        ),
      ],
    );
  }
}

/// Large Rupiah amount with automatic dots and quick-add chips.
class FmsRupiahField extends StatefulWidget {
  const FmsRupiahField({
    super.key,
    required this.label,
    this.initial = 0,
    this.exact,
    this.steps = const [10000, 50000],
    this.onChanged,
    this.radius,
  });

  final String label;
  final int initial;

  /// Amount behind the "Uang pas" chip. Leave null to hide the chip.
  final int? exact;
  final List<int> steps;
  final ValueChanged<int>? onChanged;
  final double? radius;

  /// 1250000 becomes "1.250.000".
  static String format(int value) {
    final String digits = value.toString();
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
      out.write(digits[i]);
    }
    return out.toString();
  }

  @override
  State<FmsRupiahField> createState() => _FmsRupiahFieldState();
}

class _FmsRupiahFieldState extends State<FmsRupiahField>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  static const int _max = 999999999;

  late final TextEditingController _text = TextEditingController(
    text: widget.initial == 0 ? '' : FmsRupiahField.format(widget.initial),
  );
  late final AnimationController _bump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    value: 1,
  );
  int _added = 0;
  int _tick = 0;

  int get _value => int.tryParse(_text.text.replaceAll('.', '')) ?? 0;

  @override
  void dispose() {
    _text.dispose();
    _bump.dispose();
    super.dispose();
  }

  void _set(int value, {int added = 0}) {
    final int next = math.min(_max, value);
    setState(() {
      _text.text = FmsRupiahField.format(next);
      _added = added;
      _tick++;
    });
    _bump.forward(from: 0);
    widget.onChanged?.call(next);
  }

  Widget _chip(String label, VoidCallback onTap, ColorScheme c) {
    return Material(
      color: c.primaryContainer,
      borderRadius: BorderRadius.circular(_radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: _fms.by(15, 10),
            vertical: _fms.by(12, 6),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: c.onPrimaryContainer,
              fontSize: _fms.font(15),
              fontWeight: _fms.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int? exact = widget.exact;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: TextStyle(
              color: c.onSurface,
              fontSize: _fms.text,
              fontWeight: _fms.bold,
            ),
          ),
        ),
        SizedBox(height: _fms.by(0, 6)),
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerRight,
          children: [
            AnimatedBuilder(
              animation: _bump,
              builder: (BuildContext context, Widget? child) => Transform.scale(
                alignment: Alignment.centerLeft,
                scale: 1.09 - 0.09 * _fms.spring.transform(_bump.value),
                child: child,
              ),
              child: Semantics(
                label: widget.label,
                child: TextField(
                  cursorColor: c.onSurface,
                  controller: _text,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [_RupiahFormatter()],
                  onChanged: (_) => widget.onChanged?.call(_value),
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: _fms.by(_fms.font(42), _fms.text),
                    fontWeight: _fms.by(_fms.heavy, FontWeight.w400),
                    letterSpacing: _fms.by(-1.2, 0),
                  ),
                  decoration: InputDecoration(
                    filled: _fms.corporate,
                    fillColor: _fms.field(c),
                    isDense: _fms.corporate,
                    contentPadding: _fms.by(
                      const EdgeInsets.symmetric(vertical: 8),
                      EdgeInsets.symmetric(
                        horizontal: _fms.fieldPad,
                        vertical: (_fms.fieldHeight - _fms.text * 1.5) / 2,
                      ),
                    ),
                    hintText: '0',
                    hintStyle: TextStyle(color: c.outlineVariant),
                    prefixText: 'Rp ',
                    prefixStyle: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.by(_fms.font(20), _fms.text),
                      fontWeight: _fms.by(_fms.bold, FontWeight.w400),
                    ),
                    enabledBorder: _fms.corporate
                        ? OutlineInputBorder(
                            borderRadius: BorderRadius.circular(_radius),
                            borderSide: _fms.fieldSide(c),
                          )
                        : UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: c.outlineVariant,
                              width: 3,
                            ),
                          ),
                    focusedBorder: _fms.corporate
                        ? OutlineInputBorder(
                            borderRadius: BorderRadius.circular(_radius),
                            borderSide: _fms.fieldSide(c, active: true),
                          )
                        : UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: c.onSurface,
                              width: 3,
                            ),
                          ),
                  ),
                ),
              ),
            ),
            if (_added > 0)
              IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey<int>(_tick),
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: _fms.time(800),
                  builder: (BuildContext context, double t, Widget? child) {
                    return Opacity(
                      opacity: t < 0.4 ? t / 0.4 : (1 - t) / 0.6,
                      child: Transform.translate(
                        offset: Offset(0, 20 - 54 * t),
                        child: child,
                      ),
                    );
                  },
                  child: Text(
                    '+${FmsRupiahField.format(_added)}',
                    style: TextStyle(
                      color: c.onPrimaryContainer,
                      fontSize: _fms.text,
                      fontWeight: _fms.heavy,
                    ),
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: _fms.by(12, 8)),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final int step in widget.steps)
              _chip(
                '+${FmsRupiahField.format(step)}',
                () => _set(_value + step, added: step),
                c,
              ),
            if (exact != null) _chip('Uang pas', () => _set(exact), c),
          ],
        ),
      ],
    );
  }
}

class _RupiahFormatter extends TextInputFormatter {
  const _RupiahFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return TextEditingValue.empty;
    if (digits.length > 9) return oldValue;
    final String text = FmsRupiahField.format(int.parse(digits));

    // Keep the caret next to the same digit while the dots move around it.
    final int end = newValue.selection.end.clamp(0, newValue.text.length);
    int tail = newValue.text
        .substring(end)
        .replaceAll(RegExp(r'\D'), '')
        .length;
    int caret = text.length;
    while (caret > 0 && tail > 0) {
      caret--;
      if (text[caret] != '.') tail--;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret),
    );
  }
}

/// Switch row. The thumb stretches while pressed and lands with a check mark.
class FmsSwitch extends StatefulWidget {
  const FmsSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.caption,
    this.radius,
  });

  final String label;
  final String? caption;
  final bool value;
  final ValueChanged<bool> onChanged;
  final double? radius;

  @override
  State<FmsSwitch> createState() => _FmsSwitchState();
}

class _FmsSwitchState extends State<FmsSwitch> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  bool _down = false;

  void _press(bool down) => setState(() => _down = down);
  void _toggle() => widget.onChanged(!widget.value);

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String? caption = widget.caption;

    return MergeSemantics(
      child: Semantics(
        toggled: widget.value,
        onTap: _toggle,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _press(true),
          onTapUp: (_) => _press(false),
          onTapCancel: () => _press(false),
          onTap: _toggle,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: _fms.by(10, 8)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: _fms.text,
                          fontWeight: _fms.bold,
                        ),
                      ),
                      if (caption != null)
                        Text(
                          caption,
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: _fms.font(14),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                AnimatedContainer(
                  duration: _fms.time(250),
                  width: _fms.by(68, 40),
                  height: _fms.by(40, 24),
                  padding: EdgeInsets.all(_fms.by(5, 3)),
                  decoration: BoxDecoration(
                    color: widget.value
                        ? c.primary
                        : _fms.by(
                            c.outlineVariant,
                            c.onSurfaceVariant.withValues(alpha: 0.55),
                          ),
                    borderRadius: BorderRadius.circular(
                      _fms.by((_radius * 1.4).clamp(8.0, 20.0), 99),
                    ),
                  ),
                  child: AnimatedAlign(
                    duration: _fms.duration,
                    curve: _fms.spring,
                    alignment: widget.value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: _fms.time(180),
                      width: _down ? _fms.by(39, 21) : _fms.by(30, 18),
                      height: _fms.by(30, 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          _fms.by((_radius * 1.1).clamp(5.0, 15.0), 99),
                        ),
                      ),
                      child: AnimatedScale(
                        scale: widget.value && !_fms.corporate ? 1 : 0,
                        duration: _fms.time(260),
                        curve: _fms.spring,
                        child: Icon(
                          Icons.check_rounded,
                          size: _fms.by(22, 14),
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Task list with drawn check marks, strike-through and a progress bar.
class FmsChecklist extends StatefulWidget {
  const FmsChecklist({
    super.key,
    required this.title,
    required this.items,
    this.initial = const {},
    this.onChanged,
    this.radius,
  });

  final String title;
  final List<String> items;
  final Set<int> initial;
  final ValueChanged<Set<int>>? onChanged;
  final double? radius;

  @override
  State<FmsChecklist> createState() => _FmsChecklistState();
}

class _FmsChecklistState extends State<FmsChecklist> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  late final Set<int> _done = {...widget.initial};

  void _toggle(int i) {
    setState(() {
      if (!_done.add(i)) _done.remove(i);
    });
    widget.onChanged?.call({..._done});
  }

  Widget _row(int i, ColorScheme c) {
    final bool on = _done.contains(i);

    return Semantics(
      checked: on,
      label: widget.items[i],
      excludeSemantics: true,
      onTap: () => _toggle(i),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _toggle(i),
        child: SizedBox(
          height: _fms.by(46, 34),
          child: Row(
            children: [
              AnimatedContainer(
                duration: _fms.time(200),
                width: _fms.control,
                height: _fms.control,
                decoration: BoxDecoration(
                  color: on ? c.primary : c.primary.withValues(alpha: 0),
                  borderRadius: BorderRadius.circular(
                    (_radius * 0.6).clamp(4.0, 14.0),
                  ),
                  border: Border.all(
                    color: on ? c.primary : c.outlineVariant,
                    width: 2.5,
                  ),
                ),
                child: AnimatedScale(
                  scale: on ? 1 : 0,
                  duration: _fms.time(320),
                  curve: _fms.spring,
                  child: Icon(
                    Icons.check_rounded,
                    size: _fms.control * 20 / 28,
                    color: c.onPrimary,
                  ),
                ),
              ),
              SizedBox(width: _fms.by(13, 10)),
              Flexible(
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: _fms.time(300),
                      style: TextStyle(
                        color: on ? c.onSurfaceVariant : c.onSurface,
                        fontSize: _fms.text,
                        fontWeight: _fms.semi,
                      ),
                      child: Text(
                        widget.items[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedFractionallySizedBox(
                          duration: _fms.time(350),
                          curve: Curves.easeOut,
                          alignment: Alignment.centerLeft,
                          widthFactor: on ? 1 : 0,
                          child: Container(
                            height: 2,
                            color: c.onSurfaceVariant,
                          ),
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
    final int total = widget.items.length;
    final bool finished = _done.length == total;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.title,
                style: TextStyle(
                  color: c.onSurface,
                  fontSize: _fms.font(18),
                  fontWeight: _fms.heavy,
                ),
              ),
            ),
            Semantics(
              liveRegion: true,
              child: Text(
                finished ? 'Selesai' : '${_done.length} dari $total',
                style: TextStyle(
                  color: c.onSurfaceVariant,
                  fontSize: _fms.font(15),
                  fontWeight: _fms.semi,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: ColoredBox(
            color: c.outlineVariant,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: total == 0 ? 0 : _done.length / total),
              duration: _fms.duration,
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double t, Widget? child) =>
                  Transform.scale(
                    alignment: Alignment.centerLeft,
                    scaleX: t,
                    child: child,
                  ),
              child: Container(height: 8, color: c.primary),
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < total; i++) _row(i, c),
      ],
    );
  }
}

class FmsOption {
  const FmsOption(this.title, {this.caption, this.trailing});

  final String title;
  final String? caption;
  final String? trailing;
}

/// Single choice cards. One colored marker glides between them.
class FmsRadioCards extends StatelessWidget {
  const FmsRadioCards({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.radius,
  });

  final List<FmsOption> options;
  final int selected;
  final ValueChanged<int> onChanged;
  final double? radius;
  static const double _gap = 8;

  Widget _card(int i, double height, ColorScheme c, FmsTokens fms) {
    final FmsOption option = options[i];
    final bool on = i == selected;
    final String? caption = option.caption;
    final String? trailing = option.trailing;
    final Color ink = on ? fms.by(c.onPrimary, c.onSurface) : c.onSurface;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(i),
        child: Container(
          height: height,
          padding: EdgeInsets.symmetric(horizontal: fms.by(17, 14)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular((radius ?? fms.fieldRadius)),
            border: Border.all(
              color: on
                  ? fms.by(Colors.transparent, c.primary)
                  : c.outlineVariant,
              width: fms.line,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontSize: fms.text,
                        fontWeight: fms.bold,
                      ),
                    ),
                    if (caption != null)
                      Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: on && !fms.corporate
                              ? ink
                              : c.onSurfaceVariant,
                          fontSize: fms.font(14),
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 12),
                Text(
                  trailing,
                  style: TextStyle(
                    color: ink,
                    fontSize: fms.font(15),
                    fontWeight: fms.bold,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final double radius = this.radius ?? fms.fieldRadius;
    final ColorScheme c = Theme.of(context).colorScheme;
    final double height = MediaQuery.textScalerOf(context)
        .scale(fms.by(66, 56));

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedPositioned(
          duration: fms.duration,
          curve: fms.spring,
          top: selected * (height + _gap),
          left: 0,
          right: 0,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fms.pick(c),
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(height: _gap),
              _card(i, height, c, fms),
            ],
          ],
        ),
      ],
    );
  }
}

/// Slider with a value bubble that leans against the direction of travel.
class FmsSlider extends StatefulWidget {
  const FmsSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.unit = '',
    this.radius,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final String unit;
  final double? radius;

  @override
  State<FmsSlider> createState() => _FmsSliderState();
}

class _FmsSliderState extends State<FmsSlider> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  double get _thumb => _fms.by(34, 20);

  Timer? _rest;
  double _tilt = 0;
  bool _down = false;

  @override
  void dispose() {
    _rest?.cancel();
    super.dispose();
  }

  void _moveTo(double dx, double width) {
    final double t = ((dx - _thumb / 2) / (width - _thumb)).clamp(0.0, 1.0);
    final double next = widget.min + (widget.max - widget.min) * t;
    final double range = widget.max - widget.min;
    setState(() {
      _tilt = ((widget.value - next) / range * 8).clamp(-1.0, 1.0) * 0.07;
    });
    _rest?.cancel();
    _rest = Timer(_fms.time(70), () {
      if (mounted) setState(() => _tilt = 0);
    });
    widget.onChanged(next);
  }

  double _nudged(int dir) {
    final double step = (widget.max - widget.min) / 20;
    return (widget.value + step * dir).clamp(widget.min, widget.max);
  }

  String _label(double value) => '${value.round()} ${widget.unit}'.trim();

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String text = _label(widget.value);
    final double t = ((widget.value - widget.min) / (widget.max - widget.min))
        .clamp(0.0, 1.0);

    return Semantics(
      slider: true,
      value: text,
      increasedValue: _label(_nudged(1)),
      decreasedValue: _label(_nudged(-1)),
      onIncrease: () => widget.onChanged(_nudged(1)),
      onDecrease: () => widget.onChanged(_nudged(-1)),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double width = box.maxWidth;
          final double center = _thumb / 2 + (width - _thumb) * t;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (DragStartDetails d) {
              setState(() => _down = true);
              _moveTo(d.localPosition.dx, width);
            },
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                _moveTo(d.localPosition.dx, width),
            onHorizontalDragEnd: (_) => setState(() => _down = false),
            onTapDown: (TapDownDetails d) => _moveTo(d.localPosition.dx, width),
            child: SizedBox(
              width: width,
              height: 96,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: _fms.by(66, 70),
                    height: _fms.by(14, 6),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.outlineVariant,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: _fms.by(66, 70),
                    width: center,
                    height: _fms.by(14, 6),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                  Positioned(
                    left: center - _thumb / 2,
                    top: 73 - _thumb / 2,
                    child: AnimatedScale(
                      scale: _down && _fms.lively ? 1.18 : 1,
                      duration: _fms.time(300),
                      curve: _fms.spring,
                      child: Container(
                        width: _thumb,
                        height: _thumb,
                        decoration: BoxDecoration(
                          color: c.surface,
                          border: Border.all(
                            color: c.primary,
                            width: _fms.by(5, 2),
                          ),
                          borderRadius: BorderRadius.circular(
                            _fms.by((_radius * 1.2).clamp(7.0, 17.0), 99),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: center,
                    top: _fms.by(8, 26),
                    child: FractionalTranslation(
                      translation: const Offset(-0.5, 0),
                      child: AnimatedRotation(
                        turns: _tilt,
                        alignment: const Alignment(0, 2),
                        duration: _fms.time(400),
                        curve: _fms.spring,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: _fms.by(13, 8),
                            vertical: _fms.by(7, 3),
                          ),
                          decoration: BoxDecoration(
                            color: c.onSurface,
                            borderRadius: BorderRadius.circular(_radius),
                          ),
                          child: Text(
                            text,
                            style: TextStyle(
                              color: c.surface,
                              fontSize: _fms.font(15),
                              fontWeight: _fms.bold,
                            ),
                          ),
                        ),
                      ),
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

/// Quantity stepper with rolling digits. Hold a button to repeat.
class FmsStepper extends StatefulWidget {
  const FmsStepper({
    super.key,
    this.value = 0,
    this.min = 0,
    this.max = 99,
    this.onChanged,
    this.radius,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int>? onChanged;
  final double? radius;

  @override
  State<FmsStepper> createState() => _FmsStepperState();
}

class _FmsStepperState extends State<FmsStepper> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  late int _value = widget.value;
  int _dir = 1;
  Timer? _repeat;

  void _step(int dir) {
    final int next = (_value + dir).clamp(widget.min, widget.max);
    if (next == _value) {
      _stop();
      HapticFeedback.heavyImpact();
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _dir = dir;
      _value = next;
    });
    widget.onChanged?.call(next);
  }

  void _hold(int dir, int wait) {
    _repeat = Timer(Duration(milliseconds: wait), () {
      _step(dir);
      if (_repeat != null) _hold(dir, (wait * 0.85).round().clamp(60, 220));
    });
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  Widget _button(int dir, ColorScheme c) {
    final bool add = dir > 0;
    final bool enabled = add ? _value < widget.max : _value > widget.min;

    return Semantics(
      button: true,
      enabled: enabled,
      label: add ? 'Tambah' : 'Kurangi',
      child: GestureDetector(
        onLongPressStart: (_) => _hold(dir, 220),
        onLongPressEnd: (_) => _stop(),
        onLongPressCancel: _stop,
        child: Material(
          color: _fms.corporate
              ? Colors.transparent
              : add
              ? c.primary
              : c.surface,
          borderRadius: BorderRadius.circular(_radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _step(dir),
            child: SizedBox.square(
              dimension: _fms.buttonHeight + _fms.by(8, 0),
              child: AnimatedOpacity(
                opacity: enabled ? 1 : 0.35,
                duration: _fms.time(200),
                child: Icon(
                  add ? Icons.add_rounded : Icons.remove_rounded,
                  size: _fms.by(28, 20),
                  color: add && !_fms.corporate ? c.onPrimary : c.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Container(
        padding: EdgeInsets.all(_fms.by(6, 0)),
        decoration: BoxDecoration(
          color: _fms.by(c.surfaceContainerHighest, c.surface),
          borderRadius: BorderRadius.circular(_radius + _fms.by(6, 0)),
          border: _fms.corporate
              ? Border.all(color: _fms.edge(c), width: _fms.line)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _button(-1, c),
            SizedBox(
              width: _fms.by(84, 48),
              height: _fms.buttonHeight + _fms.by(8, 0),
              child: ClipRect(
                child: AnimatedSwitcher(
                  duration: _fms.time(260),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (Widget child, Animation<double> a) {
                    final bool incoming = child.key == ValueKey<int>(_value);
                    final double from = incoming ? _dir * 1.0 : _dir * -1.0;
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: Offset(0, from),
                        end: Offset.zero,
                      ).animate(a),
                      child: child,
                    );
                  },
                  child: Center(
                    key: ValueKey<int>(_value),
                    child: Text(
                      '$_value',
                      semanticsLabel: 'Jumlah $_value',
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: _fms.by(_fms.font(30), _fms.text),
                        fontWeight: _fms.by(_fms.heavy, _fms.semi),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _button(1, c),
          ],
        ),
      ),
    );
  }
}

/// Star rating. Stars pop one after another and the meaning is spelled out.
class FmsRating extends StatefulWidget {
  const FmsRating({
    super.key,
    required this.title,
    this.value = 0,
    this.onChanged,
  });

  final String title;
  final int value;
  final ValueChanged<int>? onChanged;

  @override
  State<FmsRating> createState() => _FmsRatingState();
}

class _FmsRatingState extends State<FmsRating>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);

  static const List<String> _words = [
    'Ketuk bintangnya',
    'Kecewa',
    'Kurang',
    'Cukup',
    'Puas',
    'Sangat puas',
  ];

  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
    value: 1,
  );
  late int _value = widget.value;

  void _pick(int value) {
    HapticFeedback.selectionClick();
    setState(() => _value = value);
    _pop.forward(from: 0);
    widget.onChanged?.call(value);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  Widget _star(int i, ColorScheme c) {
    final bool on = i <= _value;
    final double start = (i - 1) * 0.08;

    return Semantics(
      button: true,
      selected: i == _value,
      label: '$i bintang, ${_words[i].toLowerCase()}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _pick(i),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: AnimatedBuilder(
            animation: _pop,
            builder: (BuildContext context, Widget? child) {
              final double t = on
                  ? Interval(
                      start,
                      start + 0.6,
                      curve: _fms.spring,
                    ).transform(_pop.value)
                  : 1;
              return Transform.rotate(
                angle: (1 - t) * -1.2,
                child: Transform.scale(scale: 0.2 + 0.8 * t, child: child),
              );
            },
            child: Icon(
              Icons.star_rounded,
              size: _fms.by(48, 28),
              color: on ? c.primary : c.outlineVariant,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.title,
          style: TextStyle(
            color: c.onSurface,
            fontSize: _fms.font(18),
            fontWeight: _fms.heavy,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [for (int i = 1; i <= 5; i++) _star(i, c)],
          ),
        ),
        AnimatedSwitcher(
          duration: _fms.time(180),
          child: Text(
            _words[_value],
            key: ValueKey<int>(_value),
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: _fms.text,
              fontWeight: _fms.bold,
            ),
          ),
        ),
      ],
    );
  }
}

/// Dropdown whose list unfolds over the field itself.
class FmsDropdown extends StatefulWidget {
  const FmsDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    this.radius,
  });

  final String label;
  final List<String> items;
  final String value;
  final ValueChanged<String> onChanged;
  final double? radius;

  @override
  State<FmsDropdown> createState() => _FmsDropdownState();
}

class _FmsDropdownState extends State<FmsDropdown>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.fieldRadius;

  double get _row => _fms.by(46, _fms.cellHeight - 4);

  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    reverseDuration: const Duration(milliseconds: 160),
  );

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  void _show() {
    _portal.show();
    _open.forward(from: 0);
  }

  Future<void> _hide() async {
    await _open.reverse();
    if (mounted) _portal.hide();
  }

  Widget _option(int i, ColorScheme c) {
    final String item = widget.items[i];
    final bool on = item == widget.value;
    final double start = (i * 0.07).clamp(0.0, 0.5);

    return AnimatedBuilder(
      animation: _open,
      builder: (BuildContext context, Widget? child) {
        final double t = Interval(
          start,
          start + 0.5,
          curve: Curves.easeOutCubic,
        ).transform(_open.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, -12 * (1 - t)),
            child: child,
          ),
        );
      },
      child: Semantics(
        selected: on,
        child: Material(
          color: on ? _fms.pick(c) : c.surface,
          borderRadius: BorderRadius.circular(_radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              widget.onChanged(item);
              _hide();
            },
            child: Container(
              height: _row,
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.symmetric(horizontal: _fms.by(12, 10)),
              child: Text(
                item,
                style: TextStyle(
                  color: on ? _fms.onPick(c) : c.onSurface,
                  fontSize: _fms.text,
                  fontWeight: on ? _fms.bold : _fms.semi,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _menu(ColorScheme c) {
    return TapRegion(
      onTapOutside: (_) => _hide(),
      child: AnimatedBuilder(
        animation: _open,
        builder: (BuildContext context, Widget? child) => Transform(
          alignment: Alignment.topCenter,
          transform: Matrix4.diagonal3Values(
            1,
            0.4 + 0.6 * _fms.spring.transform(_open.value),
            1,
          ),
          child: child,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(_radius + _fms.by(6, 4)),
            border: Border.all(color: c.outlineVariant, width: _fms.line),
            boxShadow: _fms.lift(),
          ),
          child: Padding(
            padding: EdgeInsets.all(_fms.by(6, 4)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < widget.items.length; i++) _option(i, c),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: TextStyle(
              color: c.onSurface,
              fontSize: _fms.text,
              fontWeight: _fms.bold,
            ),
          ),
        ),
        SizedBox(height: _fms.by(8, 6)),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            return OverlayPortal(
              controller: _portal,
              overlayChildBuilder: (BuildContext context) => Positioned(
                width: box.maxWidth,
                child: CompositedTransformFollower(
                  link: _link,
                  showWhenUnlinked: false,
                  child: _menu(c),
                ),
              ),
              child: CompositedTransformTarget(
                link: _link,
                child: Semantics(
                  button: true,
                  label: widget.label,
                  child: Material(
                    color: _fms.field(c),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_radius),
                      side: _fms.fieldSide(
                        c,
                        active: _fms.outlined && _portal.isShowing,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _show,
                      child: Container(
                        height: _fms.fieldHeight,
                        padding: EdgeInsets.fromLTRB(
                          _fms.fieldPad,
                          0,
                          _fms.fieldPad - 3,
                          0,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.value,
                                style: TextStyle(
                                  color: c.onSurface,
                                  fontSize: _fms.text,
                                  fontWeight: _fms.by(
                                    _fms.bold,
                                    FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                            Icon(
                              Icons.expand_more_rounded,
                              size: _fms.by(24, 20),
                              color: c.onSurface,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Multi-select filter chips that widen to make room for a check mark.
class FmsFilterChips extends StatelessWidget {
  const FmsFilterChips({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.radius,
  });

  final List<String> items;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final double? radius;

  void _toggle(String item) {
    final Set<String> next = {...selected};
    if (!next.add(item)) next.remove(item);
    onChanged(next);
  }

  Widget _chip(String item, ColorScheme c, FmsTokens fms) {
    final bool on = selected.contains(item);
    final Color ink = on ? fms.onPick(c) : c.onSurface;
    final BorderRadius corner = BorderRadius.circular(
      fms.by(
        ((radius ?? fms.radius) * 1.4).clamp(8.0, 22.0),
        fms.smallRadius * 1.5,
      ),
    );

    return Semantics(
      button: true,
      selected: on,
      child: AnimatedContainer(
        duration: fms.time(220),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: on ? fms.pick(c) : fms.pick(c).withValues(alpha: 0),
          borderRadius: corner,
          border: Border.all(
            color: on ? fms.pick(c) : c.outlineVariant,
            width: fms.line,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => _toggle(item),
            child: SizedBox(
              height: fms.chipHeight - fms.by(4, 0),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: fms.buttonPad - fms.by(7, 5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSize(
                      duration: fms.time(250),
                      curve: Curves.easeOut,
                      child: on
                          ? Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: TweenAnimationBuilder<double>(
                                tween: Tween<double>(begin: 0, end: 1),
                                duration: fms.time(380),
                                curve: fms.spring,
                                builder: (
                                  BuildContext context,
                                  double t,
                                  Widget? child,
                                ) => Transform.scale(scale: t, child: child),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: fms.by(20, 16),
                                  color: ink,
                                ),
                              ),
                            )
                          : SizedBox(height: fms.by(20, 16)),
                    ),
                    Text(
                      item,
                      style: TextStyle(
                        color: ink,
                        fontSize: fms.font(fms.by(15, 14)),
                        fontWeight: fms.by(fms.bold, fms.semi),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;

    return Wrap(
      spacing: fms.by(9, fms.gap),
      runSpacing: fms.by(9, fms.gap),
      children: [for (final String item in items) _chip(item, c, fms)],
    );
  }
}

/// Search button that unfolds into a field and highlights the matches.
class FmsSearch extends StatefulWidget {
  const FmsSearch({
    super.key,
    required this.items,
    required this.onPicked,
    this.hint = 'Cari',
    this.radius,
  });

  final List<String> items;
  final ValueChanged<String> onPicked;
  final String hint;
  final double? radius;

  @override
  State<FmsSearch> createState() => _FmsSearchState();
}

class _FmsSearchState extends State<FmsSearch> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.fieldRadius;

  double get _size => _fms.by(60, _fms.fieldHeight);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _open = false;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _toggle(bool open) {
    setState(() => _open = open);
    if (open) {
      _focus.requestFocus();
    } else {
      _text.clear();
      _focus.unfocus();
    }
  }

  void _pick(String item) {
    setState(() => _text.text = item);
    _focus.unfocus();
    widget.onPicked(item);
  }

  Widget _result(String item, String query, int index, ColorScheme c) {
    final int at = item.toLowerCase().indexOf(query);
    final int end = at + query.length;

    return TweenAnimationBuilder<double>(
      key: ValueKey<String>(item),
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 220 + index * 50),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, Widget? child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, -10 * (1 - t)),
          child: child,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(_radius),
          onTap: () => _pick(item),
          child: Container(
            height: _fms.by(44, 34),
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.symmetric(horizontal: _fms.fieldPad),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: item.substring(0, at)),
                  TextSpan(
                    text: item.substring(at, end),
                    style: TextStyle(
                      color: _fms.by(c.onPrimary, c.onPrimaryContainer),
                      backgroundColor: _fms.by(c.primary, c.primaryContainer),
                    ),
                  ),
                  TextSpan(text: item.substring(end)),
                ],
              ),
              style: TextStyle(color: c.onSurface, fontSize: _fms.text),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    // Corporate always shows the whole field; Global opens it from a button.
    final bool wide = _open || _fms.corporate;
    final Color ink = wide ? c.onSurface : c.onPrimary;
    final String query = _text.text.trim().toLowerCase();
    final List<String> hits = widget.items
        .where((String item) => item.toLowerCase().contains(query))
        .toList();

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: _fms.time(420),
            curve: Curves.easeOutQuint,
            width: wide ? box.maxWidth : _size,
            height: _size,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: wide ? _fms.field(c) : c.primary,
              borderRadius: BorderRadius.circular(_radius * _fms.by(1.2, 1)),
              border: _fms.outlined && wide
                  ? Border.fromBorderSide(_fms.fieldSide(c, active: _open))
                  : null,
            ),
            child: Material(
              type: MaterialType.transparency,
              // Lay the row out at its final width while the box still grows.
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: wide ? box.maxWidth : _size,
                maxWidth: wide ? box.maxWidth : _size,
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: _size,
                      child: IconButton(
                        tooltip: 'Buka pencarian',
                        onPressed: () => _toggle(true),
                        icon: Icon(
                          Icons.search_rounded,
                          size: _fms.by(24, 20),
                          color: ink,
                        ),
                      ),
                    ),
                    if (wide) ...[
                      Expanded(
                        child: TextField(
                          cursorColor: c.onSurface,
                          onTap: () => _open ? null : _toggle(true),
                          controller: _text,
                          focusNode: _focus,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(
                            color: ink,
                            fontSize: _fms.by(_fms.font(17), _fms.text),
                            fontWeight: _fms.by(_fms.semi, FontWeight.w400),
                          ),
                          decoration: InputDecoration(
                            hintText: widget.hint,
                            hintStyle: TextStyle(color: c.onSurfaceVariant),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            isCollapsed: true,
                            filled: false,
                          ),
                        ),
                      ),
                      if (_open)
                        IconButton(
                          tooltip: 'Tutup pencarian',
                          onPressed: () => _toggle(false),
                          icon: Icon(
                            Icons.close_rounded,
                            size: _fms.by(24, 20),
                            color: ink,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (_open) ...[
            const SizedBox(height: 8),
            for (final (int i, String item) in hits.indexed)
              _result(item, query, i, c),
            if (hits.isEmpty)
              Padding(
                padding: const EdgeInsets.all(17),
                child: Text(
                  'Tidak ada "${_text.text}". Coba kata lain.',
                  style: TextStyle(
                    color: c.onSurfaceVariant,
                    fontSize: _fms.text,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Month calendar in Indonesian. Weeks start on Monday.
class FmsCalendar extends StatefulWidget {
  const FmsCalendar({super.key, this.selected, this.onChanged, this.radius});

  final DateTime? selected;
  final ValueChanged<DateTime>? onChanged;
  final double? radius;

  @override
  State<FmsCalendar> createState() => _FmsCalendarState();
}

class _FmsCalendarState extends State<FmsCalendar> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const List<String> _days = [
    'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min', //
  ];
  static const List<String> _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _picked = DateUtils.dateOnly(widget.selected ?? _today);
  late DateTime _month = DateTime(_picked.year, _picked.month);
  int _dir = 1;

  void _move(int dir) {
    setState(() {
      _dir = dir;
      _month = DateTime(_month.year, _month.month + dir);
    });
  }

  void _pick(DateTime day) {
    setState(() => _picked = day);
    widget.onChanged?.call(day);
  }

  Widget _day(int number, ColorScheme c) {
    final DateTime date = DateTime(_month.year, _month.month, number);
    final bool on = date == _picked;

    return Semantics(
      button: true,
      selected: on,
      label: '$number ${_months[date.month - 1]} ${date.year}',
      excludeSemantics: true,
      onTap: () => _pick(date),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _pick(date),
        child: TweenAnimationBuilder<double>(
          key: ValueKey<bool>(on),
          tween: Tween<double>(begin: on ? 0.5 : 1, end: 1),
          duration: _fms.duration,
          curve: _fms.spring,
          builder: (BuildContext context, double t, Widget? child) =>
              Transform.scale(scale: t, child: child),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? c.primary : null,
              borderRadius: BorderRadius.circular(_radius),
              border: date == _today
                  ? Border.all(color: c.primary, width: 2)
                  : null,
            ),
            child: Text(
              '$number',
              style: TextStyle(
                color: on ? c.onPrimary : c.onSurface,
                fontSize: _fms.font(15),
                fontWeight: on ? _fms.heavy : _fms.semi,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _grid(ColorScheme c) {
    final int count = DateUtils.getDaysInMonth(_month.year, _month.month);
    final int blanks = _month.weekday - 1;

    return GridView.count(
      key: ValueKey<DateTime>(_month),
      crossAxisCount: 7,
      childAspectRatio: 1.15,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (int i = 0; i < blanks; i++) const SizedBox.shrink(),
        for (int day = 1; day <= count; day++) _day(day, c),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Container(
      width: _fms.by(344, 296),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(_radius + 10),
        border: Border.all(color: c.outlineVariant, width: _fms.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Bulan sebelumnya',
                onPressed: () => _move(-1),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              Expanded(
                child: Text(
                  '${_months[_month.month - 1]} ${_month.year}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: _fms.font(17),
                    fontWeight: _fms.heavy,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Bulan berikutnya',
                onPressed: () => _move(1),
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final String day in _days)
                Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.2),
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.font(13),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: _fms.by(240, 206),
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: _fms.time(340),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (Widget child, Animation<double> a) {
                  final bool incoming = child.key == ValueKey<DateTime>(_month);
                  final double from = incoming ? _dir * 1.0 : _dir * -1.0;
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(from, 0),
                      end: Offset.zero,
                    ).animate(a),
                    child: child,
                  );
                },
                child: _grid(c),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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

/// Kolom tanggal: ketik bebas (24/12/2026, 24 des, besok) atau pilih di kalender.
class FmsDateField extends StatefulWidget {
  const FmsDateField({
    super.key,
    this.label,
    this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.holidays = const {},
    this.radius,
  });

  final String? label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime? first;
  final DateTime? last;

  /// Hari libur dan namanya, misalnya `{DateTime(2026, 12, 25): 'Natal'}`.
  final Map<DateTime, String> holidays;
  final double? radius;

  @override
  State<FmsDateField> createState() => _FmsDateFieldState();
}

class _FmsDateFieldState extends State<FmsDateField> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  late DateTime? _value = widget.value;
  bool _open = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _accept();
      setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_focus.hasFocus) _show();
  }

  @override
  void didUpdateWidget(FmsDateField old) {
    super.didUpdateWidget(old);
    if (FmsDates.same(widget.value, old.value)) return;
    _value = widget.value;
    _show();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _shown => _value == null ? '' : FmsDates.long(_value!, _fms);
  void _show() => _text.text = _shown;

  bool _allowed(DateTime d) =>
      (widget.first == null || !d.isBefore(FmsDates.day(widget.first!))) &&
      (widget.last == null || !d.isAfter(widget.last!));

  void _pick(DateTime? date) {
    setState(() {
      _value = date;
      _error = null;
      _open = false;
    });
    _show();
    widget.onChanged(date);
  }

  void _accept() {
    final String text = _text.text.trim();
    if (text == _shown) return;
    if (text.isEmpty) return _pick(null);
    final DateTime? date = FmsDates.parse(text, _fms);
    if (date != null && _allowed(date)) return _pick(date);
    final String from = widget.first == null
        ? ''
        : ' ${_fms.say('dari', 'from')} ${FmsDates.short(widget.first!, _fms)}';
    final String to = widget.last == null
        ? ''
        : ' ${_fms.say('sampai', 'to')} ${FmsDates.short(widget.last!, _fms)}';
    setState(
      () => _error = date == null
          ? _fms.say(
              'Tulis seperti 24/12/2026 atau 24 des.',
              'Write it like 24/12/2026 or 24 dec.',
            )
          : '${_fms.say('Pilih tanggal', 'Pick a date')}$from$to.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = FmsDates.day(DateTime.now());
    return FmsFieldBox(
      label: widget.label,
      error: _error,
      active: _focus.hasFocus || _open,
      radius: widget.radius,
      padding: EdgeInsetsDirectional.only(start: _fms.fieldPad, end: 4),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        width: 312,
        onClose: () => setState(() => _open = false),
        panel: (BuildContext context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FmsCalendarView(
              month:
                  _value ?? (_allowed(today) ? today : widget.first ?? today),
              from: _value,
              first: widget.first,
              last: widget.last,
              holidays: widget.holidays,
              onPick: _pick,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FmsTextTap(
                  _fms.say('Hari ini', 'Today'),
                  onTap: _allowed(today) ? () => _pick(today) : null,
                ),
                FmsTextTap(
                  _fms.say('Kosongkan', 'Clear'),
                  onTap: _value == null ? null : () => _pick(null),
                ),
              ],
            ),
          ],
        ),
        child: box,
      ),
      child: Row(
        children: [
          Expanded(
            child: FmsPlainInput(
              controller: _text,
              focusNode: _focus,
              label: widget.label,
              hint: _fms.say('24/12/2026', '24/12/2026'),
              keyboardType: TextInputType.datetime,
              onSubmitted: _accept,
            ),
          ),
          FmsIconTap(
            Icons.calendar_today_outlined,
            iconSize: 19,
            label: _fms.say('Buka kalender', 'Open the calendar'),
            onTap: () => setState(() => _open = !_open),
          ),
        ],
      ),
    );
  }
}

/// Dua tanggal dalam satu kolom, dengan pintasan seperti 30 hari terakhir.
class FmsDateRangeField extends StatefulWidget {
  const FmsDateRangeField({
    super.key,
    this.label,
    this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.radius,
  });

  final String? label;
  final DateTimeRange? value;
  final ValueChanged<DateTimeRange> onChanged;
  final DateTime? first;
  final DateTime? last;
  final double? radius;

  @override
  State<FmsDateRangeField> createState() => _FmsDateRangeFieldState();
}

class _FmsDateRangeFieldState extends State<FmsDateRangeField> {
  FmsTokens get _fms => FmsTokens.of(context);

  late DateTimeRange? _value = widget.value;
  DateTime? _start; // the first tap, while waiting for the second
  bool _open = false;

  @override
  void didUpdateWidget(FmsDateRangeField old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) _value = widget.value;
  }

  void _set(DateTimeRange range) {
    setState(() {
      _value = range;
      _start = null;
      _open = false;
    });
    widget.onChanged(range);
  }

  void _pick(DateTime day) {
    final DateTime? start = _start;
    if (start == null) return setState(() => _start = day);
    // The two taps may come in any order.
    _set(
      day.isBefore(start)
          ? DateTimeRange(start: day, end: start)
          : DateTimeRange(start: start, end: day),
    );
  }

  List<(String, DateTimeRange)> _shortcuts() {
    final DateTime now = FmsDates.day(DateTime.now());
    DateTimeRange last(int days) => DateTimeRange(
      start: DateTime(now.year, now.month, now.day - days + 1),
      end: now,
    );
    return [
      (_fms.say('7 hari terakhir', 'Last 7 days'), last(7)),
      (_fms.say('30 hari terakhir', 'Last 30 days'), last(30)),
      (
        _fms.say('Bulan ini', 'This month'),
        DateTimeRange(start: DateTime(now.year, now.month), end: now),
      ),
      (
        _fms.say('Bulan lalu', 'Last month'),
        DateTimeRange(
          start: DateTime(now.year, now.month - 1),
          end: DateTime(now.year, now.month, 0),
        ),
      ),
    ];
  }

  Widget _panel(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          children: [
            for (final (String name, DateTimeRange range) in _shortcuts())
              FmsTextTap(name, onTap: () => _set(range)),
          ],
        ),
        Divider(height: 14, thickness: _fms.line, color: c.outlineVariant),
        FmsCalendarView(
          month: _start ?? _value?.end ?? DateTime.now(),
          from: _start ?? _value?.start,
          to: _start == null ? _value?.end : null,
          first: widget.first,
          last: widget.last,
          onPick: _pick,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 2, 10, 6),
          child: Text(
            _start == null
                ? _fms.say('Pilih hari pertama', 'Pick the first day')
                : _fms.say('Sekarang hari terakhirnya', 'Now the last day'),
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: _fms.text - 2,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final DateTimeRange? value = _value;
    final int days = value == null ? 0 : value.duration.inHours ~/ 24 + 1;
    return FmsFieldBox(
      label: widget.label,
      active: _open,
      radius: widget.radius,
      onTap: () => setState(() {
        _open = !_open;
        _start = null;
      }),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        width: 324,
        onClose: () => setState(() => _open = false),
        panel: _panel,
        child: box,
      ),
      child: Row(
        children: [
          Icon(
            Icons.date_range_outlined,
            size: _fms.by(20, 18),
            color: c.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value == null
                  ? _fms.say('Pilih rentang', 'Pick a range')
                  : '${FmsDates.short(value.start, _fms)} \u2013 ${FmsDates.short(value.end, _fms)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FmsPlainInput.styleOf(context),
            ),
          ),
          if (value != null)
            Text(
              '$days ${_fms.say('hari', days == 1 ? 'day' : 'days')}',
              style: TextStyle(
                color: c.onSurfaceVariant,
                fontSize: _fms.text - 2,
              ),
            ),
        ],
      ),
    );
  }
}

/// Jam yang bisa diketik (14.30, 1430, 2 pm) atau dipilih dari dua daftar.
class FmsTimeField extends StatefulWidget {
  const FmsTimeField({
    super.key,
    this.label,
    this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.step = 15,
    this.radius,
  });

  final String? label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?> onChanged;
  final TimeOfDay? first;
  final TimeOfDay? last;

  /// Jarak menit di daftar.
  final int step;
  final double? radius;

  @override
  State<FmsTimeField> createState() => _FmsTimeFieldState();
}

class _FmsTimeFieldState extends State<FmsTimeField> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  late int? _value = _minutes(widget.value);
  bool _open = false;
  String? _error;

  static int? _minutes(TimeOfDay? t) =>
      t == null ? null : t.hour * 60 + t.minute;
  int get _low => _minutes(widget.first) ?? 0;
  int get _high => _minutes(widget.last) ?? 24 * 60 - 1;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _accept();
      setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_focus.hasFocus) _text.text = _shown;
  }

  @override
  void didUpdateWidget(FmsTimeField old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value) return;
    _value = _minutes(widget.value);
    _text.text = _shown;
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _write(int t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t ~/ 60)}${_fms.say('.', ':')}${two(t % 60)}';
  }

  String get _shown => _value == null ? '' : _write(_value!);

  void _pick(int? time, {bool close = false}) {
    setState(() {
      _value = time;
      _error = null;
      if (close) _open = false;
    });
    _text.text = _shown;
    widget.onChanged(
      time == null ? null : TimeOfDay(hour: time ~/ 60, minute: time % 60),
    );
  }

  void _accept() {
    final String text = _text.text.trim().toLowerCase();
    if (text == _shown) return;
    if (text.isEmpty) return _pick(null);
    final Match? m = RegExp(r'^(\d{1,2})(?:[.: ]?(\d{2}))?\s*(am|pm)?$')
        .firstMatch(text);
    int hour = int.parse(m?[1] ?? '99');
    final int minute = int.parse(m?[2] ?? '0');
    if (m?[3] == 'pm' && hour < 12) hour += 12;
    if (m?[3] == 'am' && hour == 12) hour = 0;
    final int time = hour * 60 + minute;
    final bool real = hour < 24 && minute < 60;
    if (real && time >= _low && time <= _high) return _pick(time);
    setState(
      () => _error = real
          ? _fms.say(
              'Pilih jam ${_write(_low)} sampai ${_write(_high)}.',
              'Pick a time from ${_write(_low)} to ${_write(_high)}.',
            )
          : _fms.say('Tulis seperti 14.30.', 'Write it like 14:30.'),
    );
  }

  Widget _list(
    String title,
    List<int> numbers,
    int? chosen,
    int Function(int) time, {
    bool close = false,
  }) {
    final double row = _fms.buttonHeight - 4;
    final int at = chosen == null ? 0 : numbers.indexOf(chosen);
    return Expanded(
      child: Semantics(
        label: title,
        container: true,
        explicitChildNodes: true,
        child: ListView.builder(
          controller: ScrollController(
            initialScrollOffset: ((at < 0 ? 0 : at) * row - row * 1.5).clamp(
              0,
              double.infinity,
            ),
          ),
          itemExtent: row,
          itemCount: numbers.length,
          itemBuilder: (BuildContext context, int i) {
            final int t = time(numbers[i]);
            final bool off = close
                ? t < _low || t > _high
                : (t ~/ 60) * 60 + 59 < _low || (t ~/ 60) * 60 > _high;
            return Opacity(
              opacity: off ? 0.35 : 1,
              child: FmsRow(
                selected: numbers[i] == chosen,
                onTap: off
                    ? null
                    : () => _pick(t.clamp(_low, _high), close: close),
                child: Text(
                  numbers[i].toString().padLeft(2, '0'),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int? value = _value;
    final int hour = (value ?? _low) ~/ 60;
    final int minute = (value ?? 0) % 60;
    return FmsFieldBox(
      label: widget.label,
      error: _error,
      active: _focus.hasFocus || _open,
      radius: widget.radius,
      padding: EdgeInsetsDirectional.only(start: _fms.fieldPad, end: 4),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        width: 168,
        onClose: () => setState(() => _open = false),
        panel: (BuildContext context) => SizedBox(
          height: 200,
          child: Row(
            children: [
              _list(
                _fms.say('Jam', 'Hour'),
                List<int>.generate(24, (int i) => i),
                value == null ? null : hour,
                (int h) => h * 60 + minute,
              ),
              const SizedBox(width: 6),
              _list(
                _fms.say('Menit', 'Minute'),
                [for (int m = 0; m < 60; m += widget.step) m],
                value == null ? null : minute,
                (int m) => hour * 60 + m,
                close: true,
              ),
            ],
          ),
        ),
        child: box,
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: (value ?? 0).toDouble()),
            duration: _fms.time(600),
            curve: _fms.by(_fms.spring, Curves.easeOut),
            builder: (BuildContext context, double t, Widget? child) =>
                CustomPaint(
                  size: Size.square(_fms.by(22, 18)),
                  painter: _ClockPainter(t, c.onSurfaceVariant),
                ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FmsPlainInput(
              controller: _text,
              focusNode: _focus,
              label: widget.label,
              hint: _fms.say('08.00', '08:00'),
              keyboardType: TextInputType.datetime,
              onSubmitted: _accept,
            ),
          ),
          FmsIconTap(
            Icons.expand_more_rounded,
            label: _fms.say('Pilih jam', 'Pick a time'),
            onTap: () => setState(() => _open = !_open),
          ),
        ],
      ),
    );
  }
}

/// Jam kecil yang jarumnya menunjuk ke jam terpilih.
class _ClockPainter extends CustomPainter {
  const _ClockPainter(this.minutes, this.color);

  final double minutes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = size.width / 2;
    final Offset middle = Offset(r, r);
    final Paint pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width / 11
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(middle, r - pen.strokeWidth, pen);
    void hand(double turn, double length) => canvas.drawLine(
      middle,
      middle +
          Offset.fromDirection(turn * 2 * math.pi - math.pi / 2, r * length),
      pen,
    );
    hand(minutes / 720, 0.36);
    hand(minutes / 60, 0.54);
  }

  @override
  bool shouldRepaint(_ClockPainter old) =>
      old.minutes != minutes || old.color != color;
}

/// Memilih bulan dan tahun saja.
class FmsMonthField extends StatefulWidget {
  const FmsMonthField({
    super.key,
    this.label,
    this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.radius,
  });

  final String? label;

  /// Bulan terpilih. Tanggalnya diabaikan.
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime? first;
  final DateTime? last;
  final double? radius;

  @override
  State<FmsMonthField> createState() => _FmsMonthFieldState();
}

class _FmsMonthFieldState extends State<FmsMonthField> {
  late DateTime? _value = widget.value;
  bool _open = false;

  @override
  void didUpdateWidget(FmsMonthField old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) _value = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final DateTime? value = _value;
    return FmsFieldBox(
      label: widget.label,
      active: _open,
      radius: widget.radius,
      onTap: () => setState(() => _open = !_open),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        width: 280,
        onClose: () => setState(() => _open = false),
        panel: (BuildContext context) => FmsMonthPanel(
          value: value,
          first: widget.first,
          last: widget.last,
          onPick: (DateTime month) {
            setState(() {
              _value = month;
              _open = false;
            });
            widget.onChanged(month);
          },
        ),
        child: box,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              value == null
                  ? fms.say('Pilih bulan', 'Pick a month')
                  : '${FmsDates.months(fms)[value.month - 1]} ${value.year}',
              style: FmsPlainInput.styleOf(context),
            ),
          ),
          Icon(
            Icons.calendar_view_month_rounded,
            size: fms.by(21, 18),
            color: c.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// Satu pilihan di [FmsSelect2].
@immutable
class FmsSelectOption<T> {
  const FmsSelectOption(this.value, this.label, {this.group});

  final T value;
  final String label;

  /// Judul kelompoknya, kalau ada.
  final String? group;
}

/// Dropdown dengan pencarian, banyak pilihan, grup, data server, dan pilihan baru.
class FmsSelect2<T> extends StatefulWidget {
  const FmsSelect2({
    super.key,
    this.label,
    this.hint,
    required this.options,
    this.selected = const [],
    required this.onChanged,
    this.multiple = false,
    this.onSearch,
    this.onCreate,
    this.radius,
  });

  final String? label;
  final String? hint;
  final List<FmsSelectOption<T>> options;
  final List<T> selected;
  final ValueChanged<List<T>> onChanged;
  final bool multiple;

  /// Mengambil pilihan dari server. Dipanggil setelah berhenti mengetik.
  final Future<List<FmsSelectOption<T>>> Function(String query)? onSearch;

  /// Membuat pilihan dari teks yang belum ada di daftar.
  final FmsSelectOption<T> Function(String text)? onCreate;
  final double? radius;

  @override
  State<FmsSelect2<T>> createState() => _FmsSelect2State<T>();
}

class _FmsSelect2State<T> extends State<FmsSelect2<T>> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _find = TextEditingController();
  final GlobalKey _activeKey = GlobalKey();
  late List<T> _selected = [...widget.selected];
  late List<FmsSelectOption<T>> _options = widget.options;

  /// Labels of everything seen so far, so a choice from an old search keeps its name.
  final Map<T, FmsSelectOption<T>> _known = {};
  bool _open = false;
  int _active = 0;
  int _request = 0;
  bool _loading = false;
  bool _failed = false;

  @override
  void didUpdateWidget(FmsSelect2<T> old) {
    super.didUpdateWidget(old);
    if (!listEquals(widget.selected, old.selected)) {
      _selected = [...widget.selected];
    }
    if (widget.onSearch == null) _options = widget.options;
  }

  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  List<FmsSelectOption<T>> get _shown {
    if (widget.onSearch != null) return _options;
    final String query = _find.text.trim().toLowerCase();
    return [
      for (final FmsSelectOption<T> option in _options)
        if (option.label.toLowerCase().contains(query)) option,
    ];
  }

  bool get _canCreate {
    final String text = _find.text.trim();
    return widget.onCreate != null &&
        text.isNotEmpty &&
        !_options.any(
          (FmsSelectOption<T> o) => o.label.toLowerCase() == text.toLowerCase(),
        );
  }

  void _toggle(bool open) {
    setState(() {
      _open = open;
      _active = 0;
      _find.clear();
    });
    if (open && widget.onSearch != null) _search('');
  }

  Future<void> _search(String query) async {
    setState(() => _active = 0);
    if (widget.onSearch == null) return;
    final int mine = ++_request;
    setState(() {
      _loading = true;
      _failed = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (mine != _request) return; // a newer keystroke took over
    List<FmsSelectOption<T>>? found;
    try {
      found = await widget.onSearch!(query);
    } on Object {
      found = null;
    }
    if (!mounted || mine != _request) return;
    setState(() {
      _loading = false;
      _failed = found == null;
      _options = found ?? const [];
    });
  }

  void _pick(FmsSelectOption<T> option) {
    _known[option.value] = option;
    setState(() {
      if (!widget.multiple) {
        _selected = [option.value];
        _open = false;
      } else if (!_selected.remove(option.value)) {
        _selected.add(option.value);
      }
    });
    widget.onChanged([..._selected]);
  }

  void _create() {
    final FmsSelectOption<T> option = widget.onCreate!(_find.text.trim());
    if (widget.onSearch == null) _options = [..._options, option];
    _find.clear();
    _pick(option);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final List<FmsSelectOption<T>> shown = _shown;
    final int count = shown.length + (_canCreate ? 1 : 0);
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace &&
        _find.text.isEmpty &&
        widget.multiple &&
        _selected.isNotEmpty) {
      setState(() => _selected.removeLast());
      widget.onChanged([..._selected]);
      return KeyEventResult.handled;
    }
    if (count == 0) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.enter) {
      _active < shown.length ? _pick(shown[_active]) : _create();
      return KeyEventResult.handled;
    }
    final int step = key == LogicalKeyboardKey.arrowDown
        ? 1
        : key == LogicalKeyboardKey.arrowUp
        ? -1
        : 0;
    if (step == 0) return KeyEventResult.ignored;
    setState(() => _active = (_active + step) % count);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? row = _activeKey.currentContext;
      if (row != null) Scrollable.ensureVisible(row, alignment: 0.5);
    });
    return KeyEventResult.handled;
  }

  Widget _panel(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<FmsSelectOption<T>> shown = _shown;
    final String query = _find.text.trim();
    Widget note(String text) => Padding(
      padding: const EdgeInsets.all(12),
      child: Text(text, style: TextStyle(color: c.onSurfaceVariant)),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Focus(
          onKeyEvent: _key,
          skipTraversal: true,
          canRequestFocus: false,
          child: FmsFindField(
            controller: _find,
            autofocus: true,
            hint: _fms.say('Cari', 'Search'),
            onChanged: _search,
          ),
        ),
        const SizedBox(height: 6),
        if (_loading)
          LinearProgressIndicator(
            minHeight: 2,
            color: c.primary,
            backgroundColor: c.outlineVariant,
          ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 248),
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: [
              for (int i = 0; i < shown.length; i++) ...[
                if (shown[i].group != null &&
                    (i == 0 || shown[i].group != shown[i - 1].group))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
                    child: Text(
                      shown[i].group!,
                      style: TextStyle(
                        color: c.onSurfaceVariant,
                        fontSize: _fms.text - 3,
                        fontWeight: _fms.semi,
                      ),
                    ),
                  ),
                ColoredBox(
                  key: i == _active ? _activeKey : null,
                  color: Colors.transparent,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(_fms.buttonRadius),
                      color: i == _active ? c.surfaceContainerHighest : null,
                    ),
                    child: FmsRow(
                      onTap: () => _pick(shown[i]),
                      trailing: AnimatedScale(
                        scale: _selected.contains(shown[i].value) ? 1 : 0,
                        duration: _fms.duration,
                        curve: _fms.spring,
                        child: Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: c.onPrimaryContainer,
                        ),
                      ),
                      child: FmsMatch(shown[i].label, query),
                    ),
                  ),
                ),
              ],
              if (_canCreate)
                FmsRow(
                  onTap: _create,
                  leading: Icon(
                    Icons.add_rounded,
                    size: 20,
                    color: c.onPrimaryContainer,
                  ),
                  child: Text(_fms.say('Tambah "$query"', 'Add "$query"')),
                )
              else if (_failed)
                note(
                  _fms.say(
                    'Pilihan gagal dimuat. Coba ketik lagi.',
                    'Could not load the options. Type again to retry.',
                  ),
                )
              else if (shown.isEmpty && !_loading)
                note(
                  _fms.say(
                    'Tidak ada yang cocok dengan "$query".',
                    'Nothing matches "$query".',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    for (final FmsSelectOption<T> option in widget.options) {
      _known.putIfAbsent(option.value, () => option);
    }
    String name(T value) => _known[value]?.label ?? '$value';
    return FmsFieldBox(
      label: widget.label,
      active: _open,
      radius: widget.radius,
      onTap: () => _toggle(!_open),
      padding: widget.multiple && _selected.isNotEmpty
          ? const EdgeInsets.fromLTRB(8, 6, 10, 6)
          : null,
      wrap: (Widget box) => FmsPopover(
        open: _open,
        onClose: () => _toggle(false),
        panel: _panel,
        child: box,
      ),
      child: Row(
        children: [
          Expanded(
            child: _selected.isEmpty
                ? Text(
                    widget.hint ?? _fms.say('Pilih', 'Choose'),
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.text,
                    ),
                  )
                : widget.multiple
                ? Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final T value in _selected)
                        FmsTag(
                          name(value),
                          key: ValueKey<T>(value),
                          onRemove: () {
                            setState(() => _selected.remove(value));
                            widget.onChanged([..._selected]);
                          },
                        ),
                    ],
                  )
                : Text(
                    name(_selected.first),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FmsPlainInput.styleOf(context),
                  ),
          ),
          AnimatedRotation(
            turns: _open ? 0.5 : 0,
            duration: _fms.duration,
            curve: _fms.spring,
            child: Icon(
              Icons.expand_more_rounded,
              size: _fms.by(24, 20),
              color: c.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu saran di [FmsAutocomplete].
@immutable
class FmsSuggestion {
  const FmsSuggestion(this.value, [this.note]);

  final String value;

  /// Keterangan kecil yang ikut dicari, misalnya nomor HP.
  final String? note;
}

/// Kolom teks bebas dengan saran. Tab melengkapi sisa katanya.
class FmsAutocomplete extends StatefulWidget {
  const FmsAutocomplete({
    super.key,
    this.label,
    this.hint,
    required this.suggestions,
    this.controller,
    this.onChanged,
    this.onPicked,
    this.radius,
  });

  final String? label;
  final String? hint;
  final List<FmsSuggestion> suggestions;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<FmsSuggestion>? onPicked;
  final double? radius;

  @override
  State<FmsAutocomplete> createState() => _FmsAutocompleteState();
}

class _FmsAutocompleteState extends State<FmsAutocomplete> {
  FmsTokens get _fms => FmsTokens.of(context);

  late final TextEditingController _text =
      widget.controller ?? TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _open = false;
  int _active = -1;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    if (widget.controller == null) _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<FmsSuggestion> get _found {
    final String query = _text.text.trim().toLowerCase();
    if (query.isEmpty) return const [];
    bool starts(FmsSuggestion s) => s.value.toLowerCase().startsWith(query);
    final List<FmsSuggestion> hits = [
      for (final FmsSuggestion s in widget.suggestions)
        if ('${s.value} ${s.note ?? ''}'.toLowerCase().contains(query)) s,
    ];
    // Names that start with the typed text come first.
    return [
      ...hits.where(starts),
      ...hits.where((FmsSuggestion s) => !starts(s)),
    ].take(6).toList();
  }

  /// The rest of the best match, shown in grey behind the typed text.
  String get _rest {
    final List<FmsSuggestion> found = _found;
    final String typed = _text.text;
    if (!_focus.hasFocus || found.isEmpty) return '';
    final String best = found.first.value;
    return best.toLowerCase().startsWith(typed.toLowerCase())
        ? best.substring(typed.length)
        : '';
  }

  void _pick(FmsSuggestion item) {
    _text.value = TextEditingValue(
      text: item.value,
      selection: TextSelection.collapsed(offset: item.value.length),
    );
    setState(() {
      _open = false;
      _active = -1;
    });
    widget.onChanged?.call(item.value);
    widget.onPicked?.call(item);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final List<FmsSuggestion> found = _found;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.tab && _rest.isNotEmpty) {
      _pick(found.first);
      return KeyEventResult.handled;
    }
    if (!_open || found.isEmpty) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.enter && _active >= 0) {
      _pick(found[_active]);
      return KeyEventResult.handled;
    }
    final int step = key == LogicalKeyboardKey.arrowDown
        ? 1
        : key == LogicalKeyboardKey.arrowUp
        ? -1
        : 0;
    if (step == 0) return KeyEventResult.ignored;
    setState(
      () => _active = _active < 0 && step < 0
          ? found.length - 1
          : (_active + step) % found.length,
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<FmsSuggestion> found = _found;
    final TextStyle style = FmsPlainInput.styleOf(context);
    return FmsFieldBox(
      label: widget.label,
      active: _focus.hasFocus,
      radius: widget.radius,
      wrap: (Widget box) => FmsPopover(
        open: _open && found.isNotEmpty,
        onClose: () => setState(() => _open = false),
        panel: (BuildContext context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < found.length; i++)
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_fms.buttonRadius),
                  color: i == _active ? c.surfaceContainerHighest : null,
                ),
                child: FmsRow(
                  onTap: () => _pick(found[i]),
                  trailing: found[i].note == null
                      ? null
                      : Text(
                          found[i].note!,
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: _fms.text - 2,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                  child: FmsMatch(found[i].value, _text.text.trim()),
                ),
              ),
          ],
        ),
        child: box,
      ),
      child: Stack(
        children: [
          ExcludeSemantics(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: _text.text,
                    style: const TextStyle(color: Colors.transparent),
                  ),
                  TextSpan(
                    text: _rest,
                    style: TextStyle(
                      color: c.onSurfaceVariant.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: Theme.of(context).textTheme.bodyLarge?.merge(style),
            ),
          ),
          Focus(
            onKeyEvent: _key,
            canRequestFocus: false,
            skipTraversal: true,
            child: FmsPlainInput(
              controller: _text,
              focusNode: _focus,
              label: widget.label,
              hint: widget.hint,
              onChanged: (String value) {
                setState(() {
                  _open = true;
                  _active = -1;
                });
                widget.onChanged?.call(value);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Pilihan bertingkat: setiap jawaban membuka tingkat berikutnya.
class FmsCascadeField extends StatefulWidget {
  const FmsCascadeField({
    super.key,
    this.label,
    required this.data,
    required this.levels,
    this.value = const [],
    required this.onChanged,
    this.radius,
  });

  final String? label;

  /// Map bertingkat. Tingkat terakhir berupa List<String>.
  final Map<String, Object> data;

  /// Judul tiap tingkat, misalnya Provinsi, Kota, Kecamatan.
  final List<String> levels;
  final List<String> value;

  /// Dipanggil setelah tingkat terakhir dipilih.
  final ValueChanged<List<String>> onChanged;
  final double? radius;

  @override
  State<FmsCascadeField> createState() => _FmsCascadeFieldState();
}

class _FmsCascadeFieldState extends State<FmsCascadeField> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _find = TextEditingController();
  late List<String> _value = widget.value;
  List<String> _path = const [];
  int _level = 0;
  int _dir = 1;
  bool _open = false;

  @override
  void didUpdateWidget(FmsCascadeField old) {
    super.didUpdateWidget(old);
    if (widget.value.join('/') != old.value.join('/')) _value = widget.value;
  }

  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  List<String> _options(int level) {
    Object? at = widget.data;
    for (final String step in _path.take(level)) {
      at = at is Map ? at[step] : null;
    }
    return switch (at) {
      final Map<Object?, Object?> map => [
        for (final Object? k in map.keys) '$k',
      ],
      final List<Object?> list => [for (final Object? x in list) '$x'],
      _ => const [],
    };
  }

  void _go(int level) => setState(() {
    _dir = level < _level ? -1 : 1;
    _level = level;
    _find.clear();
  });

  void _pick(String name) {
    _path = [..._path.take(_level), name];
    if (_level < widget.levels.length - 1) return _go(_level + 1);
    setState(() {
      _value = _path;
      _open = false;
    });
    widget.onChanged(_path);
  }

  Widget _panel(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String query = _find.text.trim();
    final List<String> options = [
      for (final String name in _options(_level))
        if (name.toLowerCase().contains(query.toLowerCase())) name,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (int i = 0; i < widget.levels.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == _level,
                  child: InkWell(
                    onTap: i <= _path.length ? () => _go(i) : null,
                    child: AnimatedContainer(
                      duration: _fms.time(260),
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: i == _level ? c.primary : c.outlineVariant,
                            width: i == _level ? _fms.by(3, 2) : _fms.line,
                          ),
                        ),
                      ),
                      child: Text(
                        i < _path.length ? _path[i] : widget.levels[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: i <= _path.length
                              ? c.onSurface
                              : c.onSurfaceVariant.withValues(alpha: 0.6),
                          fontSize: _fms.text - 2,
                          fontWeight: _fms.semi,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        FmsFindField(
          controller: _find,
          autofocus: true,
          hint:
              '${_fms.say('Cari', 'Search')} ${widget.levels[_level].toLowerCase()}',
          onChanged: (_) => setState(() {}),
          onSubmitted: () {
            if (options.isNotEmpty) _pick(options.first);
          },
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 200,
          child: ClipRect(
            child: AnimatedSwitcher(
              duration: _fms.time(280),
              transitionBuilder: (Widget child, Animation<double> a) =>
                  FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: Offset(
                              _fms.by(0.5, 0.08) *
                                  (child.key == ValueKey<int>(_level)
                                      ? _dir
                                      : -_dir),
                              0,
                            ),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(parent: a, curve: Curves.easeOut),
                          ),
                      child: child,
                    ),
                  ),
              child: ListView(
                key: ValueKey<int>(_level),
                padding: EdgeInsets.zero,
                children: [
                  for (final String name in options)
                    FmsRow(
                      selected: _path.length > _level && _path[_level] == name,
                      onTap: () => _pick(name),
                      child: FmsMatch(name, query),
                    ),
                  if (options.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _fms.say('Tidak ditemukan.', 'Not found.'),
                        style: TextStyle(color: c.onSurfaceVariant),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return FmsFieldBox(
      label: widget.label,
      active: _open,
      radius: widget.radius,
      padding: EdgeInsets.symmetric(horizontal: _fms.fieldPad, vertical: 8),
      onTap: () => setState(() {
        _open = !_open;
        _path = _value;
        _level = _value.isEmpty ? 0 : widget.levels.length - 1;
        _find.clear();
      }),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        onClose: () => setState(() => _open = false),
        panel: _panel,
        child: box,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _value.isEmpty
                  ? _fms.say('Pilih', 'Choose')
                  : _value.reversed.join(', '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: FmsPlainInput.styleOf(context).copyWith(height: 1.3),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.unfold_more_rounded,
            size: _fms.by(22, 18),
            color: c.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// Satu cabang di [FmsTreeSelect]. Tanpa [children] berarti pilihan akhir.
@immutable
class FmsTreeNode {
  const FmsTreeNode(this.value, this.label, [this.children = const []]);

  final String value;
  final String label;
  final List<FmsTreeNode> children;

  /// Semua pilihan akhir di bawah cabang ini.
  Iterable<String> get leaves => children.isEmpty
      ? [value]
      : children.expand((FmsTreeNode child) => child.leaves);
}

/// Pilihan bercabang dengan checkbox. Mencentang induk memilih seluruh cabangnya.
class FmsTreeSelect extends StatefulWidget {
  const FmsTreeSelect({
    super.key,
    this.label,
    this.hint,
    required this.nodes,
    this.selected = const {},
    required this.onChanged,
    this.radius,
  });

  final String? label;
  final String? hint;
  final List<FmsTreeNode> nodes;

  /// Nilai pilihan akhir yang dicentang.
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final double? radius;

  @override
  State<FmsTreeSelect> createState() => _FmsTreeSelectState();
}

class _FmsTreeSelectState extends State<FmsTreeSelect> {
  FmsTokens get _fms => FmsTokens.of(context);

  late Set<String> _selected = {...widget.selected};
  final Set<String> _opened = {};
  bool _open = false;

  @override
  void initState() {
    super.initState();
    // A branch that is only partly chosen starts open.
    for (final FmsTreeNode node in widget.nodes) {
      if (_state(node) == null) _opened.add(node.value);
    }
  }

  @override
  void didUpdateWidget(FmsTreeSelect old) {
    super.didUpdateWidget(old);
    if (!setEquals(widget.selected, old.selected)) {
      _selected = {...widget.selected};
    }
  }

  bool? _state(FmsTreeNode node) {
    final int on = node.leaves.where(_selected.contains).length;
    return on == 0
        ? false
        : on == node.leaves.length
        ? true
        : null;
  }

  void _tick(FmsTreeNode node) {
    setState(
      () => _state(node) == true
          ? _selected.removeAll(node.leaves)
          : _selected.addAll(node.leaves),
    );
    widget.onChanged({..._selected});
  }

  /// A full branch is named once instead of listing everything inside it.
  List<String> _names(List<FmsTreeNode> nodes) => [
    for (final FmsTreeNode node in nodes)
      if (_state(node) == true)
        node.label
      else if (node.children.isNotEmpty)
        ..._names(node.children),
  ];

  Widget _row(FmsTreeNode node, int depth) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool branch = node.children.isNotEmpty;
    final bool opened = _opened.contains(node.value);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            SizedBox(width: depth * 18),
            if (branch)
              AnimatedRotation(
                turns: opened ? 0.25 : 0,
                duration: _fms.time(220),
                child: FmsIconTap(
                  Icons.chevron_right_rounded,
                  size: 30,
                  iconSize: 20,
                  label:
                      '${opened ? _fms.say('Tutup', 'Collapse') : _fms.say('Bentangkan', 'Expand')} ${node.label}',
                  onTap: () => setState(
                    () => opened
                        ? _opened.remove(node.value)
                        : _opened.add(node.value),
                  ),
                ),
              )
            else
              const SizedBox(width: 30),
            Expanded(
              child: Semantics(
                checked: _state(node) ?? false,
                mixed: _state(node) == null ? true : null,
                child: FmsRow(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  leading: FmsTick(value: _state(node)),
                  onTap: () => _tick(node),
                  child: Text(
                    node.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
            if (branch)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '${node.leaves.where(_selected.contains).length}/${node.leaves.length}',
                  style: TextStyle(
                    color: c.onSurfaceVariant,
                    fontSize: _fms.text - 3,
                  ),
                ),
              ),
          ],
        ),
        AnimatedSize(
          duration: _fms.time(260),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: branch && opened
              ? Column(
                  children: [
                    for (final FmsTreeNode child in node.children)
                      _row(child, depth + 1),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<String> names = _names(widget.nodes);
    return FmsFieldBox(
      label: widget.label,
      active: _open,
      radius: widget.radius,
      onTap: () => setState(() => _open = !_open),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        onClose: () => setState(() => _open = false),
        panel: (BuildContext context) => ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 300),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final FmsTreeNode node in widget.nodes) _row(node, 0),
              ],
            ),
          ),
        ),
        child: box,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              names.isEmpty
                  ? widget.hint ?? _fms.say('Pilih', 'Choose')
                  : names.join(', '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FmsPlainInput.styleOf(context)
                  .copyWith(color: names.isEmpty ? c.onSurfaceVariant : null),
            ),
          ),
          if (_selected.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(
              '${_selected.length}',
              style: TextStyle(
                color: c.onSurfaceVariant,
                fontSize: _fms.text - 2,
              ),
            ),
          ],
          const SizedBox(width: 4),
          Icon(
            Icons.expand_more_rounded,
            size: _fms.by(24, 20),
            color: c.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// Mengetik banyak kata pendek tanpa pindah kolom.
class FmsTagInput extends StatefulWidget {
  const FmsTagInput({
    super.key,
    this.label,
    this.hint,
    this.values = const [],
    required this.onChanged,
    this.max,
    this.validator,
    this.radius,
  });

  final String? label;
  final String? hint;

  /// Isi awal.
  final List<String> values;
  final ValueChanged<List<String>> onChanged;

  /// Jumlah tag paling banyak.
  final int? max;

  /// Mengembalikan pesan galat, atau null kalau tag-nya boleh dipakai.
  final String? Function(String tag)? validator;
  final double? radius;

  @override
  State<FmsTagInput> createState() => _FmsTagInputState();
}

class _FmsTagInputState extends State<FmsTagInput> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  late final List<String> _tags = [...widget.values];
  Timer? _calm;
  String? _twin; // the tag that was typed again
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _add(_text.text);
      setState(() {});
    });
  }

  @override
  void dispose() {
    _calm?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add(String typed) {
    bool changed = false;
    String? error;
    String left = '';
    for (final String part in typed.split(RegExp(r'[,;\n]'))) {
      final String tag = part.trim();
      if (tag.isEmpty) continue;
      final int twin = _tags.indexWhere(
        (String t) => t.toLowerCase() == tag.toLowerCase(),
      );
      if (twin >= 0) {
        _twin = _tags[twin];
        _calm?.cancel();
        _calm = Timer(
          const Duration(milliseconds: 700),
          () => setState(() => _twin = null),
        );
        continue;
      }
      error = widget.max != null && _tags.length >= widget.max!
          ? _fms.say(
              'Paling banyak ${widget.max} tag.',
              'At most ${widget.max} tags.',
            )
          : widget.validator?.call(tag);
      if (error != null) {
        left = tag;
        break;
      }
      _tags.add(tag);
      changed = true;
    }
    _text.value = TextEditingValue(
      text: left,
      selection: TextSelection.collapsed(offset: left.length),
    );
    setState(() => _error = error);
    if (changed) widget.onChanged([..._tags]);
  }

  void _remove(String tag) {
    setState(() {
      _tags.remove(tag);
      _error = null;
    });
    widget.onChanged([..._tags]);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final bool erase =
        event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _text.text.isEmpty &&
        _tags.isNotEmpty;
    if (!erase) return KeyEventResult.ignored;
    _remove(_tags.last);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return FmsFieldBox(
      label: widget.label,
      error: _error,
      active: _focus.hasFocus,
      radius: widget.radius,
      padding: EdgeInsets.fromLTRB(
        _tags.isEmpty ? _fms.fieldPad : 8,
        _fms.by(8, 5),
        8,
        _fms.by(8, 5),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final String tag in _tags)
            FmsTag(
              tag,
              key: ValueKey<String>(tag),
              flash: tag == _twin,
              onRemove: () => _remove(tag),
            ),
          Container(
            constraints: const BoxConstraints(minWidth: 120),
            height: _fms.chipHeight - _fms.by(8, 4),
            alignment: AlignmentDirectional.centerStart,
            child: IntrinsicWidth(
              child: Focus(
                onKeyEvent: _key,
                canRequestFocus: false,
                skipTraversal: true,
                child: FmsPlainInput(
                  controller: _text,
                  focusNode: _focus,
                  label: widget.label,
                  hint: widget.hint,
                  onChanged: (String value) {
                    if (value.contains(RegExp(r'[,;\n]'))) _add(value);
                  },
                  onSubmitted: () {
                    _add(_text.text);
                    _focus.requestFocus();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Angka dengan pemisah ribuan dan satuan. Labelnya bisa digeser ke samping.
class FmsNumberField extends StatefulWidget {
  const FmsNumberField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1e12,
    this.step = 1,
    this.decimals = 0,
    this.unit,
    this.radius,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final double step;

  /// Jumlah angka di belakang koma.
  final int decimals;
  final String? unit;
  final double? radius;

  @override
  State<FmsNumberField> createState() => _FmsNumberFieldState();
}

class _FmsNumberFieldState extends State<FmsNumberField> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  late double _value = widget.value;
  Timer? _hold;
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _set(_value);
      setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_focus.hasFocus) _show();
  }

  @override
  void didUpdateWidget(FmsNumberField old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value || widget.value == _value) return;
    _value = widget.value;
    _show();
  }

  @override
  void dispose() {
    _hold?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _show() {
    final String text = _fms.number(_value, decimals: widget.decimals);
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _set(double value) {
    final double next = double.parse(
      value.clamp(widget.min, widget.max).toStringAsFixed(widget.decimals),
    );
    final bool changed = next != widget.value || next != _value;
    setState(() => _value = next);
    _show();
    if (changed) widget.onChanged(next);
  }

  void _typed(String text) {
    final String point = _fms.english ? '.' : ',';
    final double? value = double.tryParse(
      text.replaceAll(RegExp('[^0-9$point-]'), '').replaceAll(point, '.'),
    );
    _value = (value ?? 0).clamp(widget.min, widget.max);
    widget.onChanged(_value);
  }

  void _press(int dir) {
    _set(_value + dir * widget.step);
    // Holding the button repeats, faster after a while.
    int turns = 0;
    _hold = Timer.periodic(const Duration(milliseconds: 60), (_) {
      if (++turns > 6) _set(_value + dir * widget.step * (turns > 40 ? 5 : 1));
    });
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final int dir = event.logicalKey == LogicalKeyboardKey.arrowUp
        ? 1
        : event.logicalKey == LogicalKeyboardKey.arrowDown
        ? -1
        : 0;
    if (dir == 0) return KeyEventResult.ignored;
    final bool big = HardwareKeyboard.instance.isShiftPressed;
    _set(_value + dir * widget.step * (big ? 10 : 1));
    return KeyEventResult.handled;
  }

  Widget _button(IconData icon, String name, int dir) => Listener(
    onPointerDown: (_) => _press(dir),
    onPointerUp: (_) => _hold?.cancel(),
    onPointerCancel: (_) => _hold?.cancel(),
    child: Semantics(
      onTap: () => _set(_value + dir * widget.step),
      child: FmsIconTap(
        icon,
        label: '$name ${widget.label}',
        onTap: (dir < 0 ? _value > widget.min : _value < widget.max)
            ? () {}
            : null,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: MouseRegion(
              cursor: SystemMouseCursors.resizeLeftRight,
              child: GestureDetector(
                onHorizontalDragStart: (_) => _drag = _value,
                onHorizontalDragUpdate: (DragUpdateDetails details) {
                  _drag += details.delta.dx / 6 * widget.step;
                  _set((_drag / widget.step).round() * widget.step);
                },
                child: FmsLabel(widget.label),
              ),
            ),
          ),
        ),
        FmsFieldBox(
          active: _focus.hasFocus,
          radius: widget.radius,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              _button(
                Icons.remove_rounded,
                _fms.say('Kurangi', 'Decrease'),
                -1,
              ),
              Expanded(
                child: Focus(
                  onKeyEvent: _key,
                  canRequestFocus: false,
                  skipTraversal: true,
                  child: FmsPlainInput(
                    controller: _text,
                    focusNode: _focus,
                    label: widget.label,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: widget.decimals > 0,
                      signed: widget.min < 0,
                    ),
                    formatters: [
                      _GroupFormatter(_fms, widget.decimals, widget.min < 0),
                    ],
                    style: TextStyle(
                      fontWeight: _fms.by(_fms.heavy, _fms.semi),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    onChanged: _typed,
                  ),
                ),
              ),
              if (widget.unit != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    widget.unit!,
                    style: TextStyle(color: c.onSurfaceVariant),
                  ),
                ),
              _button(Icons.add_rounded, _fms.say('Tambah', 'Increase'), 1),
            ],
          ),
        ),
      ],
    );
  }
}

/// Memberi pemisah ribuan selagi mengetik, tanpa memindahkan kursor.
class _GroupFormatter extends TextInputFormatter {
  const _GroupFormatter(this.fms, this.decimals, this.negative);

  final FmsTokens fms;
  final int decimals;
  final bool negative;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue next,
  ) {
    final String point = fms.english ? '.' : ',';
    final RegExp real = RegExp('[0-9$point${negative ? '-' : ''}]');
    String keep(String text) =>
        text.split('').where((String ch) => real.hasMatch(ch)).join();

    final String raw = keep(next.text);
    final int cut = raw.indexOf(point);
    final String whole = cut < 0 ? raw : raw.substring(0, cut);
    String rest = cut < 0 || decimals == 0
        ? ''
        : raw.substring(cut + 1).replaceAll(point, '');
    if (rest.length > decimals) rest = rest.substring(0, decimals);
    final String digits = whole.replaceAll('-', '');
    final String text = digits.isEmpty
        ? (whole.startsWith('-') ? '-' : '')
        : '${whole.startsWith('-') ? '-' : ''}'
              '${fms.number(int.parse(digits.length > 15 ? digits.substring(0, 15) : digits))}'
              '${cut >= 0 && decimals > 0 ? '$point$rest' : ''}';

    // The caret keeps the same number of real characters before it.
    int left = keep(
      next.text.substring(0, next.selection.end.clamp(0, next.text.length)),
    ).length;
    int at = 0;
    while (at < text.length && left > 0) {
      if (real.hasMatch(text[at])) left--;
      at++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at),
    );
  }
}

/// Kolom yang menyatu dengan teks tetap, pilihan, atau tombol di sisinya.
class FmsInputGroup extends StatefulWidget {
  const FmsInputGroup({
    super.key,
    this.label,
    this.hint,
    this.prefix,
    this.suffix,
    this.value = '',
    this.controller,
    this.onChanged,
    this.choices = const [],
    this.choice,
    this.onChoice,
    this.action,
    this.onAction,
    this.keyboardType,
    this.radius,
  });

  final String? label;
  final String? hint;
  final String? prefix;
  final String? suffix;
  final String value;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  /// Pilihan kecil di depan kolom, misalnya mata uang.
  final List<String> choices;
  final String? choice;
  final ValueChanged<String>? onChoice;

  /// Teks tombol di belakang kolom.
  final String? action;
  final ValueChanged<String>? onAction;
  final TextInputType? keyboardType;
  final double? radius;

  @override
  State<FmsInputGroup> createState() => _FmsInputGroupState();
}

class _FmsInputGroupState extends State<FmsInputGroup> {
  FmsTokens get _fms => FmsTokens.of(context);

  late final TextEditingController _text =
      widget.controller ?? TextEditingController(text: widget.value);
  final FocusNode _focus = FocusNode();
  late String? _choice = widget.choice ?? widget.choices.firstOrNull;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    if (widget.controller == null) _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Fixed text at one side: plain in Global, a grey cell with a line in Corporate.
  Widget _side(Widget child, {bool first = false}) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final BorderSide line = BorderSide(color: _fms.edge(c), width: _fms.line);
    return Container(
      height: _fms.fieldHeight,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: _fms.by(0, 10)),
      decoration: _fms.outlined
          ? BoxDecoration(
              color: c.surfaceContainerHighest,
              border: BorderDirectional(
                end: first ? line : BorderSide.none,
                start: first ? BorderSide.none : line,
              ),
            )
          : null,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextStyle quiet = TextStyle(
      color: c.onSurfaceVariant,
      fontSize: _fms.text,
    );
    final double gap = _fms.outlined ? _fms.fieldPad : 4;
    return FmsFieldBox(
      label: widget.label,
      active: _focus.hasFocus || _open,
      radius: widget.radius,
      padding: EdgeInsetsDirectional.only(
        start: _fms.outlined && (widget.prefix != null || _choice != null)
            ? 0
            : _fms.fieldPad,
        end: widget.action != null
            ? 5
            : _fms.outlined && widget.suffix != null
            ? 0
            : _fms.fieldPad,
      ),
      child: Row(
        children: [
          if (widget.prefix != null)
            _side(Text(widget.prefix!, style: quiet), first: true),
          if (_choice != null)
            FmsPopover(
              open: _open,
              width: 120,
              onClose: () => setState(() => _open = false),
              panel: (BuildContext context) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final String name in widget.choices)
                    FmsRow(
                      selected: name == _choice,
                      onTap: () {
                        setState(() {
                          _choice = name;
                          _open = false;
                        });
                        widget.onChoice?.call(name);
                      },
                      child: Text(name),
                    ),
                ],
              ),
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () => setState(() => _open = !_open),
                  child: _side(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _choice!,
                          style: FmsPlainInput.styleOf(context)
                              .copyWith(fontWeight: _fms.semi),
                        ),
                        Icon(
                          Icons.arrow_drop_down_rounded,
                          size: 22,
                          color: c.onSurfaceVariant,
                        ),
                      ],
                    ),
                    first: true,
                  ),
                ),
              ),
            ),
          SizedBox(width: widget.prefix != null || _choice != null ? gap : 0),
          Expanded(
            child: FmsPlainInput(
              controller: _text,
              focusNode: _focus,
              label: widget.label,
              hint: widget.hint,
              keyboardType: widget.keyboardType,
              onChanged: widget.onChanged,
              onSubmitted: widget.onAction == null
                  ? null
                  : () => widget.onAction!(_text.text),
            ),
          ),
          if (widget.suffix != null) _side(Text(widget.suffix!, style: quiet)),
          if (widget.action != null)
            Semantics(
              button: true,
              child: Material(
                color: c.primary,
                borderRadius: BorderRadius.circular(
                  _fms.fieldRadius - _fms.by(4, 2),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => widget.onAction?.call(_text.text),
                  child: Container(
                    height: _fms.fieldHeight - 10,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      widget.action!,
                      style: TextStyle(
                        color: c.onPrimary,
                        fontSize: _fms.text - 1,
                        fontWeight: _fms.by(_fms.bold, _fms.semi),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Kolom berpola, misalnya NIK, NPWP, atau nomor HP.
class FmsMaskedField extends StatefulWidget {
  const FmsMaskedField({
    super.key,
    this.label,
    required this.mask,
    this.value = '',
    required this.onChanged,
    this.minLength,
    this.helper,
    this.error,
    this.radius,
  });

  final String? label;

  /// 0 untuk angka, A untuk huruf, selain itu ditulis otomatis.
  final String mask;
  final String value;

  /// Dipanggil dengan karakter polosnya, tanpa spasi dan tanda hubung.
  final ValueChanged<String> onChanged;

  /// Jumlah karakter paling sedikit. Kosong berarti sepanjang polanya.
  final int? minLength;
  final String? helper;

  /// Pesan saat belum lengkap.
  final String? error;
  final double? radius;

  @override
  State<FmsMaskedField> createState() => _FmsMaskedFieldState();
}

class _FmsMaskedFieldState extends State<FmsMaskedField> {
  FmsTokens get _fms => FmsTokens.of(context);

  late final _MaskFormatter _mask = _MaskFormatter(widget.mask);
  late final TextEditingController _text = TextEditingController(
    text: _mask.write(widget.value),
  );
  final FocusNode _focus = FocusNode();
  bool _wrong = false;

  int get _slots => RegExp('[0A]').allMatches(widget.mask).length;
  String get _raw => _mask.read(_text.text);
  bool get _full => _raw.length >= (widget.minLength ?? _slots);

  @override
  void initState() {
    super.initState();
    _focus.addListener(
      () => setState(
        () => _wrong = !_focus.hasFocus && _raw.isNotEmpty && !_full,
      ),
    );
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextStyle style = FmsPlainInput.styleOf(context).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
      letterSpacing: 0.4,
    );
    return FmsFieldBox(
      label: widget.label,
      helper: widget.helper,
      error: _wrong
          ? widget.error ?? _fms.say('Belum lengkap.', 'Not complete yet.')
          : null,
      active: _focus.hasFocus,
      radius: widget.radius,
      child: Row(
        children: [
          Expanded(
            child: Stack(
              children: [
                // What is still missing, right behind the typed part.
                ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: _text.text,
                          style: const TextStyle(color: Colors.transparent),
                        ),
                        TextSpan(
                          text: widget.mask
                              .substring(
                                _text.text.length.clamp(0, widget.mask.length),
                              )
                              .replaceAll(RegExp('[0A]'), '0'),
                          style: TextStyle(
                            color: c.onSurfaceVariant.withValues(alpha: 0.4),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: Theme.of(context).textTheme.bodyLarge?.merge(style),
                  ),
                ),
                FmsPlainInput(
                  controller: _text,
                  focusNode: _focus,
                  label: widget.label,
                  style: style,
                  keyboardType: widget.mask.contains('A')
                      ? TextInputType.text
                      : TextInputType.number,
                  formatters: [_mask],
                  onChanged: (_) {
                    setState(() => _wrong = false);
                    widget.onChanged(_raw);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AnimatedSwitcher(
            duration: _fms.duration,
            switchInCurve: _fms.spring,
            transitionBuilder: (Widget child, Animation<double> a) =>
                ScaleTransition(scale: a, child: child),
            child: _full
                ? Icon(
                    Icons.check_circle_rounded,
                    key: const ValueKey<bool>(true),
                    size: 20,
                    color: c.brightness == Brightness.dark
                        ? const Color(0xFF5BD08D)
                        : const Color(0xFF16794A),
                    semanticLabel: _fms.say('Lengkap', 'Complete'),
                  )
                : Text(
                    '${_raw.length}/$_slots',
                    key: const ValueKey<bool>(false),
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.text - 3,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MaskFormatter extends TextInputFormatter {
  _MaskFormatter(this.mask);

  final String mask;

  String read(String text) => text.replaceAll(RegExp('[^0-9A-Za-z]'), '');

  String write(String text) {
    final StringBuffer out = StringBuffer();
    final List<String> left = read(text).split('');
    for (final String slot in mask.split('')) {
      if (left.isEmpty) break;
      if (slot != '0' && slot != 'A') {
        out.write(slot);
        continue;
      }
      final RegExp fits = RegExp(slot == '0' ? '[0-9]' : '[A-Za-z]');
      while (left.isNotEmpty && !fits.hasMatch(left.first)) {
        left.removeAt(0);
      }
      if (left.isNotEmpty) out.write(left.removeAt(0).toUpperCase());
    }
    return out.toString().trimRight();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue next,
  ) {
    final String text = write(next.text);
    int left = read(
      next.text.substring(0, next.selection.end.clamp(0, next.text.length)),
    ).length;
    int at = 0;
    while (at < text.length && left > 0) {
      if (RegExp('[0-9A-Z]').hasMatch(text[at])) left--;
      at++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at),
    );
  }
}

/// Satu pilihan di [FmsCheckboxGroup].
@immutable
class FmsCheckOption {
  const FmsCheckOption(
    this.value,
    this.label, {
    this.caption,
    this.enabled = true,
  });

  final String value;
  final String label;
  final String? caption;
  final bool enabled;
}

/// Beberapa checkbox, dengan pilihan "Semua" kalau [allLabel] diisi.
class FmsCheckboxGroup extends StatefulWidget {
  const FmsCheckboxGroup({
    super.key,
    this.label,
    this.allLabel,
    required this.options,
    this.selected = const {},
    required this.onChanged,
  });

  final String? label;
  final String? allLabel;
  final List<FmsCheckOption> options;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  @override
  State<FmsCheckboxGroup> createState() => _FmsCheckboxGroupState();
}

class _FmsCheckboxGroupState extends State<FmsCheckboxGroup> {
  late Set<String> _on = {...widget.selected};

  @override
  void didUpdateWidget(FmsCheckboxGroup old) {
    super.didUpdateWidget(old);
    if (!setEquals(widget.selected, old.selected)) _on = {...widget.selected};
  }

  void _set(Set<String> next) {
    setState(() => _on = next);
    widget.onChanged({...next});
  }

  Widget _row(String label, String? caption, bool? value, VoidCallback? onTap) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Semantics(
        checked: value ?? false,
        mixed: value == null ? true : null,
        enabled: onTap != null,
        child: Opacity(
          opacity: onTap == null ? 0.5 : 1,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(fms.buttonRadius),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: fms.by(9, 6)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FmsTick(value: value),
                  SizedBox(width: fms.by(12, 10)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: fms.text,
                            height: fms.control / fms.text,
                            fontWeight: fms.by(fms.semi, FontWeight.w400),
                          ),
                        ),
                        if (caption != null)
                          Text(
                            caption,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: fms.text - 2,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Set<String> free = {
      for (final FmsCheckOption o in widget.options)
        if (o.enabled) o.value,
    };
    final int on = free.where(_on.contains).length;
    final bool? all = on == 0
        ? false
        : on == free.length
        ? true
        : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label != null) FmsLabel(widget.label!),
        if (widget.allLabel != null)
          _row(
            widget.allLabel!,
            null,
            all,
            () => _set(all == true ? _on.difference(free) : _on.union(free)),
          ),
        if (widget.allLabel != null)
          Divider(
            height: 9,
            thickness: FmsTokens.of(context).line,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        for (final FmsCheckOption option in widget.options)
          _row(
            option.label,
            option.caption,
            _on.contains(option.value),
            option.enabled
                ? () => _set(
                    _on.contains(option.value)
                        ? _on.difference({option.value})
                        : _on.union({option.value}),
                  )
                : null,
          ),
      ],
    );
  }
}

/// Satu pilihan di [FmsRadioGroup].
@immutable
class FmsRadioOption {
  const FmsRadioOption(
    this.value,
    this.label, {
    this.caption,
    this.enabled = true,
  });

  final String value;
  final String label;
  final String? caption;
  final bool enabled;
}

/// Memilih tepat satu dari beberapa pilihan.
class FmsRadioGroup extends StatefulWidget {
  const FmsRadioGroup({
    super.key,
    this.label,
    required this.options,
    this.value,
    required this.onChanged,
    this.inline = false,
  });

  final String? label;
  final List<FmsRadioOption> options;
  final String? value;
  final ValueChanged<String> onChanged;

  /// Menjajarkan pilihan ke samping.
  final bool inline;

  @override
  State<FmsRadioGroup> createState() => _FmsRadioGroupState();
}

class _FmsRadioGroupState extends State<FmsRadioGroup> {
  late String? _value = widget.value;

  @override
  void didUpdateWidget(FmsRadioGroup old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) _value = widget.value;
  }

  Widget _option(FmsRadioOption option) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool on = option.value == _value;
    final Widget words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          option.label,
          style: TextStyle(
            color: c.onSurface,
            fontSize: fms.text,
            height: fms.control / fms.text,
            fontWeight: fms.by(fms.semi, FontWeight.w400),
          ),
        ),
        if (option.caption != null)
          Text(
            option.caption!,
            style: TextStyle(color: c.onSurfaceVariant, fontSize: fms.text - 2),
          ),
      ],
    );
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        enabled: option.enabled,
        child: Opacity(
          opacity: option.enabled ? 1 : 0.5,
          child: InkWell(
            borderRadius: BorderRadius.circular(fms.buttonRadius),
            onTap: option.enabled
                ? () {
                    setState(() => _value = option.value);
                    widget.onChanged(option.value);
                  }
                : null,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: fms.by(9, 6)),
              child: Row(
                mainAxisSize: widget.inline
                    ? MainAxisSize.min
                    : MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: fms.time(180),
                    width: fms.control,
                    height: fms.control,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on ? c.primary : c.primary.withValues(alpha: 0),
                      border: Border.all(
                        color: on ? c.primary : fms.edge(c),
                        width: fms.line + 0.5,
                      ),
                    ),
                    // The dot drops in from above and settles.
                    child: AnimatedSlide(
                      offset: Offset(0, on || !fms.lively ? 0 : -0.8),
                      duration: fms.duration,
                      curve: fms.spring,
                      child: AnimatedScale(
                        scale: on ? 1 : 0,
                        duration: fms.duration,
                        curve: fms.spring,
                        child: Container(
                          width: fms.control * 0.46,
                          height: fms.control * 0.46,
                          decoration: BoxDecoration(
                            color: c.onPrimary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: fms.by(12, 10)),
                  if (widget.inline) words else Expanded(child: words),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = [
      for (final FmsRadioOption option in widget.options) _option(option),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label != null) FmsLabel(widget.label!),
        if (widget.inline) Wrap(spacing: 10, children: rows) else ...rows,
      ],
    );
  }
}

/// Memilih warna dari bidang, rona, kode hex, atau contoh yang disiapkan.
class FmsColorPicker extends StatefulWidget {
  const FmsColorPicker({
    super.key,
    this.label,
    required this.value,
    required this.onChanged,
    this.swatches = const [],
    this.radius,
  });

  final String? label;
  final Color value;
  final ValueChanged<Color> onChanged;

  /// Contoh warna yang siap dipilih.
  final List<Color> swatches;
  final double? radius;

  @override
  State<FmsColorPicker> createState() => _FmsColorPickerState();
}

class _FmsColorPickerState extends State<FmsColorPicker> {
  FmsTokens get _fms => FmsTokens.of(context);

  late HSVColor _color = HSVColor.fromColor(widget.value);
  final TextEditingController _hex = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _open = false;

  static String _write(Color c) => [c.r, c.g, c.b]
      .map((double v) => (v * 255).round().toRadixString(16).padLeft(2, '0'))
      .join();

  String get _code => '#${_write(_color.toColor())}';

  @override
  void initState() {
    super.initState();
    _hex.text = _code;
    _focus.addListener(() => setState(() => _hex.text = _code));
  }

  @override
  void didUpdateWidget(FmsColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value || widget.value == _color.toColor()) return;
    _color = HSVColor.fromColor(widget.value);
    _hex.text = _code;
  }

  @override
  void dispose() {
    _hex.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _set(HSVColor color) {
    setState(() => _color = color);
    if (!_focus.hasFocus) _hex.text = _code;
    widget.onChanged(color.toColor());
  }

  void _read(String text) {
    String hex = text.replaceAll(RegExp('[^0-9a-fA-F]'), '');
    if (hex.length == 3) hex = hex.split('').map((String d) => d + d).join();
    if (hex.length != 6) return;
    _set(HSVColor.fromColor(Color(0xFF000000 | int.parse(hex, radix: 16))));
  }

  /// A surface that reports where it is touched, from 0 to 1 on both axes.
  Widget _field({
    required String name,
    required double height,
    required Widget child,
    required Offset dot,
    required Color color,
    required void Function(double x, double y) onMove,
    required void Function(int dir) onStep,
  }) {
    final double r = height < 30 ? 9 : 10;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        void at(Offset p) => onMove(
          (p.dx / box.maxWidth).clamp(0, 1),
          (p.dy / height).clamp(0, 1),
        );
        return Semantics(
          slider: true,
          label: name,
          value: _code,
          onIncrease: () => onStep(1),
          onDecrease: () => onStep(-1),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanDown: (DragDownDetails d) => at(d.localPosition),
            onPanUpdate: (DragUpdateDetails d) => at(d.localPosition),
            child: SizedBox(
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: child),
                  Positioned(
                    left: dot.dx * box.maxWidth - r,
                    top: dot.dy * height - r,
                    child: Container(
                      width: r * 2,
                      height: r * 2,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(color: Color(0x66000000), blurRadius: 3),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _panel(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color pure = HSVColor.fromAHSV(1, _color.hue, 1, 1).toColor();
    final BorderRadius corner = BorderRadius.circular(_fms.smallRadius);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(
          name: _fms.say('Kecerahan warna', 'Colour brightness'),
          height: 140,
          dot: Offset(_color.saturation, 1 - _color.value),
          color: _color.toColor(),
          onMove: (double x, double y) =>
              _set(_color.withSaturation(x).withValue(1 - y)),
          onStep: (int dir) =>
              _set(_color.withValue((_color.value + dir * 0.05).clamp(0, 1))),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: corner,
              gradient: LinearGradient(colors: [Colors.white, pure]),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: corner,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xFF000000)],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _field(
          name: _fms.say('Rona', 'Hue'),
          height: 14,
          dot: Offset(_color.hue / 360, 0.5),
          color: pure,
          onMove: (double x, double y) =>
              _set(_color.withHue((x * 360).clamp(0, 359.9))),
          onStep: (int dir) =>
              _set(_color.withHue((_color.hue + dir * 5) % 360)),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              gradient: LinearGradient(
                colors: [
                  for (int h = 0; h <= 360; h += 60)
                    HSVColor.fromAHSV(1, h % 360, 1, 1).toColor(),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        FmsFieldBox(
          minHeight: _fms.buttonHeight - 4,
          active: _focus.hasFocus,
          child: FmsPlainInput(
            controller: _hex,
            focusNode: _focus,
            label: _fms.say('Kode hex', 'Hex code'),
            onChanged: _read,
          ),
        ),
        if (widget.swatches.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final Color swatch in widget.swatches)
                  Semantics(
                    button: true,
                    selected: swatch == _color.toColor(),
                    label: '#${_write(swatch)}',
                    child: InkWell(
                      onTap: () => _set(HSVColor.fromColor(swatch)),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: swatch,
                          borderRadius: BorderRadius.circular(
                            _fms.smallRadius.clamp(0, 14),
                          ),
                          border: Border.all(
                            color: swatch == _color.toColor()
                                ? c.onSurface
                                : c.outlineVariant,
                            width: swatch == _color.toColor() ? 2.5 : 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final double side = _fms.fieldHeight - _fms.by(18, 12);
    return FmsFieldBox(
      label: widget.label,
      active: _open,
      radius: widget.radius,
      padding: EdgeInsets.symmetric(horizontal: _fms.by(9, 6)),
      onTap: () => setState(() => _open = !_open),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        width: 280,
        padding: const EdgeInsets.all(12),
        onClose: () => setState(() => _open = false),
        panel: _panel,
        child: box,
      ),
      child: Row(
        children: [
          Container(
            width: side,
            height: side,
            decoration: BoxDecoration(
              color: _color.toColor(),
              borderRadius: BorderRadius.circular(
                _fms.fieldRadius - _fms.by(5, 2),
              ),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(_code, style: FmsPlainInput.styleOf(context)),
        ],
      ),
    );
  }
}

/// Satu kolom di [FmsForm].
@immutable
class FmsFormFieldSpec {
  const FmsFormFieldSpec({
    required this.name,
    required this.label,
    this.value = '',
    this.validator,
    this.keyboardType,
    this.lines = 1,
  });

  final String name;
  final String label;
  final String value;

  /// Mengembalikan pesan galat atau null. Kosong berarti boleh tidak diisi.
  final String? Function(String value)? validator;
  final TextInputType? keyboardType;
  final int lines;
}

/// Sekelompok kolom dengan satu judul.
@immutable
class FmsFormSection {
  const FmsFormSection(this.title, this.fields);

  final String title;
  final List<FmsFormFieldSpec> fields;
}

/// Form yang mengumpulkan semua galat di atas saat dikirim.
class FmsForm extends StatefulWidget {
  const FmsForm({
    super.key,
    required this.sections,
    required this.onSubmit,
    required this.submitLabel,
  });

  final List<FmsFormSection> sections;

  /// Dipanggil setelah semua benar, dengan nama kolom dan isinya.
  final ValueChanged<Map<String, String>> onSubmit;
  final String submitLabel;

  @override
  State<FmsForm> createState() => _FmsFormState();
}

class _FmsFormState extends State<FmsForm> {
  FmsTokens get _fms => FmsTokens.of(context);

  late final List<FmsFormFieldSpec> _fields = [
    for (final FmsFormSection section in widget.sections) ...section.fields,
  ];
  late final Map<String, TextEditingController> _text = {
    for (final FmsFormFieldSpec f in _fields)
      f.name: TextEditingController(text: f.value),
  };
  late final Map<String, FocusNode> _focus = {
    for (final FmsFormFieldSpec f in _fields) f.name: FocusNode(),
  };
  final GlobalKey _summary = GlobalKey();
  bool _tried = false; // problems only show after the first attempt to send

  @override
  void initState() {
    super.initState();
    for (final FocusNode node in _focus.values) {
      node.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final TextEditingController text in _text.values) {
      text.dispose();
    }
    for (final FocusNode node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  String? _wrong(FmsFormFieldSpec f) =>
      _tried ? f.validator?.call(_text[f.name]!.text.trim()) : null;

  void _send() {
    setState(() => _tried = true);
    if (_fields.every((FmsFormFieldSpec f) => _wrong(f) == null)) {
      widget.onSubmit({
        for (final FmsFormFieldSpec f in _fields)
          f.name: _text[f.name]!.text.trim(),
      });
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? box = _summary.currentContext;
      if (box == null) return;
      Scrollable.ensureVisible(
        box,
        alignment: 0.1,
        duration: _fms.time(300),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _errors(List<FmsFormFieldSpec> wrong) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int n = wrong.length;
    return Semantics(
      key: _summary,
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
        decoration: BoxDecoration(
          color: Color.alphaBlend(c.error.withValues(alpha: 0.09), c.surface),
          borderRadius: BorderRadius.circular(_fms.fieldRadius),
          border: Border.all(
            color: c.error.withValues(alpha: 0.45),
            width: _fms.line,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _fms.say(
                '$n hal perlu diperbaiki sebelum dikirim',
                '$n ${n == 1 ? 'thing' : 'things'} to fix before sending',
              ),
              style: TextStyle(
                color: c.onSurface,
                fontSize: _fms.text,
                fontWeight: _fms.by(_fms.bold, _fms.semi),
              ),
            ),
            for (final FmsFormFieldSpec f in wrong)
              Semantics(
                link: true,
                child: InkWell(
                  onTap: () => _focus[f.name]!.requestFocus(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text(
                      _wrong(f)!,
                      style: TextStyle(
                        color: c.error,
                        fontSize: _fms.text - 1,
                        decoration: TextDecoration.underline,
                        decorationColor: c.error,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<FmsFormFieldSpec> wrong = [
      for (final FmsFormFieldSpec f in _fields)
        if (_wrong(f) != null) f,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSize(
          duration: _fms.time(260),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: wrong.isEmpty
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: _errors(wrong),
                ),
        ),
        for (final FmsFormSection section in widget.sections) ...[
          Semantics(
            header: true,
            child: Text(
              section.title,
              style: TextStyle(
                color: c.onSurface,
                fontSize: _fms.font(19),
                fontWeight: _fms.by(_fms.heavy, _fms.semi),
              ),
            ),
          ),
          SizedBox(height: _fms.by(12, 10)),
          for (final FmsFormFieldSpec f in section.fields)
            Padding(
              padding: EdgeInsets.only(bottom: _fms.by(14, 12)),
              child: FmsFieldBox(
                label: f.validator == null
                    ? '${f.label} ${_fms.say('(opsional)', '(optional)')}'
                    : f.label,
                error: _wrong(f),
                active: _focus[f.name]!.hasFocus,
                padding: EdgeInsets.symmetric(
                  horizontal: _fms.fieldPad,
                  vertical: f.lines > 1 ? 12 : 0,
                ),
                child: FmsPlainInput(
                  controller: _text[f.name]!,
                  focusNode: _focus[f.name],
                  label: f.label,
                  lines: f.lines,
                  keyboardType: f.keyboardType,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
          SizedBox(height: _fms.by(10, 8)),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: Semantics(
            button: true,
            child: Material(
              color: c.primary,
              borderRadius: BorderRadius.circular(_fms.buttonRadius),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _send,
                child: Container(
                  width: _fms.by(double.infinity, null),
                  height: _fms.buttonHeight,
                  padding: EdgeInsets.symmetric(horizontal: _fms.buttonPad),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      widget.submitLabel,
                      style: TextStyle(
                        color: c.onPrimary,
                        fontSize: _fms.text,
                        fontWeight: _fms.by(_fms.bold, _fms.semi),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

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

/// Teks yang berubah jadi kolom saat ditekan. Menunggu server saat menyimpan.
class FmsInlineEdit extends StatefulWidget {
  const FmsInlineEdit({
    super.key,
    required this.label,
    required this.value,
    required this.onSave,
    this.validator,
    this.keyboardType,
  });

  final String label;
  final String value;

  /// Menyimpan nilainya. Kalau melempar exception, kolomnya tetap terbuka.
  final Future<void> Function(String value) onSave;

  /// Mengembalikan pesan galat atau null.
  final String? Function(String value)? validator;
  final TextInputType? keyboardType;

  @override
  State<FmsInlineEdit> createState() => _FmsInlineEditState();
}

class _FmsInlineEditState extends State<FmsInlineEdit> {
  FmsTokens get _fms => FmsTokens.of(context);

  late String _saved = widget.value;
  late final TextEditingController _text = TextEditingController(text: _saved);
  final FocusNode _focus = FocusNode();
  bool _editing = false;
  bool _saving = false;
  bool _done = false;
  String? _error;

  @override
  void didUpdateWidget(FmsInlineEdit old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value && !_editing) _saved = widget.value;
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _edit() {
    setState(() {
      _editing = true;
      _error = null;
      _text.value = TextEditingValue(
        text: _saved,
        selection: TextSelection.collapsed(offset: _saved.length),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  void _undo() => setState(() {
    _editing = false;
    _error = null;
  });

  Future<void> _save() async {
    final String value = _text.text.trim();
    if (value == _saved) return _undo();
    final String? wrong =
        widget.validator?.call(value) ??
        (value.isEmpty
            ? _fms.say(
                'Bagian ini tidak boleh kosong.',
                'This cannot be empty.',
              )
            : null);
    if (wrong != null) return setState(() => _error = wrong);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(value);
      if (!mounted) return;
      setState(() {
        _saved = value;
        _editing = _saving = false;
        _done = true;
      });
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (mounted) setState(() => _done = false);
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _fms.say(
          'Belum tersimpan. Coba lagi.',
          'Not saved. Try again.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextStyle style = TextStyle(
      color: c.onSurface,
      fontSize: _fms.by(_fms.text + 1, _fms.text),
      fontWeight: _fms.by(_fms.bold, FontWeight.w400),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: c.outlineVariant, width: _fms.line),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: _fms.by(8, 6)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Text(
                widget.label,
                style: TextStyle(
                  color: c.onSurfaceVariant,
                  fontSize: _fms.text - 2,
                ),
              ),
            ),
            const SizedBox(height: 2),
            if (_editing)
              CallbackShortcuts(
                bindings: <ShortcutActivator, VoidCallback>{
                  const SingleActivator(LogicalKeyboardKey.escape): _undo,
                },
                child: FmsFieldBox(
                  error: _error,
                  active: true,
                  minHeight: _fms.buttonHeight - 4,
                  padding: const EdgeInsetsDirectional.only(start: 12, end: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Opacity(
                          opacity: _saving ? 0.5 : 1,
                          child: FmsPlainInput(
                            controller: _text,
                            focusNode: _focus,
                            label: widget.label,
                            style: style,
                            keyboardType: widget.keyboardType,
                            onSubmitted: _saving ? null : _save,
                          ),
                        ),
                      ),
                      if (_saving)
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: c.onPrimaryContainer,
                            ),
                          ),
                        )
                      else ...[
                        FmsIconTap(
                          Icons.close_rounded,
                          label: _fms.say('Batal', 'Cancel'),
                          size: _fms.buttonHeight - 10,
                          onTap: _undo,
                        ),
                        const SizedBox(width: 4),
                        FmsIconTap(
                          Icons.check_rounded,
                          label: _fms.say('Simpan', 'Save'),
                          size: _fms.buttonHeight - 10,
                          filled: true,
                          onTap: _save,
                        ),
                      ],
                    ],
                  ),
                ),
              )
            else
              Semantics(
                button: true,
                label: '${_fms.say('Ubah', 'Edit')} ${widget.label}, $_saved',
                excludeSemantics: true,
                child: InkWell(
                  onTap: _edit,
                  borderRadius: BorderRadius.circular(_fms.buttonRadius),
                  child: SizedBox(
                    height: _fms.buttonHeight - 4,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _saved,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: style,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: AnimatedSwitcher(
                            duration: _fms.time(260),
                            transitionBuilder: (
                              Widget child,
                              Animation<double> a,
                            ) => ScaleTransition(scale: a, child: child),
                            child: Icon(
                              _done ? Icons.check_rounded : Icons.edit_outlined,
                              key: ValueKey<bool>(_done),
                              size: _fms.by(20, 17),
                              color: _done
                                  ? const Color(0xFF16794A)
                                  : c.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Batas bawah dan atas dalam satu rel, dengan grafik kecil di atasnya.
class FmsRangeSlider extends StatefulWidget {
  const FmsRangeSlider({
    super.key,
    required this.label,
    required this.values,
    required this.onChanged,
    this.min = 0,
    required this.max,
    this.step = 1,
    this.minGap = 0,
    this.format,
    this.bars = const [],
  });

  final String label;
  final RangeValues values;
  final ValueChanged<RangeValues> onChanged;
  final double min;
  final double max;
  final double step;

  /// Jarak terkecil antara kedua titik.
  final double minGap;

  /// Mengubah angka menjadi teks. Bawaannya rupiah.
  final String Function(double value)? format;

  /// Jumlah barang per bagian, dari kiri ke kanan.
  final List<double> bars;

  @override
  State<FmsRangeSlider> createState() => _FmsRangeSliderState();
}

class _FmsRangeSliderState extends State<FmsRangeSlider> {
  late RangeValues _value = widget.values;

  @override
  void didUpdateWidget(FmsRangeSlider old) {
    super.didUpdateWidget(old);
    if (widget.values != old.values) _value = widget.values;
  }

  void _set(RangeValues next) {
    // The dot that moves stops before it gets too close to the other one.
    if (next.end - next.start < widget.minGap) {
      next = next.start != _value.start
          ? RangeValues(_value.end - widget.minGap, _value.end)
          : RangeValues(_value.start, _value.start + widget.minGap);
    }
    if (next == _value) return;
    setState(() => _value = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final String Function(double) format =
        widget.format ?? (double v) => 'Rp ${fms.number(v)}';
    final double span = widget.max - widget.min;
    final double top = widget.bars.isEmpty
        ? 1
        : widget.bars.reduce((double a, double b) => a > b ? a : b);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: TextStyle(
                  fontSize: fms.text,
                  fontWeight: fms.by(fms.bold, fms.semi),
                ),
              ),
            ),
            Text(
              '${format(_value.start)} \u2013 ${format(_value.end)}',
              style: TextStyle(
                color: fms.by(c.onSurface, c.onSurfaceVariant),
                fontSize: fms.text,
                fontWeight: fms.by(fms.bold, FontWeight.w400),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        SizedBox(
          height: widget.bars.isEmpty ? 40 : 84,
          child: Stack(
            children: [
              if (widget.bars.isNotEmpty)
                Positioned(
                  left: 12,
                  right: 12,
                  top: 12,
                  bottom: 20,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (int i = 0; i < widget.bars.length; i++)
                        Expanded(
                          child: _bar(
                            widget.bars[i] / top,
                            widget.min + span * (i + 0.5) / widget.bars.length,
                            fms,
                            c,
                          ),
                        ),
                    ],
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 40,
                child: SliderTheme(
                  data: SliderThemeData(
                    trackHeight: fms.by(6, 3),
                    activeTrackColor: c.primary,
                    inactiveTrackColor: c.outlineVariant,
                    overlayColor: c.primary.withValues(alpha: 0.12),
                    rangeTrackShape: const _FullTrack(),
                    rangeThumbShape: _RingThumb(
                      color: c.primary,
                      fill: c.surface,
                      size: fms.by(26, 20),
                      ring: fms.by(4, 2),
                    ),
                    activeTickMarkColor: Colors.transparent,
                    inactiveTickMarkColor: Colors.transparent,
                  ),
                  child: RangeSlider(
                    min: widget.min,
                    max: widget.max,
                    divisions: (span / widget.step).round(),
                    values: _value,
                    onChanged: _set,
                    semanticFormatterCallback: format,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bar(double height, double at, FmsTokens fms, ColorScheme c) {
    final bool inside = at >= _value.start && at <= _value.end;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: FractionallySizedBox(
        heightFactor: height,
        alignment: Alignment.bottomCenter,
        child: AnimatedContainer(
          duration: fms.time(220),
          decoration: BoxDecoration(
            color: inside
                ? c.primary.withValues(alpha: 0.55)
                : c.outlineVariant,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
          ),
        ),
      ),
    );
  }
}

/// Rel yang membentang penuh, supaya segaris dengan grafiknya.
class _FullTrack extends RoundedRectRangeSliderTrackShape {
  const _FullTrack();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double height = sliderTheme.trackHeight ?? 4;
    return Rect.fromLTWH(
      offset.dx + 12,
      offset.dy + (parentBox.size.height - height) / 2,
      parentBox.size.width - 24,
      height,
    );
  }
}

class _RingThumb extends RangeSliderThumbShape {
  const _RingThumb({
    required this.color,
    required this.fill,
    required this.size,
    required this.ring,
  });

  final Color color;
  final Color fill;
  final double size;
  final double ring;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => Size.square(size);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    required SliderThemeData sliderTheme,
    TextDirection? textDirection,
    Thumb? thumb,
    bool? isPressed,
  }) {
    final double r = size / 2 + 2 * activationAnimation.value;
    context.canvas
      ..drawCircle(center, r, Paint()..color = color)
      ..drawCircle(center, r - ring, Paint()..color = fill);
  }
}

/// Menghapus, mengurungkan, dan mengambil gambar dari [FmsSignaturePad].
class FmsSignatureController extends ChangeNotifier {
  final List<List<Offset>> _lines = [];
  String _name = '';
  Size _size = Size.zero;

  bool get isEmpty => _lines.isEmpty && _name.isEmpty;

  void undo() {
    if (_lines.isNotEmpty) _lines.removeLast();
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    _name = '';
    notifyListeners();
  }

  void _changed() => notifyListeners();

  void _paint(Canvas canvas, Color color) {
    final Paint pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final List<Offset> line in _lines) {
      if (line.length == 1) {
        canvas.drawCircle(line.first, 1.8, Paint()..color = color);
        continue;
      }
      double width = 3;
      for (int i = 1; i < line.length; i++) {
        // Fast parts are thinner, like a real pen.
        final double speed = (line[i] - line[i - 1]).distance;
        width += ((4.2 - speed * 0.12).clamp(1.4, 4.2) - width) * 0.3;
        final Offset a = i == 1 ? line[0] : (line[i - 2] + line[i - 1]) / 2;
        final Offset b = (line[i - 1] + line[i]) / 2;
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..quadraticBezierTo(line[i - 1].dx, line[i - 1].dy, b.dx, b.dy),
          pen..strokeWidth = width,
        );
      }
    }
    if (_name.isEmpty) return;
    final TextPainter text = TextPainter(
      text: TextSpan(
        text: _name,
        style: TextStyle(
          color: color,
          fontSize: 34,
          fontStyle: FontStyle.italic,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: _size.width - 32);
    text.paint(
      canvas,
      Offset((_size.width - text.width) / 2, _size.height * 0.62 - text.height),
    );
  }

  /// PNG transparan seukuran bidangnya, atau null kalau masih kosong.
  Future<Uint8List?> toPng({
    Color color = const Color(0xFF241A07),
    double scale = 3,
  }) async {
    if (isEmpty) return null;
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    _paint(Canvas(recorder)..scale(scale), color);
    final ui.Image image = await recorder.endRecording().toImage(
      (_size.width * scale).round(),
      (_size.height * scale).round(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data?.buffer.asUint8List();
  }
}

/// Bidang tanda tangan. Yang sulit menggambar bisa mengetik namanya.
class FmsSignaturePad extends StatefulWidget {
  const FmsSignaturePad({
    super.key,
    required this.label,
    this.onChanged,
    this.controller,
    this.height = 170,
    this.radius,
  });

  final String label;

  /// Dipanggil dengan true kalau sudah ada tanda tangannya.
  final ValueChanged<bool>? onChanged;
  final FmsSignatureController? controller;
  final double height;
  final double? radius;

  @override
  State<FmsSignaturePad> createState() => _FmsSignaturePadState();
}

class _FmsSignaturePadState extends State<FmsSignaturePad> {
  FmsTokens get _fms => FmsTokens.of(context);

  late final FmsSignatureController _pen =
      widget.controller ?? FmsSignatureController();
  final TextEditingController _name = TextEditingController();
  bool _typing = false;

  @override
  void initState() {
    super.initState();
    _pen.addListener(_changed);
  }

  @override
  void dispose() {
    _pen.removeListener(_changed);
    if (widget.controller == null) _pen.dispose();
    _name.dispose();
    super.dispose();
  }

  void _changed() {
    if (_pen._name.isEmpty && _name.text.isNotEmpty) _name.clear();
    setState(() {});
    widget.onChanged?.call(!_pen.isEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FmsLabel(widget.label),
        Container(
          height: widget.height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: _fms.field(c),
            borderRadius: BorderRadius.circular(
              widget.radius ?? _fms.fieldRadius,
            ),
            border: Border.fromBorderSide(_fms.fieldSide(c)),
          ),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) {
              _pen._size = box.biggest;
              return Stack(
                children: [
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: 14,
                    child: Column(
                      children: [
                        Container(height: 1, color: c.outline),
                        const SizedBox(height: 8),
                        AnimatedOpacity(
                          opacity: _pen.isEmpty ? 1 : 0,
                          duration: _fms.time(200),
                          child: Text(
                            _fms.say('Tanda tangan di sini', 'Sign here'),
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: _fms.text - 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned.fill(
                    child: Semantics(
                      image: true,
                      label:
                          '${widget.label}, ${_pen.isEmpty ? _fms.say('masih kosong', 'empty') : _fms.say('sudah diisi', 'signed')}',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        // Taking the gesture at once keeps a list behind it still.
                        onPanDown: _typing
                            ? null
                            : (DragDownDetails d) {
                                _pen._lines.add([d.localPosition]);
                                _pen._changed();
                              },
                        onPanUpdate: _typing
                            ? null
                            : (DragUpdateDetails d) {
                                _pen._lines.last.add(d.localPosition);
                                _pen._changed();
                              },
                        child: CustomPaint(
                          painter: _SignaturePainter(_pen, c.onSurface),
                        ),
                      ),
                    ),
                  ),
                  if (_typing)
                    Positioned(
                      left: 24,
                      right: 24,
                      top: 12,
                      child: FmsPlainInput(
                        controller: _name,
                        autofocus: true,
                        label: _fms.say('Nama lengkap', 'Full name'),
                        hint: _fms.say(
                          'Ketik nama lengkap',
                          'Type your full name',
                        ),
                        onChanged: (String value) {
                          _pen._name = value.trim();
                          _pen._changed();
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            FmsTextTap(
              _fms.say('Urungkan', 'Undo'),
              color: c.onSurface,
              onTap: _pen._lines.isEmpty ? null : _pen.undo,
            ),
            FmsTextTap(
              _fms.say('Hapus', 'Clear'),
              color: c.onSurface,
              onTap: _pen.isEmpty ? null : _pen.clear,
            ),
            const Spacer(),
            FmsTextTap(
              _typing
                  ? _fms.say('Gambar saja', 'Draw instead')
                  : _fms.say('Ketik nama', 'Type my name'),
              onTap: () {
                _typing = !_typing;
                _pen.clear();
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.pen, this.color) : super(repaint: pen);

  final FmsSignatureController pen;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => pen._paint(canvas, color);

  @override
  bool shouldRepaint(_SignaturePainter old) => old.color != color;
}

/// Memindahkan banyak pilihan dari satu daftar ke daftar lain.
class FmsTransfer<T> extends StatefulWidget {
  const FmsTransfer({
    super.key,
    required this.leftTitle,
    required this.rightTitle,
    required this.options,
    this.selected = const {},
    required this.onChanged,
    this.height = 240,
  });

  final String leftTitle;
  final String rightTitle;

  /// Nilai dan namanya.
  final Map<T, String> options;

  /// Nilai yang ada di daftar kanan.
  final Set<T> selected;
  final ValueChanged<Set<T>> onChanged;

  /// Tinggi setiap daftar.
  final double height;

  @override
  State<FmsTransfer<T>> createState() => _FmsTransferState<T>();
}

class _FmsTransferState<T> extends State<FmsTransfer<T>> {
  FmsTokens get _fms => FmsTokens.of(context);

  late final Set<T> _right = {...widget.selected};
  final Set<T> _ticked = {};
  final Set<T> _moved = {}; // the rows that just arrived
  final List<TextEditingController> _find = [
    TextEditingController(),
    TextEditingController(),
  ];

  @override
  void dispose() {
    for (final TextEditingController find in _find) {
      find.dispose();
    }
    super.dispose();
  }

  Iterable<T> _ready(bool right) =>
      _ticked.where((T value) => _right.contains(value) != right);

  void _move(bool toRight) {
    final List<T> values = _ready(toRight).toList();
    setState(() {
      toRight ? _right.addAll(values) : _right.removeAll(values);
      _ticked.removeAll(values);
      _moved
        ..clear()
        ..addAll(values);
    });
    widget.onChanged({..._right});
  }

  Widget _list(bool right, bool stacked) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextEditingController find = _find[right ? 1 : 0];
    final List<T> all = [
      for (final T value in widget.options.keys)
        if (_right.contains(value) == right) value,
    ];
    final int ticked = all.where(_ticked.contains).length;
    final Offset from = stacked
        ? Offset(0, right ? -0.8 : 0.8)
        : Offset(right ? -0.4 : 0.4, 0);
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_fms.boxRadius),
        border: Border.all(color: c.outlineVariant, width: _fms.line),
      ),
      padding: EdgeInsets.all(_fms.by(8, 6)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    right ? widget.rightTitle : widget.leftTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: _fms.text,
                      fontWeight: _fms.by(_fms.bold, _fms.semi),
                    ),
                  ),
                ),
                Text(
                  ticked == 0
                      ? '${all.length}'
                      : '$ticked ${_fms.say('dicentang', 'ticked')}',
                  style: TextStyle(
                    color: c.onSurfaceVariant,
                    fontSize: _fms.text - 2,
                  ),
                ),
              ],
            ),
          ),
          FmsFindField(
            controller: find,
            hint: _fms.say('Cari', 'Search'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final T value in all)
                  if (widget.options[value]!.toLowerCase().contains(
                    find.text.trim().toLowerCase(),
                  ))
                    TweenAnimationBuilder<Offset>(
                      key: ValueKey<T>(value),
                      tween: Tween<Offset>(
                        begin: _moved.contains(value) ? from : Offset.zero,
                        end: Offset.zero,
                      ),
                      duration: _fms.duration,
                      curve: Curves.easeOutCubic,
                      builder: (
                        BuildContext context,
                        Offset t,
                        Widget? child,
                      ) => FractionalTranslation(translation: t, child: child),
                      child: MergeSemantics(
                        child: Semantics(
                          checked: _ticked.contains(value),
                          child: FmsRow(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            leading: FmsTick(value: _ticked.contains(value)),
                            onTap: () => setState(
                              () => _ticked.contains(value)
                                  ? _ticked.remove(value)
                                  : _ticked.add(value),
                            ),
                            child: Text(
                              widget.options[value]!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final bool stacked = box.maxWidth < 440;
        final List<Widget> buttons = [
          for (final bool right in const [true, false])
            Padding(
              padding: const EdgeInsets.all(4),
              child: FmsIconTap(
                stacked
                    ? (right
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded)
                    : (right
                          ? Icons.arrow_forward_rounded
                          : Icons.arrow_back_rounded),
                filled: true,
                size: _fms.buttonHeight - 4,
                label:
                    '${_fms.say('Pindahkan ke', 'Move to')} ${right ? widget.rightTitle : widget.leftTitle}',
                onTap: _ready(right).isEmpty ? null : () => _move(right),
              ),
            ),
        ];
        return stacked
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _list(false, true),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: buttons,
                  ),
                  _list(true, true),
                ],
              )
            : Row(
                children: [
                  Expanded(child: _list(false, false)),
                  Column(mainAxisSize: MainAxisSize.min, children: buttons),
                  Expanded(child: _list(true, false)),
                ],
              );
      },
    );
  }
}

/// Satu langkah di [FmsWizard].
@immutable
class FmsWizardStep {
  const FmsWizardStep({
    required this.title,
    required this.child,
    this.canContinue,
  });

  final String title;
  final Widget child;

  /// Diperiksa sebelum lanjut, misalnya `() => form.currentState!.validate()`.
  final bool Function()? canContinue;
}

/// Form panjang yang dipecah per langkah.
class FmsWizard extends StatefulWidget {
  const FmsWizard({
    super.key,
    required this.steps,
    required this.onDone,
    required this.doneLabel,
  });

  final List<FmsWizardStep> steps;

  /// Dipanggil dari tombol di langkah terakhir.
  final VoidCallback onDone;
  final String doneLabel;

  @override
  State<FmsWizard> createState() => _FmsWizardState();
}

class _FmsWizardState extends State<FmsWizard> {
  FmsTokens get _fms => FmsTokens.of(context);

  int _at = 0;
  int _reached = 0; // how far the trail may jump
  int _dir = 1;

  void _go(int to) => setState(() {
    _dir = to < _at ? -1 : 1;
    _at = to;
    if (to > _reached) _reached = to;
  });

  void _next() {
    if (!(widget.steps[_at].canContinue?.call() ?? true)) return;
    _at < widget.steps.length - 1 ? _go(_at + 1) : widget.onDone();
  }

  Widget _trail(int i) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double done = i < _at
        ? 1
        : i == _at
        ? 0.5
        : 0;
    return Expanded(
      child: Semantics(
        button: true,
        enabled: i <= _reached,
        selected: i == _at,
        child: InkWell(
          onTap: i <= _reached && i != _at ? () => _go(i) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: done, end: done),
                duration: _fms.time(500),
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double t, Widget? child) =>
                    LinearProgressIndicator(
                      value: t,
                      minHeight: _fms.by(5, 2),
                      color: c.primary,
                      backgroundColor: c.outlineVariant,
                    ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 4),
                child: Text(
                  widget.steps[i].title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: i == _at ? c.onSurface : c.onSurfaceVariant,
                    fontSize: _fms.text - 2,
                    fontWeight: i == _at ? _fms.bold : _fms.semi,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(String text, VoidCallback onTap, {required bool main}) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      child: Material(
        color: main ? c.primary : Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_fms.buttonRadius),
          side: main
              ? BorderSide.none
              : BorderSide(color: c.outlineVariant, width: _fms.line),
        ),
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: _fms.buttonHeight,
            padding: EdgeInsets.symmetric(horizontal: _fms.buttonPad),
            child: Center(
              widthFactor: 1,
              child: Text(
                text,
                style: TextStyle(
                  color: main ? c.onPrimary : c.onSurface,
                  fontSize: _fms.text,
                  fontWeight: _fms.by(_fms.bold, _fms.semi),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool last = _at == widget.steps.length - 1;
    final Widget next = _button(
      last ? widget.doneLabel : _fms.say('Lanjut', 'Continue'),
      _next,
      main: true,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 8,
          children: [for (int i = 0; i < widget.steps.length; i++) _trail(i)],
        ),
        SizedBox(height: _fms.by(16, 14)),
        ClipRect(
          child: AnimatedSize(
            duration: _fms.time(320),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: _fms.time(320),
              layoutBuilder: (Widget? now, List<Widget> old) =>
                  now ?? const SizedBox.shrink(),
              transitionBuilder: (Widget child, Animation<double> a) =>
                  FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: Offset(_fms.by(0.2, 0.05) * _dir, 0),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: a,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                      child: child,
                    ),
                  ),
              child: Column(
                key: ValueKey<int>(_at),
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      widget.steps[_at].title,
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: _fms.font(22),
                        fontWeight: _fms.by(_fms.heavy, _fms.semi),
                      ),
                    ),
                  ),
                  SizedBox(height: _fms.by(14, 10)),
                  widget.steps[_at].child,
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: _fms.by(16, 14)),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 8,
          children: [
            if (_at > 0)
              _button(
                _fms.say('Kembali', 'Back'),
                () => _go(_at - 1),
                main: false,
              ),
            if (_fms.corporate) next else Expanded(child: next),
          ],
        ),
      ],
    );
  }
}

class FmsTab {
  const FmsTab(this.label, {required this.child, this.badge});

  final String label;
  final String? badge;
  final Widget child;
}

/// Tabs whose underline stretches toward the next tab.
class FmsTabs extends StatefulWidget {
  const FmsTabs({
    super.key,
    required this.tabs,
    this.initial = 0,
    this.onChanged,
    this.radius,
  });

  final List<FmsTab> tabs;
  final int initial;
  final ValueChanged<int>? onChanged;
  final double? radius;

  @override
  State<FmsTabs> createState() => _FmsTabsState();
}

class _FmsTabsState extends State<FmsTabs> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const Duration _fast = Duration(milliseconds: 260);
  static const Duration _slow = Duration(milliseconds: 480);

  late int _index = widget.initial;
  bool _forward = true;

  void _select(int next) {
    if (next == _index) return;
    setState(() {
      _forward = next > _index;
      _index = next;
    });
    widget.onChanged?.call(next);
  }

  Widget _tab(int i, ColorScheme c) {
    final FmsTab tab = widget.tabs[i];
    final String? badge = tab.badge;
    final bool on = i == _index;

    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _select(i),
          child: SizedBox(
            height: _fms.by(52, 42),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: _fms.time(200),
                    style: TextStyle(
                      color: on ? c.onSurface : c.onSurfaceVariant,
                      fontSize: _fms.by(_fms.text, _fms.text - 1),
                      fontWeight: _fms.by(_fms.bold, _fms.semi),
                    ),
                    child: Text(
                      tab.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _fms.by(
                        c.primaryContainer,
                        c.surfaceContainerHighest,
                      ),
                      borderRadius: BorderRadius.circular(
                        _fms.by((_radius * 0.8).clamp(5.0, 11.0), 99),
                      ),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        color: _fms.by(
                          c.onPrimaryContainer,
                          c.onSurfaceVariant,
                        ),
                        fontSize: _fms.font(13),
                        fontWeight: _fms.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _underline(double slot, ColorScheme c) {
    final double left = slot * _index;

    // Each edge has its own speed: the leading one runs ahead.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: left),
      duration: _forward ? _slow : _fast,
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double start, _) {
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: left + slot),
          duration: _forward ? _fast : _slow,
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double end, _) => Positioned(
            left: start,
            width: end - start,
            bottom: 0,
            height: _fms.by(5, 2),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(5),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) => Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _fms.line,
                child: ColoredBox(color: c.outlineVariant),
              ),
              Row(
                children: [
                  for (int i = 0; i < widget.tabs.length; i++) _tab(i, c),
                ],
              ),
              _underline(box.maxWidth / widget.tabs.length, c),
            ],
          ),
        ),
        SizedBox(height: _fms.by(18, 14)),
        // The page enters from the side the underline is heading to.
        TweenAnimationBuilder<double>(
          key: ValueKey<int>(_index),
          tween: Tween<double>(begin: 1, end: 0),
          duration: _fms.time(380),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double t, Widget? child) => Opacity(
            opacity: 1 - t,
            child: Transform.translate(
              offset: Offset((_forward ? 60 : -60) * t, 0),
              child: child,
            ),
          ),
          child: widget.tabs[_index].child,
        ),
      ],
    );
  }
}

class FmsNavItem {
  const FmsNavItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// Bottom navigation. The active item widens to show its label.
class FmsBottomNav extends StatelessWidget {
  const FmsBottomNav({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    this.radius,
  });

  final List<FmsNavItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final double? radius;
  static const Duration _time = Duration(milliseconds: 420);

  Widget _item(int i, double width, ColorScheme c, FmsTokens fms) {
    final FmsNavItem item = items[i];
    final bool on = i == index;
    final Color ink = on ? fms.onPick(c) : c.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: on,
      label: item.label,
      excludeSemantics: true,
      onTap: () => onChanged(i),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(i),
        child: AnimatedContainer(
          duration: _time,
          curve: Curves.easeOutQuint,
          width: width,
          height: fms.by(54, 40),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: on ? fms.pick(c) : fms.pick(c).withValues(alpha: 0),
            borderRadius: BorderRadius.circular(
              (radius ?? fms.radius) * fms.by(1.4, 1),
            ),
          ),
          child: OverflowBox(
            minWidth: 0,
            maxWidth: double.infinity,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  key: ValueKey<bool>(on),
                  tween: Tween<double>(begin: on ? 0 : 1, end: 1),
                  duration: _time,
                  curve: fms.spring,
                  builder: (BuildContext context, double t, Widget? child) =>
                      Transform.translate(
                        offset: Offset(0, 9 * (1 - t)),
                        child: Transform.scale(
                          scale: 0.6 + 0.4 * t,
                          child: child,
                        ),
                      ),
                  child: Icon(item.icon, size: fms.by(25, 20), color: ink),
                ),
                AnimatedSize(
                  duration: _time,
                  curve: Curves.easeOutQuint,
                  child: on
                      ? Padding(
                          padding: const EdgeInsets.only(left: 9),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            style: TextStyle(
                              color: ink,
                              fontSize: fms.font(15),
                              fontWeight: fms.bold,
                            ),
                          ),
                        )
                      : const SizedBox(height: 25),
                ),
              ],
            ),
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

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Container(
        padding: EdgeInsets.all(fms.by(8, 4)),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(
            fms.by(radius * 1.4 + 8, radius + 4),
          ),
          border: Border.all(color: c.outlineVariant, width: fms.line),
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            // The active item takes 2.3 shares, every other item takes one.
            final double share = box.maxWidth / (items.length + 1.3);
            return Row(
              children: [
                for (int i = 0; i < items.length; i++)
                  _item(i, i == index ? share * 2.3 : share, c, fms),
              ],
            );
          },
        ),
      ),
    );
  }
}

class FmsAccordionItem {
  const FmsAccordionItem(this.title, this.body);

  final String title;
  final String body;
}

/// Accordion that keeps one row open. The plus turns into a minus.
class FmsAccordion extends StatefulWidget {
  const FmsAccordion({
    super.key,
    required this.items,
    this.initial = 0,
    this.radius,
  });

  final List<FmsAccordionItem> items;

  /// Row that starts open. Pass null to start with every row closed.
  final int? initial;
  final double? radius;

  @override
  State<FmsAccordion> createState() => _FmsAccordionState();
}

class _FmsAccordionState extends State<FmsAccordion> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  late int? _open = widget.initial;

  Widget _sign(bool open, Color color) {
    return SizedBox.square(
      dimension: 18,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: open ? 1 : 0),
        duration: _fms.duration,
        curve: _fms.spring,
        builder: (BuildContext context, double t, _) => Stack(
          alignment: Alignment.center,
          children: [
            for (final double start in const [0.0, 0.5])
              Transform.rotate(
                angle: math.pi * (start + (1 - start) * t),
                child: Container(
                  width: _fms.by(17, 13),
                  height: _fms.by(3, 1.6),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(int i, ColorScheme c) {
    final FmsAccordionItem item = widget.items[i];
    final bool open = i == _open;

    return Padding(
      padding: EdgeInsets.only(top: i == 0 ? 0 : _fms.by(8, 0)),
      child: Material(
        color: _fms.by(c.primaryContainer, Colors.transparent),
        shape: _fms.corporate
            ? Border(
                bottom: BorderSide(color: c.outlineVariant, width: _fms.line),
              )
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_radius),
              ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: open,
              child: InkWell(
                onTap: () => setState(() => _open = open ? null : i),
                child: Padding(
                  padding: _fms.by(
                    const EdgeInsets.fromLTRB(17, 15, 19, 15),
                    const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: _fms.text,
                            fontWeight: _fms.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _sign(
                        open,
                        _fms.by(c.onPrimaryContainer, c.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: _fms.time(360),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: open
                  ? Padding(
                      padding: _fms.by(
                        const EdgeInsets.fromLTRB(17, 0, 17, 17),
                        const EdgeInsets.only(bottom: 14),
                      ),
                      child: Text(
                        item.body,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: _fms.by(_fms.text, _fms.text - 1),
                          height: 1.5,
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [for (int i = 0; i < widget.items.length; i++) _row(i, c)],
    );
  }
}

/// Horizontal steps. The line fills before the next number turns active.
class FmsSteps extends StatelessWidget {
  const FmsSteps({
    super.key,
    required this.labels,
    required this.current,
    this.radius,
  });

  final List<String> labels;
  final int current;
  final double? radius;

  Widget _line(bool visible, bool filled, ColorScheme c, FmsTokens fms) {
    if (!visible) return const Expanded(child: SizedBox.shrink());
    return Expanded(
      child: ColoredBox(
        color: c.outlineVariant,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: filled ? 1 : 0),
          duration: fms.time(400),
          curve: Curves.easeOut,
          builder: (BuildContext context, double t, Widget? child) =>
              Transform.scale(
                alignment: Alignment.centerLeft,
                scaleX: t,
                child: child,
              ),
          child: Container(height: fms.by(4, 2), color: c.primary),
        ),
      ),
    );
  }

  Widget _step(int i, ColorScheme c, FmsTokens fms) {
    final bool finished = current >= labels.length - 1;
    final bool done = i < current || finished;
    final bool active = i == current && !done;

    return Expanded(
      child: Semantics(
        label: 'Langkah ${i + 1}, ${labels[i]}',
        selected: active,
        excludeSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _line(i > 0, i <= current, c, fms),
                AnimatedScale(
                  scale: active ? fms.by(1.2, 1) : 1,
                  duration: fms.duration,
                  curve: fms.spring,
                  child: AnimatedContainer(
                    duration: fms.time(250),
                    width: fms.by(38, 28),
                    height: fms.by(38, 28),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: done ? c.primary : c.surface,
                      border: Border.all(
                        width: fms.by(3, 1.5),
                        color: done || active ? c.primary : c.outlineVariant,
                      ),
                      borderRadius: BorderRadius.circular(
                        fms.by(
                          ((radius ?? fms.radius) * 1.2).clamp(6.0, 19.0),
                          99,
                        ),
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: fms.time(260),
                      transitionBuilder: (Widget child, Animation<double> a) =>
                          ScaleTransition(scale: a, child: child),
                      child: done
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<String>('check'),
                              size: fms.by(22, 16),
                              color: c.onPrimary,
                            )
                          : Text(
                              '${i + 1}',
                              key: const ValueKey<String>('number'),
                              style: TextStyle(
                                color: active
                                    ? c.onSurface
                                    : c.onSurfaceVariant,
                                fontSize: fms.by(fms.font(15), fms.text - 2),
                                fontWeight: fms.heavy,
                              ),
                            ),
                    ),
                  ),
                ),
                _line(i < labels.length - 1, i < current, c, fms),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              labels[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: done || active ? c.onSurface : c.onSurfaceVariant,
                fontSize: fms.font(14),
                fontWeight: fms.semi,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;

    return Row(
      children: [for (int i = 0; i < labels.length; i++) _step(i, c, fms)],
    );
  }
}

/// Page numbers in five fixed slots, so the bar never changes width.
class FmsPagination extends StatelessWidget {
  const FmsPagination({
    super.key,
    required this.total,
    required this.page,
    required this.onChanged,
    this.radius,
  });

  final int total;
  final int page;
  final ValueChanged<int> onChanged;
  final double? radius;
  static const double _slot = 46;

  /// Zero stands for the gap between numbers.
  List<int> get _slots {
    if (total <= 5) return [for (int i = 1; i <= total; i++) i];
    if (page < 4) return [1, 2, 3, 0, total];
    if (page > total - 3) return [1, 0, total - 2, total - 1, total];
    return [1, 0, page, 0, total];
  }

  Widget _arrow(int dir, ColorScheme c) {
    final int to = page + dir;
    final bool enabled = to >= 1 && to <= total;

    return SizedBox.square(
      dimension: _slot,
      child: IconButton(
        tooltip: dir < 0 ? 'Halaman sebelumnya' : 'Halaman berikutnya',
        onPressed: enabled ? () => onChanged(to) : null,
        color: c.onSurface,
        icon: Icon(
          dir < 0 ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
        ),
      ),
    );
  }

  Widget _number(int n, ColorScheme c, FmsTokens fms) {
    if (n == 0) {
      return SizedBox.square(
        dimension: _slot,
        child: Center(
          child: Text(
            '…',
            style: TextStyle(color: c.onSurfaceVariant, fontSize: fms.text),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      selected: n == page,
      label: 'Halaman $n',
      excludeSemantics: true,
      onTap: () => onChanged(n),
      child: InkResponse(
        radius: 24,
        onTap: () => onChanged(n),
        child: SizedBox.square(
          dimension: _slot,
          child: Center(
            child: Text(
              '$n',
              style: TextStyle(
                color: n == page ? fms.onPick(c) : c.onSurface,
                fontSize: fms.text,
                fontWeight: fms.bold,
              ),
            ),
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
    final List<int> slots = _slots;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _arrow(-1, c),
            Stack(
              children: [
                AnimatedPositioned(
                  duration: fms.duration,
                  curve: fms.spring,
                  left: slots.indexOf(page) * _slot,
                  top: 0,
                  width: _slot,
                  height: _slot,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fms.pick(c),
                      borderRadius: BorderRadius.circular(radius),
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [for (final int n in slots) _number(n, c, fms)],
                ),
              ],
            ),
            _arrow(1, c),
          ],
        ),
      ),
    );
  }
}

class FmsSideItem {
  const FmsSideItem(this.icon, this.label, {this.badge});

  final IconData icon;
  final String label;
  final String? badge;
}

/// Side menu for tablets and desktop that shrinks to a column of icons.
class FmsSidebar extends StatefulWidget {
  const FmsSidebar({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    this.radius,
  });

  final List<FmsSideItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final double? radius;

  @override
  State<FmsSidebar> createState() => _FmsSidebarState();
}

class _FmsSidebarState extends State<FmsSidebar> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  double get _row => _fms.by(50, 40);
  static const double _gap = 4;
  bool _small = false;

  Widget _item(int i, ColorScheme c) {
    final FmsSideItem item = widget.items[i];
    final bool on = i == widget.index;
    final String? badge = item.badge;
    final Color ink = on ? _fms.onPick(c) : c.onSurfaceVariant;

    return Tooltip(
      message: _small ? item.label : '',
      child: Semantics(
        button: true,
        selected: on,
        label: item.label,
        excludeSemantics: true,
        onTap: () => widget.onChanged(i),
        child: InkWell(
          borderRadius: BorderRadius.circular(_radius),
          onTap: () => widget.onChanged(i),
          child: SizedBox(
            height: _row,
            child: Row(
              children: [
                SizedBox(width: _fms.by(13, 10)),
                Icon(item.icon, size: _fms.by(25, 20), color: ink),
                SizedBox(width: _fms.by(13, 10)),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: TextStyle(
                      color: ink,
                      fontSize: _fms.by(_fms.text, _fms.text - 1),
                      fontWeight: _fms.by(_fms.bold, _fms.semi),
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    margin: const EdgeInsets.only(right: 13),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        color: c.onPrimaryContainer,
                        fontSize: _fms.font(13),
                        fontWeight: _fms.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: AnimatedContainer(
        duration: _fms.time(420),
        curve: Curves.easeOutQuint,
        width: _small ? _fms.by(75, 58) : _fms.by(250, 220),
        padding: EdgeInsets.all(_fms.by(10, 8)),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(_radius + _fms.by(10, 4)),
          border: Border.all(color: c.outlineVariant, width: _fms.line),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                tooltip: _small ? 'Lebarkan menu' : 'Ciutkan menu',
                onPressed: () => setState(() => _small = !_small),
                icon: AnimatedRotation(
                  turns: _small ? 0.5 : 0,
                  duration: _fms.time(420),
                  curve: _fms.spring,
                  child: Icon(Icons.arrow_back_rounded, color: c.onSurface),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: widget.items.length * (_row + _gap),
                child: ClipRect(
                  // Rows keep their full width: labels are cut, not squeezed.
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: _fms.by(226, 202),
                    maxWidth: _fms.by(226, 202),
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: _fms.time(420),
                          curve: _fms.spring,
                          top: widget.index * (_row + _gap),
                          left: 0,
                          width: _small ? _fms.by(51, 40) : _fms.by(226, 202),
                          height: _row,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _fms.pick(c),
                              borderRadius: BorderRadius.circular(_radius),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (int i = 0; i < widget.items.length; i++) ...[
                              _item(i, c),
                              const SizedBox(height: _gap),
                            ],
                          ],
                        ),
                      ],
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

/// Page with a large title that shrinks between the icons while scrolling.
class FmsCollapsingPage extends StatelessWidget {
  const FmsCollapsingPage({
    super.key,
    required this.title,
    required this.slivers,
    this.actions = const [],
    this.onBack,
    this.radius,
  });

  final String title;
  final List<Widget> slivers;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final double radius = this.radius ?? fms.radius;
    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _CollapsingHeader(
            title: title,
            actions: actions,
            onBack: onBack ?? () => Navigator.maybePop(context),
            radius: radius,
            top: MediaQuery.paddingOf(context).top,
          ),
        ),
        ...slivers,
      ],
    );
  }
}

class _CollapsingHeader extends SliverPersistentHeaderDelegate {
  const _CollapsingHeader({
    required this.title,
    required this.actions,
    required this.onBack,
    required this.radius,
    required this.top,
  });

  final String title;
  final List<Widget> actions;
  final VoidCallback onBack;
  final double radius;
  final double top;

  @override
  double get minExtent => 56 + top;

  @override
  double get maxExtent => 124 + top;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsTokens fms = FmsTokens.of(context);
    final Color ink = fms.by(c.onPrimary, c.onSurface);
    final double t = (shrink / (maxExtent - minExtent)).clamp(0.0, 1.0);
    // Move sideways first, so the title never crosses the back arrow.
    final double side = (t * 1.8).clamp(0.0, 1.0);

    return Material(
      color: fms.by(c.primary, c.surface),
      clipBehavior: Clip.antiAlias,
      shape: fms.corporate
          ? Border(
              bottom: BorderSide(color: c.outlineVariant, width: fms.line),
            )
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(radius * 1.5 * (1 - t)),
              ),
            ),
      child: IconTheme(
        data: IconThemeData(color: ink),
        child: Stack(
          children: [
            Positioned(
              left: 4,
              top: top + 4,
              child: IconButton(
                tooltip: 'Kembali',
                onPressed: onBack,
                icon: Icon(Icons.arrow_back_rounded, color: ink),
              ),
            ),
            Positioned(
              right: 4,
              top: top + 4,
              child: Row(children: actions),
            ),
            Positioned(
              left: 20 + 40 * side,
              top: top + 62 - 56 * t,
              height: 44,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: ink,
                    fontSize: fms.by(36, 26) - fms.by(17, 9) * t,
                    fontWeight: fms.heavy,
                    letterSpacing: fms.by(-1, -0.4) + fms.by(0.7, 0.2) * t,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_CollapsingHeader old) =>
      old.title != title ||
      old.actions != actions ||
      old.radius != radius ||
      old.top != top;
}

/// Stacked toasts with an optional undo action. Call [FmsToast.show].
class FmsToast {
  const FmsToast._({
    required this.id,
    required this.message,
    required this.danger,
    required this.life,
    this.actionLabel,
    this.onAction,
  });

  final int id;
  final String message;
  final bool danger;
  final Duration life;
  final String? actionLabel;
  final VoidCallback? onAction;

  static final ValueNotifier<List<FmsToast>> _queue =
      ValueNotifier<List<FmsToast>>(const []);
  static OverlayEntry? _entry;
  static int _next = 0;

  static void show(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    bool danger = false,
    Duration life = const Duration(seconds: 5),
  }) {
    if (_entry == null) {
      _entry = OverlayEntry(builder: (_) => const _ToastStack());
      Overlay.of(context, rootOverlay: true).insert(_entry!);
    }
    _queue.value = [
      ..._queue.value,
      FmsToast._(
        id: _next++,
        message: message,
        danger: danger,
        life: life,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    ];
  }

  static void _remove(int id) {
    _queue.value = [
      for (final FmsToast toast in _queue.value)
        if (toast.id != id) toast,
    ];
    if (_queue.value.isNotEmpty) return;
    _entry?.remove();
    _entry = null;
  }
}

class _ToastStack extends StatelessWidget {
  const _ToastStack();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 18 + MediaQuery.paddingOf(context).bottom,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: ValueListenableBuilder<List<FmsToast>>(
            valueListenable: FmsToast._queue,
            builder: (BuildContext context, List<FmsToast> all, _) => Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                for (final (int i, FmsToast toast) in all.indexed)
                  _ToastCard(
                    key: ValueKey<int>(toast.id),
                    toast: toast,
                    depth: all.length - 1 - i,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastCard extends StatefulWidget {
  const _ToastCard({super.key, required this.toast, required this.depth});

  final FmsToast toast;

  /// Zero for the newest toast, one for the toast behind it, and so on.
  final int depth;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);

  static const Color _success = Color(0xFF16794A);

  late final AnimationController _life =
      AnimationController(vsync: this, duration: widget.toast.life)
        ..addStatusListener((AnimationStatus status) {
          if (status == AnimationStatus.completed) _close();
        });
  bool _entered = false;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _life.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _entered = true);
    });
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  void _close() {
    if (_leaving) return;
    setState(() => _leaving = true);
    Timer(_fms.time(220), () => FmsToast._remove(widget.toast.id));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsToast toast = widget.toast;
    final String? action = toast.actionLabel;
    final Color mark = toast.danger ? c.error : _success;

    return AnimatedSlide(
      offset: Offset(0, _entered ? widget.depth * -0.22 : 1.6),
      duration: _fms.duration,
      curve: _fms.spring,
      child: AnimatedScale(
        scale: 1 - widget.depth.clamp(0, 3) * 0.06,
        duration: _fms.duration,
        curve: _fms.spring,
        child: AnimatedOpacity(
          opacity: _leaving || widget.depth > 2 ? 0 : 1,
          duration: _fms.time(220),
          child: Dismissible(
            key: ValueKey<int>(toast.id),
            onDismissed: (_) => FmsToast._remove(toast.id),
            child: Material(
              color: c.onSurface,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: Semantics(
                liveRegion: true,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                      child: Row(
                        children: [
                          CircleAvatar(radius: 6, backgroundColor: mark),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                toast.message,
                                style: TextStyle(
                                  color: c.surface,
                                  fontSize: _fms.text,
                                  fontWeight: _fms.semi,
                                ),
                              ),
                            ),
                          ),
                          if (action != null)
                            TextButton(
                              onPressed: () {
                                toast.onAction?.call();
                                _close();
                              },
                              // The toast is dark in light mode and light in dark
                              // mode, so the plain brand color would be unreadable.
                              style: TextButton.styleFrom(
                                foregroundColor: Color.lerp(
                                  c.surface,
                                  c.primary,
                                  0.45,
                                ),
                              ),
                              child: Text(
                                action,
                                style: TextStyle(
                                  fontSize: _fms.text,
                                  fontWeight: _fms.heavy,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // The shrinking line is the timer.
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 4,
                      child: AnimatedBuilder(
                        animation: _life,
                        builder: (BuildContext context, Widget? child) =>
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: 1 - _life.value,
                              child: child,
                            ),
                        child: ColoredBox(color: mark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Confirmation dialog that grows out of the widget that opened it.
/// Completes with true only when the main button is pressed.
Future<bool> showFmsDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batal',
  bool danger = false,
  double? radius,
}) async {
  final FmsTokens fms = FmsTokens.of(context);
  // Turn the opener's center into an alignment on the screen.
  final RenderBox? box = context.findRenderObject() as RenderBox?;
  final Size screen = MediaQuery.sizeOf(context);
  Alignment origin = Alignment.center;
  if (box != null && box.hasSize) {
    final Offset at = box.localToGlobal(box.size.center(Offset.zero));
    origin = Alignment(
      at.dx / screen.width * 2 - 1,
      at.dy / screen.height * 2 - 1,
    );
  }

  final bool? answer = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: cancelLabel,
    barrierColor: Colors.black.withValues(alpha: fms.by(0.55, 0.4)),
    transitionDuration: fms.time(420),
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> a,
          Animation<double> _,
          Widget child,
        ) {
          final double t = a.status == AnimationStatus.reverse
              ? a.value
              : fms.spring.transform(a.value);
          // Grows out of the opener in Global, only settles in Corporate.
          final double from = fms.lively ? 0.3 : 0.97;
          return Opacity(
            opacity: (a.value * 3).clamp(0.0, 1.0),
            child: Transform.scale(
              alignment: origin,
              scale: from + (1 - from) * t,
              child: child,
            ),
          );
        },
    pageBuilder:
        (
          BuildContext context,
          Animation<double> enter,
          Animation<double> exit,
        ) {
          final ColorScheme c = Theme.of(context).colorScheme;
          final RoundedRectangleBorder shape = RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fms.buttonRadius),
          );
          final Size button = Size(64, fms.buttonHeight);
          final EdgeInsets inset = EdgeInsets.symmetric(
            horizontal: fms.buttonPad - 2,
          );
          final TextStyle words = TextStyle(
            fontSize: fms.text,
            fontWeight: fms.bold,
          );

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: fms.by(422, 452)),
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      radius ?? fms.boxRadius,
                    ),
                    boxShadow: fms.lift(),
                  ),
                  child: Material(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(
                      radius ?? fms.boxRadius,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(fms.boxPad + fms.by(8, 4)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: TextStyle(
                                color: c.onSurface,
                                fontSize: fms.font(24),
                                height: 1.2,
                                fontWeight: fms.by(fms.heavy, fms.bold),
                              ),
                            ),
                          ),
                          SizedBox(height: fms.by(8, 6)),
                          Text(
                            message,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: fms.by(fms.text, fms.text - 1),
                              height: 1.5,
                            ),
                          ),
                          SizedBox(height: fms.by(22, 18)),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Wrap(
                              spacing: fms.gap,
                              runSpacing: fms.gap,
                              alignment: WrapAlignment.end,
                              children: [
                                OutlinedButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: button,
                                    padding: inset,
                                    textStyle: words,
                                    foregroundColor: c.onSurface,
                                    side: BorderSide(
                                      color: c.outlineVariant,
                                      width: fms.line,
                                    ),
                                    shape: shape,
                                  ),
                                  child: Text(cancelLabel),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: FilledButton.styleFrom(
                                    minimumSize: button,
                                    padding: inset,
                                    textStyle: words,
                                    backgroundColor: danger
                                        ? c.error
                                        : c.primary,
                                    foregroundColor: danger
                                        ? c.onError
                                        : c.onPrimary,
                                    shape: shape,
                                  ),
                                  child: Text(confirmLabel),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
  );
  return answer ?? false;
}

class FmsSheetAction {
  const FmsSheetAction(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// Action sheet from the bottom. Drag it down or tap outside to close.
/// Completes with the index of the picked action, or null.
Future<int?> showFmsSheet(
  BuildContext context, {
  required String title,
  required List<FmsSheetAction> actions,
  double? radius,
}) {
  final FmsTokens fms = FmsTokens.of(context);
  return showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 460),
    backgroundColor: Theme.of(context).colorScheme.surface,
    barrierColor: Colors.black.withValues(alpha: fms.by(0.55, 0.4)),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(radius ?? fms.radius * fms.by(1.8, 2)),
      ),
    ),
    builder: (BuildContext context) {
      final ColorScheme c = Theme.of(context).colorScheme;

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Text(
                  title,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: fms.font(22),
                    fontWeight: fms.by(fms.heavy, fms.bold),
                  ),
                ),
              ),
              for (final (int i, FmsSheetAction action) in actions.indexed)
                _SheetRow(
                  action: action,
                  index: i,
                  onTap: () => Navigator.pop(context, i),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.action,
    required this.index,
    required this.onTap,
  });

  final FmsSheetAction action;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;

    // Rows arrive one after another while the sheet slides up.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: fms.time(320 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, Widget? child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, fms.by(26, 6) * (1 - t)),
          child: child,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(fms.radius),
        onTap: onTap,
        child: SizedBox(
          height: fms.buttonHeight + fms.by(8, 6),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(action.icon, size: fms.by(25, 20), color: c.onSurface),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  action.label,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: fms.text,
                    fontWeight: fms.semi,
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

enum FmsAlertTone { success, warning, danger }

/// Message inside the page. It folds away when dismissed.
class FmsAlert extends StatefulWidget {
  const FmsAlert({
    super.key,
    required this.title,
    required this.message,
    this.tone = FmsAlertTone.success,
    this.onDismissed,
    this.radius,
  });

  final String title;
  final String message;
  final FmsAlertTone tone;
  final VoidCallback? onDismissed;
  final double? radius;

  @override
  State<FmsAlert> createState() => _FmsAlertState();
}

class _FmsAlertState extends State<FmsAlert>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  late final AnimationController _show = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );
  late final Animation<double> _size = CurvedAnimation(
    parent: _show,
    curve: Curves.easeOutCubic,
  );

  Future<void> _dismiss() async {
    await _show.reverse();
    widget.onDismissed?.call();
  }

  @override
  void dispose() {
    _show.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool dark = c.brightness == Brightness.dark;
    final (Color tone, IconData icon) = switch (widget.tone) {
      FmsAlertTone.success => (
        dark ? const Color(0xFF5FD697) : const Color(0xFF16794A),
        Icons.check_rounded,
      ),
      FmsAlertTone.warning => (
        dark ? const Color(0xFFFFC65C) : const Color(0xFF9A5700),
        Icons.warning_amber_rounded,
      ),
      FmsAlertTone.danger => (c.error, Icons.info_outline_rounded),
    };

    return SizeTransition(
      sizeFactor: _size,
      child: FadeTransition(
        opacity: _show,
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: _fms.by(
              const EdgeInsets.fromLTRB(14, 12, 6, 12),
              const EdgeInsets.fromLTRB(12, 4, 2, 4),
            ),
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                tone.withValues(alpha: _fms.by(0.13, 0.07)),
                c.surface,
              ),
              borderRadius: BorderRadius.circular(_radius),
              border: _fms.corporate
                  ? Border.all(
                      color: Color.alphaBlend(
                        tone.withValues(alpha: 0.32),
                        c.surface,
                      ),
                    )
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: _fms.by(38, 20),
                  height: _fms.by(38, 20),
                  decoration: BoxDecoration(
                    color: _fms.by(tone, Colors.transparent),
                    borderRadius: BorderRadius.circular(
                      _radius.clamp(6.0, 19.0),
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: _fms.by(22, 20),
                    color: _fms.by(c.surface, tone),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: _fms.text,
                          fontWeight: _fms.bold,
                        ),
                      ),
                      Text(
                        widget.message,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: _fms.font(15),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup pesan',
                  onPressed: _dismiss,
                  icon: Icon(
                    Icons.close_rounded,
                    size: _fms.by(24, 18),
                    color: c.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Progress ring. The percentage turns into a check mark at 100%.
class FmsProgressRing extends StatelessWidget {
  const FmsProgressRing({super.key, required this.value, this.size = 132});

  /// From 0 to 1.
  final double value;
  final double size;
  static const Color _success = Color(0xFF16794A);

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double progress = value.clamp(0.0, 1.0);
    final bool done = progress >= 1;
    final String text = '${(progress * 100).round()}%';

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        label: 'Progres',
        value: text,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _RingPainter(
              progress: progress,
              track: c.outlineVariant,
              color: done ? _success : c.primary,
              width: size * 0.11,
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: fms.time(420),
                switchInCurve: fms.spring,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (Widget child, Animation<double> a) =>
                    ScaleTransition(scale: a, child: child),
                child: done
                    ? Icon(
                        Icons.check_rounded,
                        key: const ValueKey<bool>(true),
                        size: size * 0.52,
                        color: _success,
                      )
                    : Text(
                        text,
                        key: const ValueKey<bool>(false),
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: size * 0.21,
                          fontWeight: fms.heavy,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.color,
    required this.width,
  });

  final double progress;
  final Color track;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(width / 2);
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

/// Placeholder bar. Use it inside [FmsSkeleton].
class FmsBone extends StatelessWidget {
  const FmsBone({super.key, this.width, required this.height, this.corner});

  final double? width;
  final double height;

  /// Kosong berarti mengikuti sudut kecil dari [FmsTokens].
  final double? corner;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          corner ?? FmsTokens.of(context).smallRadius * 0.85,
        ),
      ),
    );
  }
}

/// Sweeps one light across every bone in [child] while [loading] is true.
class FmsSkeleton extends StatefulWidget {
  const FmsSkeleton({super.key, required this.loading, required this.child});

  final bool loading;
  final Widget child;

  @override
  State<FmsSkeleton> createState() => _FmsSkeletonState();
}

class _FmsSkeletonState extends State<FmsSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.loading) return widget.child;
    final ColorScheme c = Theme.of(context).colorScheme;

    return Semantics(
      label: 'Memuat',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _sweep,
        builder: (BuildContext context, Widget? child) => ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (Rect bounds) => LinearGradient(
            begin: const Alignment(-1, -0.3),
            end: const Alignment(1, 0.3),
            colors: [
              c.outlineVariant,
              c.surfaceContainerHighest,
              c.outlineVariant,
            ],
            stops: const [0.35, 0.5, 0.65],
            transform: _Slide(_sweep.value * 3 - 1.5),
          ).createShader(bounds),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

class _Slide extends GradientTransform {
  const _Slide(this.shift);

  final double shift;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * shift, 0, 0);
}

/// Twenty-five dots that spell F, M, S in a loop.
class FmsDotLoader extends StatefulWidget {
  const FmsDotLoader({super.key, this.size = 96, this.color});

  final double size;
  final Color? color;

  @override
  State<FmsDotLoader> createState() => _FmsDotLoaderState();
}

class _FmsDotLoaderState extends State<FmsDotLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3300),
  )..repeat();

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat',
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _DotPainter(
            loop: _loop,
            color: widget.color ?? Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter({required this.loop, required this.color}) : super(repaint: loop);

  final Animation<double> loop;
  final Color color;

  static const List<String> _letters = [
    '1111110000111101000010000',
    '1000111011101011000110001',
    '0111110000011100000111110',
  ];

  double _scale(int letter, int dot) =>
      _letters[letter % 3][dot] == '1' ? 1 : 0.28;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    final double cell = size.width / 5;
    for (int i = 0; i < 25; i++) {
      final int column = i % 5;
      final int row = i ~/ 5;
      // Dots switch in a diagonal wave, so each one runs slightly late.
      final double t = (loop.value - (column + row) * 0.007) % 1 * 3;
      final int letter = t.floor();
      final double move = Curves.easeInOutCubic.transform(
        ((t - letter - 0.6) / 0.4).clamp(0.0, 1.0),
      );
      final double from = _scale(letter, i);
      final double to = _scale(letter + 1, i);
      canvas.drawCircle(
        Offset((column + 0.5) * cell, (row + 0.5) * cell),
        cell * 0.4 * (from + (to - from) * move),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) => old.color != color;
}

/// Four bars that rise one after another.
class FmsBarLoader extends StatefulWidget {
  const FmsBarLoader({super.key, this.height = 62, this.color});

  final double height;
  final Color? color;

  @override
  State<FmsBarLoader> createState() => _FmsBarLoaderState();
}

class _FmsBarLoaderState extends State<FmsBarLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  double _rise(int i) {
    final double t = (_loop.value - i * 0.12) % 1;
    if (t < 0.4) return Curves.easeInOut.transform(t / 0.4);
    if (t < 0.8) return 1 - Curves.easeInOut.transform((t - 0.4) / 0.4);
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final Color color = widget.color ?? Theme.of(context).colorScheme.primary;

    return Semantics(
      label: 'Memuat',
      child: SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _loop,
          builder: (BuildContext context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < 4; i++)
                Container(
                  width: 12,
                  height: widget.height * (0.25 + 0.75 * _rise(i)),
                  margin: EdgeInsets.only(left: i == 0 ? 0 : 7),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class FmsTipItem {
  const FmsTipItem(this.icon, this.label, this.onPressed);

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// Icon bar with one shared tooltip that glides between the buttons.
class FmsTipBar extends StatefulWidget {
  const FmsTipBar({super.key, required this.items, this.radius});

  final List<FmsTipItem> items;
  final double? radius;

  @override
  State<FmsTipBar> createState() => _FmsTipBarState();
}

class _FmsTipBarState extends State<FmsTipBar> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const double _cell = 54;

  Timer? _timer;
  int _index = 0;
  bool _visible = false;

  void _show(int i) {
    _timer?.cancel();
    setState(() {
      _index = i;
      _visible = true;
    });
  }

  void _hide([int delay = 90]) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: delay), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _button(int i, ColorScheme c) {
    final FmsTipItem item = widget.items[i];
    final bool on = _visible && i == _index;

    return MouseRegion(
      onEnter: (_) => _show(i),
      onExit: (_) => _hide(),
      child: Semantics(
        button: true,
        label: item.label,
        child: InkWell(
          borderRadius: BorderRadius.circular(_radius),
          onTap: item.onPressed,
          // On touch screens a long press shows the name for a moment.
          onLongPress: () {
            _show(i);
            _hide(1600);
          },
          child: AnimatedContainer(
            duration: _fms.time(200),
            width: _cell,
            height: _cell,
            decoration: BoxDecoration(
              color: on
                  ? c.primaryContainer
                  : c.primaryContainer.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(_radius),
            ),
            child: Icon(
              item.icon,
              size: _fms.by(25, 20),
              color: on ? c.onPrimaryContainer : c.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radius + 6),
            side: BorderSide(color: c.outlineVariant, width: _fms.line),
          ),
          child: Padding(
            padding: EdgeInsets.all(_fms.by(8, 4)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < widget.items.length; i++) _button(i, c),
              ],
            ),
          ),
        ),
        AnimatedPositioned(
          duration: _fms.time(420),
          curve: _fms.spring,
          left: 8 + _cell * (_index + 0.5),
          top: -52,
          child: FractionalTranslation(
            translation: const Offset(-0.5, 0),
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: AnimatedOpacity(
                  opacity: _visible ? 1 : 0,
                  duration: _fms.time(150),
                  child: AnimatedScale(
                    scale: _visible ? 1 : 0.8,
                    alignment: Alignment.bottomCenter,
                    duration: _fms.time(300),
                    curve: _fms.spring,
                    child: Container(
                      height: _fms.by(40, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: c.onSurface,
                        borderRadius: BorderRadius.circular(_radius),
                      ),
                      child: AnimatedSize(
                        duration: _fms.time(260),
                        curve: Curves.easeOutCubic,
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            widget.items[_index].label,
                            maxLines: 1,
                            style: TextStyle(
                              color: c.surface,
                              fontSize: _fms.font(15),
                              fontWeight: _fms.semi,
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
      ],
    );
  }
}

/// Notification bell. It rings every time [count] goes up.
class FmsBell extends StatefulWidget {
  const FmsBell({
    super.key,
    required this.count,
    required this.onPressed,
    this.radius,
  });

  final int count;
  final VoidCallback onPressed;
  final double? radius;

  @override
  State<FmsBell> createState() => _FmsBellState();
}

class _FmsBellState extends State<FmsBell> with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
    value: 1,
  );

  @override
  void didUpdateWidget(FmsBell old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count) _ring.forward(from: 0);
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int count = widget.count;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        button: true,
        liveRegion: true,
        label: count == 0
            ? 'Notifikasi, semua sudah dibaca'
            : 'Notifikasi, $count belum dibaca',
        excludeSemantics: true,
        onTap: widget.onPressed,
        child: SizedBox.square(
          dimension: _fms.by(104, 44),
          child: Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_radius * 2),
              side: BorderSide(color: c.outlineVariant, width: _fms.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onPressed,
              child: Stack(
                children: [
                  Center(
                    child: SizedBox.square(
                      dimension: _fms.by(60, 26),
                      child: CustomPaint(
                        painter: _BellPainter(
                          ring: _ring,
                          fill: c.primary,
                          ink: c.onSurface,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: _fms.by(12, 2),
                    top: _fms.by(10, 2),
                    child: AnimatedScale(
                      scale: count == 0 ? 0 : 1,
                      duration: _fms.time(350),
                      curve: _fms.spring,
                      child: Container(
                        constraints: BoxConstraints(minWidth: _fms.by(32, 18)),
                        height: _fms.by(32, 18),
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(
                          horizontal: _fms.by(6, 4),
                        ),
                        decoration: BoxDecoration(
                          color: c.error,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: c.surface,
                            width: _fms.by(3, 2),
                          ),
                        ),
                        child: Text(
                          count > 99 ? '99+' : '$count',
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            color: c.onError,
                            fontSize: _fms.by(_fms.font(14), 10),
                            fontWeight: _fms.heavy,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BellPainter extends CustomPainter {
  _BellPainter({required this.ring, required this.fill, required this.ink})
    : super(repaint: ring);

  final Animation<double> ring;
  final Color fill;
  final Color ink;

  /// A swing that loses height over time.
  double _angle(double t) => math.sin(t * math.pi * 6) * 0.3 * (1 - t);

  void _swing(Canvas canvas, double angle, VoidCallback draw) {
    canvas
      ..save()
      ..translate(24, 6)
      ..rotate(angle)
      ..translate(-24, -6);
    draw();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    final double t = ring.value;
    final Paint line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    final Path body = Path()
      ..moveTo(12, 19)
      ..arcToPoint(const Offset(36, 19), radius: const Radius.circular(12))
      ..lineTo(36, 29)
      ..lineTo(40, 35)
      ..lineTo(8, 35)
      ..lineTo(12, 29)
      ..close();

    // The clapper follows a moment later than the bell.
    _swing(canvas, _angle(math.max(0, t - 0.06)) * 1.4, () {
      canvas.drawArc(
        const Rect.fromLTRB(19, 33, 29, 43),
        0,
        math.pi,
        true,
        Paint()..color = ink,
      );
    });
    _swing(canvas, _angle(t), () {
      canvas
        ..drawPath(body, Paint()..color = fill)
        ..drawPath(body, line);
    });
  }

  @override
  bool shouldRepaint(_BellPainter old) => old.fill != fill || old.ink != ink;
}

/// Pull to refresh. The list slides down and uncovers a turning arrow.
class FmsPullRefresh extends StatefulWidget {
  const FmsPullRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.radius,
  });

  final Future<void> Function() onRefresh;

  /// A vertical scroll view, for example a ListView.
  final Widget child;
  final double? radius;

  @override
  State<FmsPullRefresh> createState() => _FmsPullRefreshState();
}

class _FmsPullRefreshState extends State<FmsPullRefresh>
    with TickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const double _trigger = 74;

  late final AnimationController _back = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  double _pull = 0;
  double _from = 0;
  double _to = 0;
  bool _busy = false;

  /// The sheet slows down the further it is pulled.
  double get _offset => _busy || _back.isAnimating || _pull == 0
      ? _from + (_to - _from) * Curves.easeOutCubic.transform(_back.value)
      : 130 * (1 - math.exp(-_pull / 130));

  @override
  void initState() {
    super.initState();
    _back.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _back.dispose();
    _spin.dispose();
    super.dispose();
  }

  void _glide(double to) {
    _from = _offset;
    _to = to;
    _pull = 0;
    _back.forward(from: 0);
  }

  Future<void> _release() async {
    if (_offset < _trigger) {
      _glide(0);
      return;
    }
    HapticFeedback.mediumImpact();
    _glide(_trigger);
    _busy = true;
    _spin.repeat();
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        _busy = false;
        _spin.stop();
        _glide(0);
      }
    }
  }

  bool _onScroll(ScrollNotification n) {
    if (_busy || n.depth != 0) return false;
    if (n is OverscrollNotification && n.overscroll < 0) {
      setState(() => _pull -= n.overscroll);
    } else if (n is ScrollUpdateNotification && _pull > 0) {
      setState(() => _pull = math.max(0, _pull - (n.scrollDelta ?? 0)));
    } else if (n is ScrollEndNotification && _pull > 0) {
      _release();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double offset = _offset;
    final double ready = (offset / _trigger).clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(_radius + 6),
      child: ColoredBox(
        // Plain while closed, so no color shows through the corners.
        color: offset > 0 ? c.primary : c.surface,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: _trigger,
              child: Center(
                child: RotationTransition(
                  turns: _spin,
                  child: Transform.rotate(
                    angle: offset * 0.07,
                    child: Transform.scale(
                      scale: 0.4 + 0.6 * ready,
                      child: Icon(
                        Icons.refresh_rounded,
                        size: 32,
                        color: c.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: Offset(0, offset),
              child: Material(
                color: c.surface,
                borderRadius: BorderRadius.circular(_radius + 6),
                clipBehavior: Clip.antiAlias,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: ScrollConfiguration(
                    // Clamping physics report the overscroll on every platform.
                    behavior: ScrollConfiguration.of(context).copyWith(
                      overscroll: false,
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: ClampingScrollPhysics(),
                      ),
                    ),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty state with a box that opens once when it appears.
class FmsEmptyState extends StatefulWidget {
  const FmsEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.radius,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double? radius;

  @override
  State<FmsEmptyState> createState() => _FmsEmptyStateState();
}

class _FmsEmptyStateState extends State<FmsEmptyState>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final Animation<double> _lid = CurvedAnimation(
    parent: _open,
    curve: _fms.spring,
  );

  @override
  void initState() {
    super.initState();
    _open.forward();
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String? action = widget.actionLabel;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => _open.forward(from: 0),
          child: CustomPaint(
            size: const Size(180, 126),
            painter: _BoxPainter(open: _lid, scheme: c),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: c.onSurface,
            fontSize: _fms.font(19),
            fontWeight: _fms.heavy,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.message,
          textAlign: TextAlign.center,
          style: TextStyle(color: c.onSurfaceVariant, fontSize: _fms.font(15)),
        ),
        if (action != null) ...[
          const SizedBox(height: 16),
          FilledButton(
            onPressed: widget.onAction,
            style: FilledButton.styleFrom(
              minimumSize: Size(64, _fms.buttonHeight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_radius),
              ),
            ),
            child: Text(action),
          ),
        ],
      ],
    );
  }
}

class _BoxPainter extends CustomPainter {
  _BoxPainter({required this.open, required this.scheme})
    : super(repaint: open);

  final Animation<double> open;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200);
    final double t = open.value;
    final Paint line = Paint()
      ..color = scheme.onSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;

    void shape(List<Offset> points, Color color, {double turn = 0}) {
      final Path path = Path()..addPolygon(points, true);
      canvas
        ..save()
        ..translate(points.first.dx, points.first.dy)
        ..rotate(turn)
        ..translate(-points.first.dx, -points.first.dy)
        ..drawPath(path, Paint()..color = color)
        ..drawPath(path, line)
        ..restore();
    }

    canvas.drawOval(
      const Rect.fromLTRB(34, 121, 166, 135),
      Paint()..color = scheme.outlineVariant,
    );
    shape(const [
      Offset(48, 72),
      Offset(152, 72),
      Offset(140, 58),
      Offset(60, 58),
    ], scheme.onSurface);

    // The sheet rises out of the box and leans a little.
    canvas
      ..save()
      ..translate(100, 60 + 38 - 48 * t)
      ..rotate(-0.07 * t);
    final RRect sheet = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 52, height: 52),
      const Radius.circular(5),
    );
    canvas
      ..drawRRect(sheet, Paint()..color = scheme.surface)
      ..drawRRect(sheet, line);
    final Paint text = Paint()
      ..color = scheme.outlineVariant
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(-16, -12 + i * 12),
        Offset(i == 2 ? 4 : 16, -12 + i * 12),
        text,
      );
    }
    canvas.restore();

    shape(const [
      Offset(44, 72),
      Offset(156, 72),
      Offset(148, 126),
      Offset(52, 126),
    ], scheme.primary);
    final double lid = math.pi / 180 * 24 * t;
    shape(
      const [Offset(44, 72), Offset(100, 72), Offset(86, 92), Offset(32, 92)],
      scheme.primaryContainer,
      turn: lid,
    );
    shape(
      const [
        Offset(156, 72),
        Offset(100, 72),
        Offset(114, 92),
        Offset(168, 92),
      ],
      scheme.primaryContainer,
      turn: -lid,
    );
  }

  @override
  bool shouldRepaint(_BoxPainter old) => old.scheme != scheme;
}

/// Product card that tilts toward the pointer and counts what was added.
class FmsProductCard extends StatefulWidget {
  const FmsProductCard({
    super.key,
    required this.title,
    required this.price,
    this.art,
    this.onAdd,
    this.width = 260,
    this.radius,
  });

  final String title;
  final String price;

  /// Picture at the top. Defaults to a simple cup.
  final Widget? art;
  final ValueChanged<int>? onAdd;
  final double width;
  final double? radius;

  @override
  State<FmsProductCard> createState() => _FmsProductCardState();
}

class _FmsProductCardState extends State<FmsProductCard> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  Offset _tilt = Offset.zero;
  bool _live = false;
  int _count = 0;

  void _lean(Offset local, Size size) {
    setState(() {
      _live = true;
      _tilt = Offset(
        (local.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
        (local.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
      );
    });
  }

  void _rest() {
    setState(() {
      _live = false;
      _tilt = Offset.zero;
    });
  }

  void _add() {
    HapticFeedback.lightImpact();
    setState(() => _count++);
    widget.onAdd?.call(_count);
  }

  Widget _button(ColorScheme c) {
    return Semantics(
      button: true,
      label: _count == 0
          ? 'Tambah ${widget.title}'
          : 'Tambah ${widget.title}, sudah $_count',
      excludeSemantics: true,
      onTap: _add,
      child: Material(
        color: c.primary,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius * 1.4),
          side: BorderSide(color: c.surface, width: 4),
        ),
        child: InkWell(
          onTap: _add,
          child: SizedBox.square(
            dimension: _fms.by(56, _fms.buttonHeight),
            child: Center(
              child: AnimatedSwitcher(
                duration: _fms.time(380),
                switchInCurve: _fms.spring,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (Widget child, Animation<double> a) =>
                    ScaleTransition(scale: a, child: child),
                child: _count == 0
                    ? Icon(
                        Icons.add_rounded,
                        size: _fms.by(28, 20),
                        color: c.onPrimary,
                      )
                    : Text(
                        '$_count',
                        key: ValueKey<int>(_count),
                        style: TextStyle(
                          color: c.onPrimary,
                          fontSize: _fms.font(20),
                          fontWeight: _fms.heavy,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _picture(ColorScheme c) {
    final Widget? art = widget.art;
    if (art != null) return art;

    // Two layers move by different amounts, which reads as depth.
    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.translate(
          offset: Offset(56 - _tilt.dx * 10, -12 - _tilt.dy * 8),
          child: CircleAvatar(radius: 42, backgroundColor: c.primary),
        ),
        Transform.translate(
          offset: Offset(_tilt.dx * 12, _tilt.dy * 8),
          child: Icon(Icons.coffee_rounded, size: 100, color: c.onSurface),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    const double artHeight = 162;
    final Size size = Size(widget.width, artHeight + 78);

    return MouseRegion(
      onHover: (e) => _lean(e.localPosition, size),
      onExit: (_) => _rest(),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(end: _tilt),
        duration: Duration(milliseconds: _live ? 90 : 450),
        curve: _live ? Curves.linear : _fms.spring,
        builder: (BuildContext context, Offset t, Widget? child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..rotateX(t.dy * -0.12)
            ..rotateY(t.dx * 0.16),
          child: child,
        ),
        child: SizedBox(
          width: size.width,
          child: Stack(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(_radius * 1.5),
                  border: Border.all(color: c.outlineVariant, width: _fms.line),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(_radius * 1.5),
                      ),
                      child: ColoredBox(
                        color: c.primaryContainer,
                        child: SizedBox(height: artHeight, child: _picture(c)),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        _fms.boxPad,
                        _fms.by(14, 12),
                        _fms.boxPad,
                        _fms.by(16, 14),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.onSurface,
                              fontSize: _fms.font(17),
                              fontWeight: _fms.bold,
                            ),
                          ),
                          Text(
                            widget.price,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: _fms.text,
                              fontWeight: _fms.semi,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(right: 14, top: artHeight - 28, child: _button(c)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Overlapping initials that spread out when the last one is tapped.
class FmsAvatarGroup extends StatefulWidget {
  const FmsAvatarGroup({
    super.key,
    required this.names,
    this.visible = 4,
    this.size,
    this.radius,
  });

  final List<String> names;
  final int visible;
  final double? size;
  final double? radius;

  @override
  State<FmsAvatarGroup> createState() => _FmsAvatarGroupState();
}

class _FmsAvatarGroupState extends State<FmsAvatarGroup> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _size => widget.size ?? _fms.by(60, 36);
  double get _radius => widget.radius ?? _fms.radius;

  static const Duration _time = Duration(milliseconds: 450);
  bool _open = false;

  /// "Rani Wijaya" becomes "RW".
  String _initials(String name) => name
      .split(' ')
      .where((String part) => part.isNotEmpty)
      .take(2)
      .map((String part) => part[0].toUpperCase())
      .join();

  Widget _face(String text, Color fill, Color ink, ColorScheme c) {
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: c.surface, width: _fms.by(4, 2)),
        borderRadius: BorderRadius.circular(
          _fms.by((_radius * 1.5).clamp(12.0, 30.0), 99),
        ),
      ),
      child: Text(
        text,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          color: ink,
          fontSize: _size * 0.3,
          fontWeight: _fms.heavy,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<(Color, Color)> colors = [
      (c.primary, c.onPrimary),
      (c.onSurface, c.surface),
      (c.primaryContainer, c.onPrimaryContainer),
      (c.onPrimaryContainer, c.surface),
    ];
    final int hidden = widget.names.length - widget.visible;
    final int shown = _open || hidden <= 0
        ? widget.names.length
        : widget.visible;
    final int slots = shown + (hidden > 0 ? 1 : 0);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double step = _open ? _size + 6 : _size - _fms.by(16, 6);
        final int perRow = _open
            ? ((box.maxWidth + 6) / step).floor().clamp(1, slots)
            : slots;
        final int rows = (slots / perRow).ceil();

        Offset place(int i) =>
            Offset((i % perRow) * step, (i ~/ perRow) * (_size + 6));

        return AnimatedContainer(
          duration: _time,
          curve: Curves.easeOutQuint,
          width: (perRow - 1) * step + _size,
          height: rows * _size + (rows - 1) * 6,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (int i = 0; i < widget.names.length; i++)
                AnimatedPositioned(
                  key: ValueKey<String>(widget.names[i]),
                  duration: _time,
                  curve: _fms.spring,
                  left: place(i < shown ? i : shown).dx,
                  top: place(i < shown ? i : shown).dy,
                  child: AnimatedScale(
                    scale: i < shown ? 1 : 0,
                    duration: _time,
                    curve: _fms.spring,
                    child: Tooltip(
                      message: widget.names[i],
                      child: _face(
                        _initials(widget.names[i]),
                        colors[i % 4].$1,
                        colors[i % 4].$2,
                        c,
                      ),
                    ),
                  ),
                ),
              if (hidden > 0)
                AnimatedPositioned(
                  duration: _time,
                  curve: _fms.spring,
                  left: place(slots - 1).dx,
                  top: place(slots - 1).dy,
                  child: Semantics(
                    button: true,
                    expanded: _open,
                    label: _open ? 'Ciutkan' : 'Tampilkan $hidden orang lagi',
                    excludeSemantics: true,
                    onTap: () => setState(() => _open = !_open),
                    child: GestureDetector(
                      onTap: () => setState(() => _open = !_open),
                      child: _face(
                        _open ? '−' : '+$hidden',
                        c.onSurfaceVariant,
                        c.surface,
                        c,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Headline number with a trend line. Touch the line to read one point.
class FmsStatCard extends StatefulWidget {
  const FmsStatCard({
    super.key,
    required this.label,
    required this.values,
    required this.labels,
    required this.format,
    this.delta,
    this.radius,
  });

  final String label;
  final List<double> values;
  final List<String> labels;
  final String Function(double value) format;
  final String? delta;
  final double? radius;

  @override
  State<FmsStatCard> createState() => _FmsStatCardState();
}

class _FmsStatCardState extends State<FmsStatCard>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const Color _success = Color(0xFF16794A);

  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();
  int? _picked;

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  void _pick(double dx, double width) {
    final int last = widget.values.length - 1;
    final double t = ((dx - 20) / (width - 40)).clamp(0.0, 1.0);
    setState(() => _picked = (t * last).round());
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.values.length == widget.labels.length);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double total = widget.values.fold(0, (double a, double b) => a + b);
    final int? picked = _picked;
    final String? delta = widget.delta;
    final Color up = c.brightness == Brightness.dark
        ? const Color(0xFF5FD697)
        : _success;

    return Semantics(
      container: true,
      label: '${widget.label}, ${widget.format(total)}, ${delta ?? ''}',
      excludeSemantics: true,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(_radius + 8),
          border: Border.all(color: c.outlineVariant, width: _fms.line),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                _fms.boxPad + _fms.by(2, 0),
                _fms.boxPad,
                _fms.boxPad + _fms.by(2, 0),
                0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    picked == null ? widget.label : widget.labels[picked],
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.font(15),
                      fontWeight: _fms.semi,
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _draw,
                    builder: (BuildContext context, _) {
                      final double t = Curves.easeOutQuart.transform(
                        _draw.value,
                      );
                      return FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.format(
                            picked == null ? total * t : widget.values[picked],
                          ),
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: _fms.font(38),
                            fontWeight: _fms.heavy,
                            letterSpacing: -1.2,
                          ),
                        ),
                      );
                    },
                  ),
                  if (delta != null)
                    Row(
                      children: [
                        Icon(Icons.arrow_upward_rounded, size: 17, color: up),
                        const SizedBox(width: 4),
                        Text(
                          delta,
                          style: TextStyle(
                            color: up,
                            fontSize: _fms.font(15),
                            fontWeight: _fms.bold,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) {
                return MouseRegion(
                  onHover: (e) => _pick(e.localPosition.dx, box.maxWidth),
                  onExit: (_) => setState(() => _picked = null),
                  child: GestureDetector(
                    onHorizontalDragUpdate: (DragUpdateDetails d) =>
                        _pick(d.localPosition.dx, box.maxWidth),
                    onHorizontalDragEnd: (_) => setState(() => _picked = null),
                    onTapDown: (TapDownDetails d) =>
                        _pick(d.localPosition.dx, box.maxWidth),
                    onTapUp: (_) => setState(() => _picked = null),
                    child: CustomPaint(
                      size: Size(box.maxWidth, 100),
                      painter: _TrendPainter(
                        values: widget.values,
                        progress: _draw,
                        picked: picked ?? widget.values.length - 1,
                        line: c.onPrimaryContainer,
                        fill: c.primaryContainer,
                        ring: c.surface,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.values,
    required this.progress,
    required this.picked,
    required this.line,
    required this.fill,
    required this.ring,
  }) : super(repaint: progress);

  final List<double> values;
  final Animation<double> progress;
  final int picked;
  final Color line;
  final Color fill;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final double low = values.reduce(math.min) * 0.8;
    final double high = values.reduce(math.max);
    final double step = (size.width - 40) / (values.length - 1);
    Offset at(int i) => Offset(
      20 + step * i,
      size.height - 16 - (values[i] - low) / (high - low) * 68,
    );

    final Path trend = Path()..moveTo(at(0).dx, at(0).dy);
    for (int i = 1; i < values.length; i++) {
      final Offset a = at(i - 1);
      final Offset b = at(i);
      final double mid = (a.dx + b.dx) / 2;
      trend.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    final Path area = Path.from(trend)
      ..lineTo(size.width, at(values.length - 1).dy)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, at(0).dy)
      ..close();

    // Uncover the chart from left to right.
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTWH(
          0,
          0,
          size.width * Curves.easeInOutCubic.transform(progress.value),
          size.height,
        ),
      )
      ..drawPath(area, Paint()..color = fill)
      ..drawPath(
        trend,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
    if (progress.value < 1) return;
    canvas
      ..drawCircle(at(picked), 7.5, Paint()..color = ring)
      ..drawCircle(at(picked), 5, Paint()..color = line);
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.picked != picked || old.values != values || old.line != line;
}

/// Bar chart with one highlighted bar and its value written large.
class FmsBarChart extends StatefulWidget {
  const FmsBarChart({
    super.key,
    required this.title,
    required this.values,
    required this.labels,
    this.unit = '',
    this.max,
    this.height = 170,
    this.radius,
  });

  final String title;
  final List<double> values;
  final List<String> labels;
  final String unit;

  /// Top of the scale. Set it when two charts must share one scale.
  final double? max;
  final double height;
  final double? radius;

  @override
  State<FmsBarChart> createState() => _FmsBarChartState();
}

class _FmsBarChartState extends State<FmsBarChart> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  late int _picked = widget.values.indexOf(widget.values.reduce(math.max));

  String _write(int i) {
    final double value = widget.values[i];
    final String number = value == value.roundToDouble()
        ? '${value.round()}'
        : '$value';
    return '$number ${widget.unit}'.trim();
  }

  Widget _bar(int i, double top, ColorScheme c) {
    final bool on = i == _picked;
    final double target = (widget.values[i] / top).clamp(0.0, 1.0);

    // The whole column is the hit area; the bar itself stays slim.
    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        label: '${widget.labels[i]}, ${_write(i)}',
        excludeSemantics: true,
        onTap: () => setState(() => _picked = i),
        child: MouseRegion(
          onEnter: (_) => setState(() => _picked = i),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _picked = i),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: widget.height,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: target),
                      duration: Duration(milliseconds: 450 + i * 45),
                      curve: _fms.spring,
                      builder: (BuildContext context, double t, _) =>
                          AnimatedContainer(
                            duration: _fms.time(200),
                            width: 30,
                            height: math.max(0, widget.height * 0.92 * t),
                            decoration: BoxDecoration(
                              color: on
                                  ? c.primary
                                  : Color.alphaBlend(
                                      c.onPrimaryContainer.withValues(
                                        alpha: 0.32,
                                      ),
                                      c.surface,
                                    ),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(math.min(8, _radius)),
                              ),
                            ),
                          ),
                    ),
                  ),
                ),
                Container(height: 2, color: c.outlineVariant),
                const SizedBox(height: 8),
                Text(
                  widget.labels[i],
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.2),
                  style: TextStyle(
                    color: on ? c.onSurface : c.onSurfaceVariant,
                    fontSize: _fms.font(14),
                    fontWeight: _fms.semi,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.values.length == widget.labels.length);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double top = widget.max ?? widget.values.reduce(math.max);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: TextStyle(
            color: c.onSurfaceVariant,
            fontSize: _fms.font(15),
            fontWeight: _fms.semi,
          ),
        ),
        Text(
          '${_write(_picked)}, ${widget.labels[_picked]}',
          style: TextStyle(
            color: c.onSurface,
            fontSize: _fms.font(26),
            fontWeight: _fms.heavy,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (int i = 0; i < widget.values.length; i++) _bar(i, top, c),
          ],
        ),
      ],
    );
  }
}

class FmsCell {
  const FmsCell(this.text, {this.sort});

  final String text;

  /// Raw value used for sorting. Cells with a number align to the right.
  final num? sort;
}

/// Table whose rows slide to their new place when a column is sorted.
class FmsSortableTable extends StatefulWidget {
  const FmsSortableTable({
    super.key,
    required this.columns,
    required this.rows,
    this.sortColumn,
    this.radius,
  });

  final List<String> columns;
  final List<List<FmsCell>> rows;
  final int? sortColumn;
  final double? radius;

  @override
  State<FmsSortableTable> createState() => _FmsSortableTableState();
}

class _FmsSortableTableState extends State<FmsSortableTable> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const double _height = 50;

  late int? _column = widget.sortColumn;
  bool _ascending = true;

  void _sort(int column) {
    setState(() {
      _ascending = column != _column || !_ascending;
      _column = column;
    });
  }

  /// For every row, the position it should take on screen.
  List<int> get _places {
    final int? column = _column;
    final List<int> order = [for (int i = 0; i < widget.rows.length; i++) i];
    if (column != null) {
      order.sort((int a, int b) {
        final FmsCell x = widget.rows[a][column];
        final FmsCell y = widget.rows[b][column];
        final num? m = x.sort;
        final num? n = y.sort;
        final int result = m != null && n != null
            ? m.compareTo(n)
            : x.text.toLowerCase().compareTo(y.text.toLowerCase());
        return _ascending ? result : -result;
      });
    }
    return [for (int i = 0; i < order.length; i++) order.indexOf(i)];
  }

  /// Natural width of every column: its longest text plus padding.
  late List<double> _widths;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measure();
  }

  @override
  void didUpdateWidget(FmsSortableTable old) {
    super.didUpdateWidget(old);
    _measure();
  }

  void _measure() {
    final TextStyle base =
        Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    final TextPainter painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    double measure(String text, FontWeight weight) {
      painter.text = TextSpan(
        text: text,
        style: base.copyWith(fontSize: _fms.font(15), fontWeight: weight),
      );
      painter.layout();
      return painter.width;
    }

    _widths = [
      for (int i = 0; i < widget.columns.length; i++)
        widget.rows.fold(
              // The head keeps room for the sort arrow.
              measure(widget.columns[i], _fms.bold) + 20,
              (double widest, List<FmsCell> row) =>
                  math.max(widest, measure(row[i].text, FontWeight.w400)),
            ) +
            22,
    ];
    painter.dispose();
  }

  int _flex(int column) => (_widths[column] * 10).ceil();

  bool _isNumber(int column) =>
      widget.rows.isNotEmpty && widget.rows.first[column].sort != null;

  Widget _head(int i, ColorScheme c) {
    final bool on = i == _column;
    final Color ink = on ? c.onSurface : c.onSurfaceVariant;

    return Expanded(
      flex: _flex(i),
      child: Semantics(
        button: true,
        label: 'Urutkan ${widget.columns[i]}',
        excludeSemantics: true,
        onTap: () => _sort(i),
        child: InkWell(
          onTap: () => _sort(i),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _fms.by(10, _fms.cellPad),
            ),
            child: Row(
              mainAxisAlignment: _isNumber(i)
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    widget.columns[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ink,
                      fontSize: _fms.font(15),
                      fontWeight: _fms.bold,
                    ),
                  ),
                ),
                AnimatedOpacity(
                  opacity: on ? 1 : 0,
                  duration: _fms.time(200),
                  child: AnimatedRotation(
                    turns: _ascending ? 0.5 : 0,
                    duration: _fms.time(300),
                    child: Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(List<FmsCell> cells, ColorScheme c) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.outlineVariant)),
      ),
      child: Row(
        children: [
          for (final (int i, FmsCell cell) in cells.indexed)
            Expanded(
              flex: _flex(i),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: _fms.by(10, _fms.cellPad),
                ),
                child: Text(
                  cell.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: cell.sort != null
                      ? TextAlign.end
                      : TextAlign.start,
                  style: TextStyle(
                    color: i == 0 ? c.onSurfaceVariant : c.onSurface,
                    fontSize: _fms.font(15),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<int> places = _places;

    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius + 4),
        side: BorderSide(color: c.outlineVariant, width: _fms.line),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double natural = _widths.fold(0, (double a, double b) => a + b);
          // Scrolls sideways instead of cutting numbers off on narrow phones.
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: math.max(
                natural,
                box.maxWidth.isFinite ? box.maxWidth : 0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: _height,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = 0; i < widget.columns.length; i++)
                          _head(i, c),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: _height * widget.rows.length,
                    child: Stack(
                      children: [
                        for (int i = 0; i < widget.rows.length; i++)
                          AnimatedPositioned(
                            key: ValueKey<int>(i),
                            duration: _fms.duration,
                            curve: _fms.spring,
                            top: places[i] * _height,
                            left: 0,
                            right: 0,
                            height: _height,
                            child: _row(widget.rows[i], c),
                          ),
                      ],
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

class FmsSwipeItem {
  const FmsSwipeItem(this.title, this.subtitle);

  final String title;
  final String subtitle;
}

/// List rows that open two actions. A long swipe deletes right away.
class FmsSwipeList extends StatefulWidget {
  const FmsSwipeList({
    super.key,
    required this.items,
    required this.onArchive,
    required this.onDelete,
    this.radius,
  });

  final List<FmsSwipeItem> items;
  final ValueChanged<FmsSwipeItem> onArchive;
  final ValueChanged<FmsSwipeItem> onDelete;
  final double? radius;

  @override
  State<FmsSwipeList> createState() => _FmsSwipeListState();
}

class _FmsSwipeListState extends State<FmsSwipeList> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  late final List<FmsSwipeItem> _items = [...widget.items];
  FmsSwipeItem? _opened;

  void _remove(FmsSwipeItem item, ValueChanged<FmsSwipeItem> report) {
    setState(() => _items.remove(item));
    report(item);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius + 4),
        side: BorderSide(color: c.outlineVariant, width: _fms.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final FmsSwipeItem item in _items)
            _SwipeRow(
              key: ObjectKey(item),
              item: item,
              opened: identical(item, _opened),
              onOpened: (bool open) =>
                  setState(() => _opened = open ? item : null),
              onArchive: () => _remove(item, widget.onArchive),
              onDelete: () => _remove(item, widget.onDelete),
            ),
        ],
      ),
    );
  }
}

class _SwipeRow extends StatefulWidget {
  const _SwipeRow({
    super.key,
    required this.item,
    required this.opened,
    required this.onOpened,
    required this.onArchive,
    required this.onDelete,
  });

  final FmsSwipeItem item;
  final bool opened;
  final ValueChanged<bool> onOpened;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  @override
  State<_SwipeRow> createState() => _SwipeRowState();
}

class _SwipeRowState extends State<_SwipeRow>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);

  static const double _open = -164;
  static const double _height = 76;

  late final AnimationController _fold = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );
  late final Animation<double> _size = CurvedAnimation(
    parent: _fold,
    curve: Curves.easeOutCubic,
  );
  double _x = 0;
  bool _dragging = false;

  @override
  void didUpdateWidget(_SwipeRow old) {
    super.didUpdateWidget(old);
    if (old.opened && !widget.opened) _x = 0;
  }

  @override
  void dispose() {
    _fold.dispose();
    super.dispose();
  }

  Future<void> _leave(double width, VoidCallback report) async {
    setState(() => _x = -width);
    await Future<void>.delayed(_fms.time(160));
    if (!mounted) return;
    await _fold.reverse();
    report();
  }

  void _release(double width) {
    _dragging = false;
    if (_x < -width * 0.62) {
      HapticFeedback.mediumImpact();
      _leave(width, widget.onDelete);
      return;
    }
    final bool open = _x < _open / 2;
    setState(() => _x = open ? _open : 0);
    widget.onOpened(open);
  }

  Widget _action(
    String label,
    IconData icon,
    Color fill,
    Color ink,
    VoidCallback onTap,
  ) {
    return Material(
      color: fill,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 82,
          height: _height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 23, color: ink),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  color: ink,
                  fontSize: _fms.font(14),
                  fontWeight: _fms.bold,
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

    return SizeTransition(
      sizeFactor: _size,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double width = box.maxWidth;

          return SizedBox(
            height: _height,
            child: Stack(
              children: [
                // Hidden once closed, so no color shows through the corners.
                AnimatedOpacity(
                  opacity: _x == 0 ? 0 : 1,
                  duration: Duration(milliseconds: _x == 0 ? 420 : 1),
                  curve: const Interval(0.9, 1),
                  alwaysIncludeSemantics: true,
                  child: ColoredBox(
                    color: c.primary,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _action(
                            'Arsip',
                            Icons.archive_outlined,
                            c.primary,
                            c.onPrimary,
                            () => _leave(width, widget.onArchive),
                          ),
                          _action(
                            'Hapus',
                            Icons.delete_outline_rounded,
                            c.error,
                            c.onError,
                            () => _leave(width, widget.onDelete),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: Duration(milliseconds: _dragging ? 0 : 420),
                  curve: _fms.spring,
                  left: _x,
                  width: width,
                  top: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onHorizontalDragStart: (_) => _dragging = true,
                    onHorizontalDragUpdate: (DragUpdateDetails d) {
                      setState(() {
                        _x = (_x + d.delta.dx).clamp(-width, 0.0);
                      });
                    },
                    onHorizontalDragEnd: (_) => _release(width),
                    onHorizontalDragCancel: () => _release(width),
                    child: Container(
                      decoration: BoxDecoration(
                        color: c.surface,
                        // Covers the left edge while the row bounces back.
                        boxShadow: [
                          BoxShadow(
                            color: c.surface,
                            offset: const Offset(-24, 0),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.onSurface,
                              fontSize: _fms.text,
                              fontWeight: _fms.bold,
                            ),
                          ),
                          Text(
                            widget.item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: _fms.font(15),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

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

class FmsTrackStep {
  const FmsTrackStep(this.title, this.caption);

  final String title;
  final String caption;
}

/// Tracking line that pours down to the current step and pulses there.
class FmsTimeline extends StatefulWidget {
  const FmsTimeline({
    super.key,
    required this.steps,
    required this.current,
    this.radius,
  });

  final List<FmsTrackStep> steps;
  final int current;
  final double? radius;

  @override
  State<FmsTimeline> createState() => _FmsTimelineState();
}

class _FmsTimelineState extends State<FmsTimeline>
    with TickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  late final AnimationController _pour = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 400 + widget.current * 400),
  )..forward();
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _pour.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Widget _node(int i, ColorScheme c) {
    final bool done = i < widget.current;
    final bool active = i == widget.current;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (BuildContext context, Widget? child) {
        final double t = _pulse.value;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              _fms.by(_radius.clamp(5.0, 13.0), 99),
            ),
            boxShadow: [
              if (active && _fms.lively)
                BoxShadow(
                  color: c.primary.withValues(alpha: 0.6 * (1 - t)),
                  spreadRadius: 16 * t,
                ),
            ],
          ),
          child: child,
        );
      },
      child: Container(
        width: _fms.by(26, 20),
        height: _fms.by(26, 20),
        decoration: BoxDecoration(
          color: done ? c.primary : c.surface,
          border: Border.all(
            color: done || active ? c.primary : c.outlineVariant,
            width: active ? _fms.by(8, 5) : _fms.by(4, 2),
          ),
          borderRadius: BorderRadius.circular(
            _fms.by(_radius.clamp(5.0, 13.0), 99),
          ),
        ),
        child: done
            ? Icon(
                Icons.check_rounded,
                size: _fms.by(17, 13),
                color: c.onPrimary,
              )
            : null,
      ),
    );
  }

  Widget _row(int i, ColorScheme c) {
    final FmsTrackStep step = widget.steps[i];
    final bool last = i == widget.steps.length - 1;
    final bool active = i == widget.current;
    final bool reached = i <= widget.current;

    return Semantics(
      selected: active,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: _fms.by(26, 20),
              child: Column(
                children: [
                  _node(i, c),
                  if (!last)
                    Expanded(
                      child: SizedBox(
                        width: _fms.by(4, 2),
                        child: ColoredBox(
                          color: c.outlineVariant,
                          child: AnimatedBuilder(
                            animation: _pour,
                            builder: (BuildContext context, _) {
                              // Each segment fills after the one above it.
                              final double all = _pour.value * widget.current;
                              return Transform.scale(
                                alignment: Alignment.topCenter,
                                scaleY: i < widget.current
                                    ? (all - i).clamp(0.0, 1.0)
                                    : 0,
                                child: ColoredBox(color: c.primary),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: _fms.by(20, 14)),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: last ? 0 : _fms.by(22, 16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: TextStyle(
                        color: reached ? c.onSurface : c.onSurfaceVariant,
                        fontSize: _fms.text,
                        fontWeight: _fms.bold,
                      ),
                    ),
                    Text(
                      step.caption,
                      style: TextStyle(
                        color: active
                            ? c.onPrimaryContainer
                            : c.onSurfaceVariant,
                        fontSize: _fms.by(_fms.font(15), _fms.text - 2),
                        fontWeight: active ? _fms.bold : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [for (int i = 0; i < widget.steps.length; i++) _row(i, c)],
    );
  }
}

class FmsStackItem {
  const FmsStackItem(this.kind, this.title, this.detail);

  final String kind;
  final String title;
  final String detail;
}

/// Pile of requests. Throw the top card right to approve, left to reject.
class FmsCardStack extends StatefulWidget {
  const FmsCardStack({
    super.key,
    required this.items,
    required this.onAnswer,
    this.height = 156,
    this.radius,
  });

  final List<FmsStackItem> items;
  final void Function(FmsStackItem item, bool approved) onAnswer;
  final double height;
  final double? radius;

  @override
  State<FmsCardStack> createState() => _FmsCardStackState();
}

class _FmsCardStackState extends State<FmsCardStack> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const Color _success = Color(0xFF16794A);

  late final List<FmsStackItem> _pile = [...widget.items];
  double _x = 0;
  bool _dragging = false;
  bool _thrown = false;

  Future<void> _answer(bool approved) async {
    if (_thrown || _pile.isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() {
      _dragging = false;
      _thrown = true;
      _x = approved ? 480 : -480;
    });
    await Future<void>.delayed(_fms.time(280));
    if (!mounted) return;
    final FmsStackItem item = _pile.first;
    setState(() {
      _pile.removeAt(0);
      _thrown = false;
      _x = 0;
    });
    widget.onAnswer(item, approved);
  }

  void _release() {
    if (_x.abs() > 90) {
      _answer(_x > 0);
    } else {
      setState(() {
        _dragging = false;
        _x = 0;
      });
    }
  }

  Widget _card(FmsStackItem item, bool top, ColorScheme c) {
    final bool yes = _x > 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(_fms.by(22, 18)),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(_radius * 1.6),
        border: Border.all(color: c.outlineVariant, width: _fms.line),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.kind,
                style: TextStyle(
                  color: c.onPrimaryContainer,
                  fontSize: _fms.font(15),
                  fontWeight: _fms.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.onSurface,
                  fontSize: _fms.font(24),
                  fontWeight: _fms.heavy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.onSurfaceVariant,
                  fontSize: _fms.text,
                ),
              ),
            ],
          ),
          if (top)
            Positioned(
              right: 0,
              top: 0,
              child: Opacity(
                opacity: math.min(1, _x.abs() / 70),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: yes ? _success : c.error,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    yes ? 'Setuju' : 'Tolak',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: _fms.heavy,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _button(bool approve, ColorScheme c) {
    return Semantics(
      button: true,
      label: approve ? 'Setujui' : 'Tolak',
      child: Material(
        color: approve ? _success : c.error,
        borderRadius: BorderRadius.circular(_radius * 1.4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _answer(approve),
          child: SizedBox.square(
            dimension: _fms.by(60, 44),
            child: Icon(
              approve ? Icons.check_rounded : Icons.close_rounded,
              size: _fms.by(30, 20),
              color: approve ? Colors.white : c.onError,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int shown = math.min(3, _pile.length);
    final double height = MediaQuery.textScalerOf(context).scale(widget.height);
    final Duration time = Duration(
      milliseconds: _dragging ? 0 : (_thrown ? 280 : 420),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height + 26,
          child: _pile.isEmpty
              ? Center(
                  child: Text(
                    'Semua sudah diproses',
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.text,
                    ),
                  ),
                )
              : Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Deepest card first, so the first item ends up on top.
                    for (int depth = shown - 1; depth >= 0; depth--)
                      AnimatedPositioned(
                        key: ObjectKey(_pile[depth]),
                        duration: time,
                        curve: _thrown ? Curves.easeIn : _fms.spring,
                        left: depth == 0 ? _x : 0,
                        right: depth == 0 ? -_x : 0,
                        top: depth * 13.0,
                        height: height,
                        child: AnimatedScale(
                          scale: 1 - depth * 0.06,
                          alignment: Alignment.bottomCenter,
                          duration: time,
                          curve: _fms.spring,
                          child: AnimatedRotation(
                            turns: depth == 0 ? _x / 5760 : 0,
                            duration: time,
                            child: GestureDetector(
                              onHorizontalDragStart: (_) => _dragging = true,
                              onHorizontalDragUpdate: (DragUpdateDetails d) {
                                if (_thrown || depth != 0) return;
                                setState(() => _x += d.delta.dx);
                              },
                              onHorizontalDragEnd: (_) => _release(),
                              onHorizontalDragCancel: _release,
                              child: _card(_pile[depth], depth == 0, c),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _button(false, c),
            const SizedBox(width: 18),
            _button(true, c),
          ],
        ),
      ],
    );
  }
}

class FmsReceiptLine {
  const FmsReceiptLine(this.name, this.amount);

  final String name;
  final String amount;
}

/// Thermal printer. The old receipt tears off, the new one feeds line by line.
class FmsReceipt extends StatefulWidget {
  const FmsReceipt({
    super.key,
    required this.store,
    required this.date,
    required this.lines,
    required this.total,
    this.onPrint,
    this.width = 290,
    this.radius,
  });

  final String store;
  final String date;
  final List<FmsReceiptLine> lines;
  final String total;
  final VoidCallback? onPrint;
  final double width;
  final double? radius;

  @override
  State<FmsReceipt> createState() => _FmsReceiptState();
}

class _FmsReceiptState extends State<FmsReceipt> with TickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.buttonRadius;

  late final AnimationController _tear = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final AnimationController _feed = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
    value: 1,
  );
  bool _busy = false;

  @override
  void dispose() {
    _tear.dispose();
    _feed.dispose();
    super.dispose();
  }

  Future<void> _print() async {
    if (_busy) return;
    setState(() => _busy = true);
    widget.onPrint?.call();
    await _tear.forward(from: 0);
    _tear.value = 0;
    await _feed.forward(from: 0);
    if (mounted) setState(() => _busy = false);
  }

  /// Moves in jumps, one line of paper at a time.
  double get _fed {
    final double steps = _feed.value * 13;
    final int whole = steps.floor();
    return (whole + Curves.easeOutQuart.transform(steps - whole)) / 13;
  }

  Widget _line(String name, String amount, {bool strong = false}) {
    final TextStyle style = TextStyle(
      color: const Color(0xFF1D1A17),
      fontFamily: 'monospace',
      fontSize: strong ? 16 : 14,
      height: 1.55,
      fontWeight: strong ? _fms.bold : FontWeight.w500,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(name, style: style)),
        const SizedBox(width: 10),
        Text(amount, style: style),
      ],
    );
  }

  Widget _paper() {
    const Color ink = Color(0xFF1D1A17);

    return PhysicalShape(
      clipper: const _TornEdge(),
      color: Colors.white,
      elevation: 1.5,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.store,
              style: TextStyle(
                color: ink,
                fontSize: _fms.font(17),
                fontWeight: _fms.heavy,
              ),
            ),
            Text(
              widget.date,
              style: TextStyle(color: ink, fontSize: _fms.font(13)),
            ),
            const Divider(height: 26, color: Color(0xFFB9B2AA)),
            for (final FmsReceiptLine line in widget.lines)
              _line(line.name, line.amount),
            const SizedBox(height: 6),
            _line('Total', widget.total, strong: true),
            const Divider(height: 26, color: Color(0xFFB9B2AA)),
            Text(
              'Terima kasih, sampai jumpa lagi',
              textAlign: TextAlign.center,
              style: TextStyle(color: ink, fontSize: _fms.font(13)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _printer(ColorScheme c) {
    return Container(
      height: 88,
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 9),
      decoration: BoxDecoration(
        color: _fms.by(c.onSurface, c.surfaceContainerHighest),
        borderRadius: BorderRadius.circular(_radius * 1.5),
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                FilledButton(
                  onPressed: _busy ? null : _print,
                  style: FilledButton.styleFrom(
                    minimumSize: Size(64, _fms.by(44, 36)),
                    backgroundColor: c.primary,
                    foregroundColor: c.onPrimary,
                    disabledBackgroundColor: c.primary.withValues(alpha: 0.5),
                    disabledForegroundColor: c.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_radius),
                    ),
                  ),
                  child: Text(_busy ? 'Mencetak' : 'Cetak struk'),
                ),
                const Spacer(),
                CircleAvatar(
                  radius: 6,
                  backgroundColor: _busy ? c.primary : const Color(0xFF16794A),
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
          Container(
            height: 7,
            decoration: BoxDecoration(
              color: _fms.by(
                c.surface.withValues(alpha: 0.28),
                c.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return SizedBox(
      width: widget.width,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 76, 24, 0),
            child: AnimatedBuilder(
              animation: Listenable.merge([_tear, _feed]),
              builder: (BuildContext context, Widget? child) {
                final double t = Curves.easeIn.transform(_tear.value);
                if (_tear.value > 0) {
                  return Opacity(
                    opacity: 1 - t,
                    child: Transform.translate(
                      offset: Offset(0, 260 * t),
                      child: Transform.rotate(angle: 0.22 * t, child: child),
                    ),
                  );
                }
                // The clip hides the part that is still inside the printer.
                return ClipRect(
                  child: FractionalTranslation(
                    translation: Offset(0, _fed - 1),
                    child: child,
                  ),
                );
              },
              child: _paper(),
            ),
          ),
          _printer(c),
        ],
      ),
    );
  }
}

/// Saw-tooth bottom edge, as if the paper was torn.
class _TornEdge extends CustomClipper<Path> {
  const _TornEdge();

  @override
  Path getClip(Size size) {
    const double tooth = 14;
    final int count = (size.width / tooth).ceil();
    final Path path = Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - 7);
    for (int i = count; i > 0; i--) {
      path
        ..lineTo((i - 0.5) * tooth, size.height)
        ..lineTo((i - 1) * tooth, size.height - 7);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_TornEdge old) => false;
}

/// Coupon whose right stub tears off when it is used.
class FmsVoucher extends StatefulWidget {
  const FmsVoucher({
    super.key,
    required this.title,
    required this.subtitle,
    this.caption,
    this.used = false,
    this.onChanged,
    this.radius,
  });

  final String title;
  final String subtitle;
  final String? caption;
  final bool used;
  final ValueChanged<bool>? onChanged;
  final double? radius;

  @override
  State<FmsVoucher> createState() => _FmsVoucherState();
}

class _FmsVoucherState extends State<FmsVoucher> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const Duration _time = Duration(milliseconds: 450);
  static const Color _success = Color(0xFF16794A);

  late bool _used = widget.used;

  void _toggle() {
    HapticFeedback.mediumImpact();
    setState(() => _used = !_used);
    widget.onChanged?.call(_used);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String? caption = widget.caption;
    final double radius = _radius * 1.2;

    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(_fms.by(132, 104)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipPath(
              clipper: _TicketClipper(radius: radius, notchOnRight: true),
              child: Container(
                color: _fms.pick(c),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.title,
                        style: TextStyle(
                          color: _fms.onPick(c),
                          fontSize: _fms.font(31),
                          height: 1.15,
                          fontWeight: _fms.heavy,
                          letterSpacing: -0.9,
                        ),
                      ),
                    ),
                    Text(
                      widget.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _fms.onPick(c),
                        fontSize: _fms.text,
                        fontWeight: _fms.semi,
                      ),
                    ),
                    if (caption != null)
                      Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _fms.onPick(c),
                          fontSize: _fms.font(14),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            toggled: _used,
            label: _used ? 'Kupon terpakai' : 'Pakai kupon',
            excludeSemantics: true,
            onTap: _toggle,
            child: GestureDetector(
              onTap: _toggle,
              child: AnimatedSlide(
                offset: _used ? const Offset(0.09, 0.05) : Offset.zero,
                duration: _time,
                curve: _fms.spring,
                child: AnimatedRotation(
                  turns: _used ? 0.025 : 0,
                  alignment: Alignment.bottomLeft,
                  duration: _time,
                  curve: _fms.spring,
                  child: ClipPath(
                    clipper: _TicketClipper(
                      radius: radius,
                      notchOnRight: false,
                    ),
                    child: AnimatedContainer(
                      duration: _fms.time(300),
                      width: _fms.by(104, 84),
                      color: _used ? _success : _fms.pick(c),
                      alignment: Alignment.center,
                      child: CustomPaint(
                        painter: _DashPainter(
                          _fms.onPick(c).withValues(alpha: _used ? 0 : 0.55),
                        ),
                        child: Center(
                          child: Text(
                            _used ? 'Terpakai' : 'Pakai',
                            style: TextStyle(
                              color: _used ? Colors.white : _fms.onPick(c),
                              fontSize: _fms.by(_fms.font(18), _fms.text),
                              fontWeight: _fms.heavy,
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
        ],
      ),
    );
  }
}

/// One half of the ticket: rounded outside, two bites on the torn side.
class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper({required this.radius, required this.notchOnRight});

  final double radius;
  final bool notchOnRight;

  @override
  Path getClip(Size size) {
    final Radius corner = Radius.circular(radius);
    final double x = notchOnRight ? size.width : 0;
    final Path card = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Offset.zero & size,
          topLeft: notchOnRight ? corner : Radius.zero,
          bottomLeft: notchOnRight ? corner : Radius.zero,
          topRight: notchOnRight ? Radius.zero : corner,
          bottomRight: notchOnRight ? Radius.zero : corner,
        ),
      );
    final Path bites = Path()
      ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: 13))
      ..addOval(Rect.fromCircle(center: Offset(x, size.height), radius: 13));
    return Path.combine(PathOperation.difference, card, bites);
  }

  @override
  bool shouldReclip(_TicketClipper old) => old.radius != radius;
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 3;
    for (double y = 20; y < size.height - 16; y += 12) {
      canvas.drawLine(Offset(1.5, y), Offset(1.5, y + 6), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// Countdown on flip boards, like the departure board at a station.
class FmsCountdown extends StatefulWidget {
  const FmsCountdown({
    super.key,
    required this.duration,
    this.onFinished,
    this.radius,
  });

  final Duration duration;
  final VoidCallback? onFinished;
  final double? radius;

  @override
  State<FmsCountdown> createState() => _FmsCountdownState();
}

class _FmsCountdownState extends State<FmsCountdown> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  late final DateTime _end;
  late Duration _left = widget.duration;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _end = DateTime.now().add(widget.duration);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final Duration left = _end.difference(DateTime.now());
    setState(() => _left = left.isNegative ? Duration.zero : left);
    if (left > Duration.zero) return;
    _timer.cancel();
    widget.onFinished?.call();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Widget _panel(String label, int value, ColorScheme c) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _FlipPanel(
          text: value.toString().padLeft(2, '0'),
          radius: _radius,
          fill: _left == Duration.zero
              ? c.primary
              : _fms.by(c.onSurface, c.surfaceContainerHighest),
          ink: _left == Duration.zero
              ? c.onPrimary
              : _fms.by(c.surface, c.onSurface),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: c.onSurface,
            fontSize: _fms.font(15),
            fontWeight: _fms.semi,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    // Round up, so the board starts on the full number.
    final int seconds = (_left.inMilliseconds / 1000).round();

    return Semantics(
      label: 'Sisa ${seconds ~/ 3600} jam ${seconds ~/ 60 % 60} menit',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _panel('Jam', seconds ~/ 3600, c),
            SizedBox(width: _fms.by(14, 10)),
            _panel('Menit', seconds ~/ 60 % 60, c),
            SizedBox(width: _fms.by(14, 10)),
            _panel('Detik', seconds % 60, c),
          ],
        ),
      ),
    );
  }
}

class _FlipPanel extends StatefulWidget {
  const _FlipPanel({
    required this.text,
    required this.radius,
    required this.fill,
    required this.ink,
  });

  final String text;
  final double radius;
  final Color fill;
  final Color ink;

  @override
  State<_FlipPanel> createState() => _FlipPanelState();
}

class _FlipPanelState extends State<_FlipPanel>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);

  double get _width => _fms.by(94, 64);
  double get _height => _fms.by(92, 60);

  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
    value: 1,
  );
  late String _old = widget.text;

  @override
  void didUpdateWidget(_FlipPanel old) {
    super.didUpdateWidget(old);
    if (old.text == widget.text) return;
    _old = old.text;
    _flip.forward(from: 0);
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  /// Top or bottom half of a full panel.
  Widget _half(String text, {required bool top}) {
    final Radius corner = Radius.circular(widget.radius);

    return ClipRRect(
      borderRadius: top
          ? BorderRadius.vertical(top: corner)
          : BorderRadius.vertical(bottom: corner),
      child: Align(
        alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
        heightFactor: 0.5,
        child: Container(
          width: _width,
          height: _height,
          color: widget.fill,
          alignment: Alignment.center,
          child: Text(
            text,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              color: widget.ink,
              fontSize: _fms.font(58),
              height: 1,
              fontWeight: _fms.heavy,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fold(double angle, {required bool top, required Widget child}) {
    return Transform(
      alignment: top ? Alignment.bottomCenter : Alignment.topCenter,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0024)
        ..rotateX(angle),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flip,
      builder: (BuildContext context, _) {
        final double t = _flip.value;
        final double down = Curves.easeIn.transform(math.min(1, t * 2));
        final double land = Curves.easeOutBack.transform(
          math.max(0, t * 2 - 1),
        );

        return SizedBox(
          width: _width,
          height: _height + 2,
          child: Stack(
            children: [
              Positioned(top: 0, child: _half(widget.text, top: true)),
              Positioned(
                bottom: 0,
                child: _half(t < 1 ? _old : widget.text, top: false),
              ),
              if (t < 0.5)
                Positioned(
                  top: 0,
                  child: _fold(
                    down * math.pi / 2,
                    top: true,
                    child: _half(_old, top: true),
                  ),
                )
              else if (t < 1)
                Positioned(
                  bottom: 0,
                  child: _fold(
                    (land - 1) * math.pi / 2,
                    top: false,
                    child: _half(widget.text, top: false),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Phone number, one-time code and welcome in one screen.
/// The circle climbs with every step and floods the screen at the end.
class FmsLoginScreen extends StatefulWidget {
  const FmsLoginScreen({
    super.key,
    required this.onSendCode,
    required this.onVerify,
    required this.onDone,
    this.name = 'Rani',
    this.radius,
  });

  final Future<void> Function(String phone) onSendCode;

  /// Completes with true when the code is right.
  final Future<bool> Function(String code) onVerify;
  final VoidCallback onDone;
  final String name;
  final double? radius;

  @override
  State<FmsLoginScreen> createState() => _FmsLoginScreenState();
}

class _FmsLoginScreenState extends State<FmsLoginScreen> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const Color _success = Color(0xFF16794A);
  static const Duration _time = Duration(milliseconds: 600);

  final TextEditingController _phone = TextEditingController();
  final TextEditingController _code = TextEditingController();
  int _step = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_phone.text.length < 9 || _busy) return;
    setState(() => _busy = true);
    await widget.onSendCode('+62${_phone.text}');
    if (!mounted) return;
    setState(() {
      _busy = false;
      _step = 1;
    });
  }

  Future<void> _verify(String code) async {
    setState(() => _error = null);
    if (code.length < 6 || _busy) return;
    _busy = true;
    final bool ok = await widget.onVerify(code);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) {
        _step = 2;
        FocusScope.of(context).unfocus();
      } else {
        _error = 'Kode salah. Periksa SMS terakhir.';
        _code.clear();
        HapticFeedback.heavyImpact();
      }
    });
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required ColorScheme c,
    String? prefix,
    String? error,
    bool code = false,
    ValueChanged<String>? onChanged,
  }) {
    final BorderRadius corner = BorderRadius.circular(_radius);
    final InputBorder border = _fms.outlined
        ? OutlineInputBorder(
            borderRadius: corner,
            borderSide: _fms.fieldSide(c),
          )
        : UnderlineInputBorder(
            borderRadius: corner,
            borderSide: BorderSide.none,
          );

    return TextField(
      controller: controller,
      onChanged: onChanged,
      cursorColor: c.onSurface,
      keyboardType: TextInputType.number,
      textAlign: code ? TextAlign.center : TextAlign.start,
      autofillHints: [
        if (code) AutofillHints.oneTimeCode else AutofillHints.telephoneNumber,
      ],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(code ? 6 : 12),
      ],
      style: TextStyle(
        color: c.onSurface,
        fontSize: _fms.font(code ? 26 : 18),
        letterSpacing: code ? 10 : 0,
        fontWeight: _fms.bold,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: c.onSurfaceVariant, letterSpacing: 0),
        floatingLabelStyle: TextStyle(
          color: error == null ? c.onSurfaceVariant : c.error,
          letterSpacing: 0,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixText: prefix,
        errorText: error,
        filled: true,
        fillColor: _fms.field(c),
        contentPadding: _fms.by(
          const EdgeInsets.fromLTRB(12, 8, 12, 8),
          EdgeInsets.symmetric(horizontal: _fms.fieldPad, vertical: 14),
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: _fms.fieldSide(c, active: true),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(color: c.error, width: 2),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: BorderSide(color: c.error, width: 2),
        ),
      ),
    );
  }

  Widget _panel(
    int step,
    String title,
    String text,
    List<Widget> body,
    ColorScheme c,
  ) {
    final double inset = MediaQuery.paddingOf(context).bottom;

    return AnimatedSlide(
      offset: Offset((step - _step).toDouble(), 0),
      duration: _time,
      curve: Curves.easeInOutCubic,
      child: ExcludeFocus(
        excluding: step != _step,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 364 + inset,
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(26, 30, 26, 26 + inset),
            decoration: BoxDecoration(
              color: c.surface,
              border: _fms.corporate
                  ? Border(
                      top: BorderSide(
                        color: c.outlineVariant,
                        width: _fms.line,
                      ),
                    )
                  : null,
              borderRadius: _fms.corporate
                  ? null
                  : BorderRadius.vertical(top: Radius.circular(_radius * 2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: _fms.font(28),
                    fontWeight: _fms.heavy,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  text,
                  style: TextStyle(
                    color: c.onSurfaceVariant,
                    fontSize: _fms.text,
                  ),
                ),
                const SizedBox(height: 24),
                ...body,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _welcome(ColorScheme c) {
    return AnimatedOpacity(
      opacity: _step == 2 ? 1 : 0,
      duration: _time,
      child: IgnorePointer(
        ignoring: _step != 2,
        child: SafeArea(
          minimum: const EdgeInsets.all(26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              AnimatedScale(
                scale: _step == 2 ? 1 : 0.4,
                duration: _fms.time(900),
                curve: Curves.easeOutBack,
                child: const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 120,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Halo, ${widget.name}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: _fms.font(28),
                  fontWeight: _fms.heavy,
                ),
              ),
              Text(
                'Kasir siap dipakai.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: _fms.text),
              ),
              const Spacer(),
              _button('Buka kasir', widget.onDone, Colors.white, _success),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(String label, VoidCallback? onTap, Color fill, Color ink) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        minimumSize: Size.fromHeight(_fms.buttonHeight + _fms.by(6, 0)),
        backgroundColor: fill,
        foregroundColor: ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
        ),
        textStyle: TextStyle(fontSize: _fms.text, fontWeight: _fms.bold),
      ),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final (Offset shift, double scale) = switch (_step) {
      0 => (const Offset(0, 0.27), 1.0),
      1 => (const Offset(0.5, -0.2), 0.7),
      _ => (Offset.zero, 12.0),
    };

    return Material(
      color: _fms.by(c.primary, c.surfaceContainerHighest),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 70,
            child: Center(
              child: AnimatedSlide(
                offset: shift,
                duration: _time,
                curve: Curves.easeInOutCubic,
                child: AnimatedScale(
                  scale: scale,
                  duration: _fms.time(700),
                  curve: Curves.easeInOutCubic,
                  child: AnimatedContainer(
                    duration: _fms.time(400),
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _step == 2
                          ? _success
                          : _fms.by(c.onPrimary, c.surfaceContainerHighest),
                    ),
                  ),
                ),
              ),
            ),
          ),
          _panel(0, 'Masuk ke kasir', 'Kami kirim kode 6 digit lewat SMS.', [
            _field(controller: _phone, label: 'Nomor HP', prefix: '+62 ', c: c),
            const Spacer(),
            _button(
              _busy ? 'Mengirim' : 'Kirim kode',
              _send,
              c.primary,
              c.onPrimary,
            ),
          ], c),
          _panel(1, 'Cek SMS kamu', 'Kode dikirim ke +62 ${_phone.text}', [
            _field(
              controller: _code,
              label: 'Kode 6 digit',
              code: true,
              error: _error,
              onChanged: _verify,
              c: c,
            ),
            const Spacer(),
            _button(
              'Ganti nomor',
              () => setState(() {
                _step = 0;
                _error = null;
                _code.clear();
              }),
              c.surfaceContainerHighest,
              c.onSurface,
            ),
          ], c),
          _welcome(c),
        ],
      ),
    );
  }
}

class FmsPosItem {
  const FmsPosItem(this.name, this.price);

  final String name;
  final int price;
}

/// Cashier screen. The bottom bar grows into the "Lunas" screen after paying.
class FmsPosScreen extends StatefulWidget {
  const FmsPosScreen({
    super.key,
    required this.title,
    required this.cashier,
    required this.items,
    required this.onPaid,
    this.radius,
  });

  final String title;
  final String cashier;
  final List<FmsPosItem> items;
  final void Function(int total, Map<FmsPosItem, int> cart) onPaid;
  final double? radius;

  @override
  State<FmsPosScreen> createState() => _FmsPosScreenState();
}

class _FmsPosScreenState extends State<FmsPosScreen> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const Color _success = Color(0xFF16794A);
  static const Duration _grow = Duration(milliseconds: 550);

  final Map<FmsPosItem, int> _cart = {};
  bool _paid = false;

  int get _count => _cart.values.fold(0, (int a, int b) => a + b);
  int get _total => _cart.entries.fold(
    0,
    (int sum, MapEntry<FmsPosItem, int> e) => sum + e.key.price * e.value,
  );

  /// 1250000 becomes "1.250.000".
  String _rupiah(int value) => value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (Match _) => '.',
  );

  void _add(FmsPosItem item) {
    HapticFeedback.selectionClick();
    setState(() => _cart[item] = (_cart[item] ?? 0) + 1);
  }

  void _pay() {
    HapticFeedback.mediumImpact();
    setState(() => _paid = true);
    widget.onPaid(_total, {..._cart});
  }

  void _restart() {
    setState(() {
      _cart.clear();
      _paid = false;
    });
  }

  Widget _tile(FmsPosItem item, ColorScheme c) {
    final int count = _cart[item] ?? 0;
    final bool on = count > 0;
    final Color ink = on ? _fms.by(c.onPrimary, c.onSurface) : c.onSurface;

    return AnimatedContainer(
      duration: _fms.time(200),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: on ? _fms.pick(c) : c.surface,
        borderRadius: BorderRadius.circular(_radius * 1.2),
        border: _fms.corporate
            ? Border.all(
                color: on ? c.primary : c.outlineVariant,
                width: _fms.line,
              )
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _add(item),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  style: TextStyle(
                    color: ink,
                    fontSize: _fms.text,
                    height: 1.25,
                    fontWeight: _fms.bold,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _rupiah(item.price),
                        style: TextStyle(
                          color: on ? ink : c.onSurfaceVariant,
                          fontSize: _fms.text,
                        ),
                      ),
                    ),
                    if (on)
                      TweenAnimationBuilder<double>(
                        key: ValueKey<int>(count),
                        tween: Tween<double>(begin: 0.3, end: 1),
                        duration: _fms.time(400),
                        curve: _fms.spring,
                        builder: (
                          BuildContext context,
                          double t,
                          Widget? child,
                        ) => Transform.scale(scale: t, child: child),
                        child: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _fms.by(c.onPrimary, c.primary),
                            borderRadius: BorderRadius.circular(_radius),
                          ),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              color: _fms.by(c.primary, c.onPrimary),
                              fontSize: _fms.font(17),
                              fontWeight: _fms.heavy,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 38),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ButtonStyle _style(Color fill, Color ink) => FilledButton.styleFrom(
    minimumSize: Size(96, _fms.buttonHeight + _fms.by(6, 0)),
    backgroundColor: fill,
    foregroundColor: ink,
    disabledBackgroundColor: fill.withValues(alpha: 0.4),
    disabledForegroundColor: ink,
    textStyle: TextStyle(fontSize: _fms.text, fontWeight: _fms.heavy),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius)),
  );

  Widget _bar(ColorScheme c, double inset) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 0, 16, inset),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _count == 0 ? 'Belum ada barang' : '$_count barang',
                  style: TextStyle(
                    color: _fms.by(c.surface, c.onSurfaceVariant),
                    fontSize: _fms.font(14),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  key: ValueKey<int>(_count),
                  tween: Tween<double>(begin: 1.16, end: 1),
                  duration: _fms.time(400),
                  curve: _fms.spring,
                  builder: (BuildContext context, double t, Widget? child) =>
                      Transform.scale(
                        alignment: Alignment.centerLeft,
                        scale: t,
                        child: child,
                      ),
                  child: Text(
                    'Rp ${_rupiah(_total)}',
                    style: TextStyle(
                      color: _fms.by(c.surface, c.onSurface),
                      fontSize: _fms.font(24),
                      fontWeight: _fms.heavy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: _count == 0 ? null : _pay,
            style: _style(c.primary, c.onPrimary),
            child: const Text('Bayar'),
          ),
        ],
      ),
    );
  }

  Widget _receipt() {
    return SafeArea(
      minimum: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: _fms.time(700),
            curve: _fms.spring,
            builder: (BuildContext context, double t, Widget? child) =>
                Transform.scale(scale: t, child: child),
            child: const Icon(
              Icons.check_rounded,
              size: 128,
              color: Colors.white,
            ),
          ),
          Text(
            'Lunas',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: _fms.font(40),
              fontWeight: _fms.heavy,
            ),
          ),
          Text(
            'Rp ${_rupiah(_total)}, $_count barang',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: _fms.font(17)),
          ),
          const Spacer(),
          FilledButton(
            onPressed: _restart,
            style: _style(Colors.white, _success),
            child: const Text('Transaksi baru'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double inset = MediaQuery.paddingOf(context).bottom;
    final double low = 88 + inset;

    return Material(
      color: c.surfaceContainerHighest,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) => Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SafeArea(
                  bottom: false,
                  minimum: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: _fms.font(28),
                            fontWeight: _fms.heavy,
                          ),
                        ),
                      ),
                      Text(
                        'Kasir ${widget.cashier}',
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: _fms.text,
                          fontWeight: _fms.semi,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.3,
                    padding: EdgeInsets.fromLTRB(14, 0, 14, low + 16),
                    children: [
                      for (final FmsPosItem item in widget.items)
                        _tile(item, c),
                    ],
                  ),
                ),
              ],
            ),
            // The bar itself grows into the confirmation.
            AnimatedPositioned(
              duration: _grow,
              curve: Curves.easeInOutCubic,
              left: 0,
              right: 0,
              bottom: 0,
              height: _paid ? box.maxHeight : low,
              child: AnimatedContainer(
                duration: _grow,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _paid ? _success : _fms.by(c.onSurface, c.surface),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(_paid ? 0 : _radius * _fms.by(1.8, 0)),
                  ),
                  border: _fms.corporate && !_paid
                      ? Border(
                          top: BorderSide(
                            color: c.outlineVariant,
                            width: _fms.line,
                          ),
                        )
                      : null,
                ),
                child: AnimatedSwitcher(
                  duration: _fms.time(260),
                  // Each face keeps its own height while the bar is moving.
                  child: OverflowBox(
                    key: ValueKey<bool>(_paid),
                    alignment: Alignment.bottomCenter,
                    minHeight: _paid ? box.maxHeight : low,
                    maxHeight: _paid ? box.maxHeight : low,
                    child: _paid ? _receipt() : _bar(c, inset),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Read, sign and approve a document. The signature moves onto the paper
/// and a stamp drops next to it.
class FmsApprovalScreen extends StatefulWidget {
  const FmsApprovalScreen({
    super.key,
    required this.title,
    required this.body,
    required this.signer,
    required this.onAnswer,
    this.radius,
  });

  final String title;
  final String body;
  final String signer;

  /// Receives the answer and the raw strokes of the signature.
  final void Function(bool approved, List<List<Offset>> strokes) onAnswer;
  final double? radius;

  @override
  State<FmsApprovalScreen> createState() => _FmsApprovalScreenState();
}

class _FmsApprovalScreenState extends State<FmsApprovalScreen>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const Color _success = Color(0xFF16794A);

  late final AnimationController _stamp = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  final List<List<Offset>> _strokes = [];
  bool? _approved;

  double get _length {
    double total = 0;
    for (final List<Offset> stroke in _strokes) {
      for (int i = 1; i < stroke.length; i++) {
        total += (stroke[i] - stroke[i - 1]).distance;
      }
    }
    return total;
  }

  @override
  void dispose() {
    _stamp.dispose();
    super.dispose();
  }

  void _answer(bool approved) {
    HapticFeedback.heavyImpact();
    setState(() => _approved = approved);
    _stamp.forward(from: 0);
    widget.onAnswer(approved, [
      for (final List<Offset> stroke in _strokes) [...stroke],
    ]);
  }

  void _restart() {
    setState(() {
      _approved = null;
      _strokes.clear();
    });
    _stamp.value = 0;
  }

  Widget _paper(ColorScheme c) {
    final bool yes = _approved ?? true;
    final Color ink = yes ? _success : c.error;

    return AnimatedBuilder(
      animation: _stamp,
      builder: (BuildContext context, Widget? child) {
        // The paper shakes right after the stamp lands at 70%.
        final double after = ((_stamp.value - 0.7) / 0.3).clamp(0.0, 1.0);
        final double shake = math.sin(after * math.pi * 3) * 4 * (1 - after);
        return Transform.translate(offset: Offset(-shake, shake), child: child);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(_radius * 1.3),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Menunggu persetujuanmu',
                  style: TextStyle(
                    color: c.onPrimaryContainer,
                    fontSize: _fms.font(15),
                    fontWeight: _fms.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.title,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: _fms.font(26),
                    height: 1.12,
                    fontWeight: _fms.heavy,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      widget.body,
                      style: TextStyle(
                        color: c.onSurfaceVariant,
                        fontSize: _fms.font(15),
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 170,
                  height: 62,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: c.outlineVariant,
                        width: _fms.line,
                      ),
                    ),
                  ),
                  child: _approved == true
                      ? CustomPaint(
                          painter: _InkPainter(
                            strokes: _strokes,
                            color: c.onSurface,
                            fit: true,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.signer,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: _fms.font(15),
                    fontWeight: _fms.bold,
                  ),
                ),
              ],
            ),
            Positioned(
              right: 0,
              bottom: 12,
              child: AnimatedBuilder(
                animation: _stamp,
                builder: (BuildContext context, Widget? child) {
                  final double t = Curves.easeIn.transform(
                    ((_stamp.value - 0.45) / 0.25).clamp(0.0, 1.0),
                  );
                  return Opacity(
                    opacity: t,
                    child: Transform.rotate(
                      angle: -0.19,
                      child: Transform.scale(
                        scale: 2.6 - 1.6 * t,
                        child: child,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: ink, width: 4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    yes ? 'Disetujui' : 'Ditolak',
                    style: TextStyle(
                      color: ink,
                      fontSize: _fms.font(25),
                      fontWeight: _fms.heavy,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pad(ColorScheme c) {
    return AnimatedContainer(
      duration: _fms.time(350),
      curve: Curves.easeOutCubic,
      height: _approved == null ? 180 : 0,
      padding: const EdgeInsets.only(top: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius * 1.3),
        child: ColoredBox(
          color: c.surface,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                label: 'Kotak tanda tangan',
                child: GestureDetector(
                  onPanStart: (DragStartDetails d) =>
                      setState(() => _strokes.add([d.localPosition])),
                  onPanUpdate: (DragUpdateDetails d) =>
                      setState(() => _strokes.last.add(d.localPosition)),
                  child: CustomPaint(
                    painter: _InkPainter(strokes: _strokes, color: c.onSurface),
                  ),
                ),
              ),
              if (_strokes.isEmpty)
                IgnorePointer(
                  child: Center(
                    child: Text(
                      'Tanda tangan di sini',
                      style: TextStyle(
                        color: c.onSurfaceVariant,
                        fontSize: _fms.text,
                        fontWeight: _fms.semi,
                      ),
                    ),
                  ),
                )
              else
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    tooltip: 'Hapus tanda tangan',
                    onPressed: () => setState(_strokes.clear),
                    icon: Icon(Icons.refresh_rounded, color: c.onSurface),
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
    final bool closed = _approved != null;
    final RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
    );
    TextStyle label = TextStyle(fontSize: _fms.text, fontWeight: _fms.heavy);

    return Material(
      color: _fms.by(c.primary, c.surfaceContainerHighest),
      child: SafeArea(
        minimum: const EdgeInsets.all(18),
        child: Column(
          children: [
            Expanded(child: _paper(c)),
            _pad(c),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: closed ? _restart : () => _answer(false),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size.fromHeight(
                        _fms.buttonHeight + _fms.by(8, 0),
                      ),
                      foregroundColor: _fms.by(c.onPrimary, c.onSurface),
                      backgroundColor: _fms.by(Colors.transparent, c.surface),
                      side: BorderSide(
                        color: _fms.by(c.onPrimary, c.outlineVariant),
                        width: _fms.line,
                      ),
                      shape: shape,
                      textStyle: label,
                    ),
                    child: Text(closed ? 'Ulangi' : 'Tolak'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: !closed && _length > 60
                        ? () => _answer(true)
                        : null,
                    style: FilledButton.styleFrom(
                      minimumSize: Size.fromHeight(
                        _fms.buttonHeight + _fms.by(8, 0),
                      ),
                      backgroundColor: _fms.by(c.onPrimary, c.primary),
                      foregroundColor: _fms.by(c.primary, c.onPrimary),
                      disabledBackgroundColor: _fms
                          .by(c.onPrimary, c.primary)
                          .withValues(alpha: 0.35),
                      disabledForegroundColor: _fms.by(c.primary, c.onPrimary),
                      shape: shape,
                      textStyle: label,
                    ),
                    child: const Text('Setujui'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InkPainter extends CustomPainter {
  const _InkPainter({
    required this.strokes,
    required this.color,
    this.fit = false,
  });

  final List<List<Offset>> strokes;
  final Color color;

  /// Scales the strokes down until they fit the canvas.
  final bool fit;

  @override
  void paint(Canvas canvas, Size size) {
    final List<Offset> all = [for (final List<Offset> s in strokes) ...s];
    if (all.isEmpty) return;
    if (fit) {
      Rect box = Rect.fromCircle(center: all.first, radius: 1);
      for (final Offset p in all) {
        box = box.expandToInclude(Rect.fromCircle(center: p, radius: 4));
      }
      final double scale = math.min(
        1,
        math.min(size.width / box.width, size.height / box.height),
      );
      canvas
        ..translate(0, size.height - box.height * scale)
        ..scale(scale)
        ..translate(-box.left, -box.top);
    }
    final Paint paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round;
    for (final List<Offset> stroke in strokes) {
      double width = 3.4;
      for (int i = 1; i < stroke.length; i++) {
        final double moved = (stroke[i] - stroke[i - 1]).distance;
        // Fast strokes get thinner, like a real pen.
        width += (math.max(1.6, 4.6 - moved * 0.22) - width) * 0.35;
        canvas.drawLine(stroke[i - 1], stroke[i], paint..strokeWidth = width);
      }
    }
  }

  @override
  bool shouldRepaint(_InkPainter old) => true;
}
