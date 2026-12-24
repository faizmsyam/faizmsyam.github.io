import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu jenis data yang bisa diizinkan atau ditolak.
@immutable
class FmsConsentOption {
  const FmsConsentOption(
    this.id,
    this.label,
    this.note, {
    this.required = false,
  });

  final String id;
  final String label;
  final String note;

  /// Selalu aktif dan tidak bisa dimatikan.
  final bool required;
}

/// Izin untuk data yang tidak wajib. Menolak sama mudahnya dengan mengizinkan.
class FmsConsent extends StatefulWidget {
  const FmsConsent({
    super.key,
    required this.title,
    required this.message,
    required this.options,
    required this.onDone,
  });

  final String title;
  final String message;
  final List<FmsConsentOption> options;

  /// Jawaban per [FmsConsentOption.id]. Simpan supaya tidak ditanya lagi.
  final ValueChanged<Map<String, bool>> onDone;

  @override
  State<FmsConsent> createState() => _FmsConsentState();
}

class _FmsConsentState extends State<FmsConsent> {
  late final Map<String, bool> _answer = {
    for (final FmsConsentOption o in widget.options) o.id: o.required,
  };
  bool _choosing = false;

  void _all(bool value) => widget.onDone({
    for (final FmsConsentOption o in widget.options) o.id: o.required || value,
  });

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;

    Widget button(
      String label,
      VoidCallback onPressed, {
      bool main = false,
      bool plain = false,
    }) => FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: Size(0, fms.buttonHeight - (plain ? 8 : 0)),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        backgroundColor: plain
            ? Colors.transparent
            : main
            ? c.primary
            : fms.by(c.onSurface, c.surface),
        foregroundColor: plain
            ? c.onPrimaryContainer
            : main
            ? c.onPrimary
            : fms.by(c.surface, c.onSurface),
        side: !plain && !main && fms.corporate
            ? BorderSide(color: fms.edge(c))
            : null,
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

    final List<FmsConsentOption> free = [
      for (final FmsConsentOption o in widget.options)
        if (!o.required) o,
    ];
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: EdgeInsets.all(fms.boxPad + fms.by(2, 0)),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(fms.boxRadius),
        border: Border.all(color: c.outlineVariant, width: fms.line),
        boxShadow: fms.lift(),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          widget.title,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: fms.by(fms.text + 4, fms.text + 1),
                            height: 1.3,
                            fontWeight: fms.by(fms.heavy, fms.semi),
                          ),
                        ),
                      ),
                      Text(
                        widget.message,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: fms.text - 1,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!fms.corporate)
                  ExcludeSemantics(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        end: _choosing
                            ? free
                                  .where(
                                    (FmsConsentOption o) => !_answer[o.id]!,
                                  )
                                  .length
                                  .toDouble()
                            : 0,
                      ),
                      duration: fms.time(320),
                      builder:
                          (BuildContext context, double bites, Widget? _) =>
                              CustomPaint(
                                size: const Size.square(72),
                                painter: _CookiePainter(
                                  bites: bites,
                                  fill: c.primary,
                                  chips: c.onPrimary,
                                ),
                              ),
                    ),
                  ),
              ],
            ),
            AnimatedSize(
              duration: fms.time(280),
              alignment: Alignment.topCenter,
              child: !_choosing
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Column(
                        children: [
                          for (final FmsConsentOption o in widget.options)
                            MergeSemantics(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(color: c.outlineVariant),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            o.label,
                                            style: TextStyle(
                                              color: c.onSurface,
                                              fontSize: fms.by(
                                                fms.text,
                                                fms.text - 1,
                                              ),
                                              fontWeight: fms.by(
                                                fms.bold,
                                                fms.semi,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            o.note,
                                            style: TextStyle(
                                              color: c.onSurfaceVariant,
                                              fontSize: fms.by(
                                                fms.text - 1,
                                                fms.text - 2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Switch(
                                      value: _answer[o.id]!,
                                      onChanged: o.required
                                          ? null
                                          : (bool on) => setState(
                                              () => _answer[o.id] = on,
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            Row(
              spacing: fms.gap,
              children: [
                Expanded(
                  child: button(
                    fms.say('Izinkan semua', 'Allow all'),
                    () => _all(true),
                  ),
                ),
                Expanded(
                  child: button(
                    fms.say('Tolak semua', 'Reject all'),
                    () => _all(false),
                  ),
                ),
              ],
            ),
            SizedBox(height: fms.gap),
            if (_choosing)
              button(
                fms.say('Simpan pilihan', 'Save my choice'),
                () => widget.onDone(Map<String, bool>.of(_answer)),
                main: true,
              )
            else
              button(
                fms.say('Atur sendiri', 'Choose'),
                () => setState(() => _choosing = true),
                plain: true,
              ),
          ],
        ),
      ),
    );
  }
}

/// Kue dengan satu gigitan untuk setiap jenis yang dimatikan.
class _CookiePainter extends CustomPainter {
  const _CookiePainter({
    required this.bites,
    required this.fill,
    required this.chips,
  });

  final double bites;
  final Color fill;
  final Color chips;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 80;
    canvas.scale(s);
    Path cookie = Path()
      ..addOval(Rect.fromCircle(center: const Offset(40, 40), radius: 36));
    const List<List<(Offset, double)>> marks = [
      [(Offset(73, 22), 15), (Offset(60, 8), 10)],
      [(Offset(76, 54), 14), (Offset(64, 69), 11)],
      [(Offset(5, 30), 13), (Offset(8, 50), 9)],
    ];
    for (int i = 0; i < marks.length; i++) {
      final double t = (bites - i).clamp(0, 1);
      if (t == 0) continue;
      for (final (Offset at, double radius) in marks[i]) {
        cookie = Path.combine(
          PathOperation.difference,
          cookie,
          Path()..addOval(Rect.fromCircle(center: at, radius: radius * t)),
        );
      }
    }
    canvas.drawPath(cookie, Paint()..color = fill);
    canvas.clipPath(cookie);
    final Paint chip = Paint()..color = chips;
    for (final Offset at in const [
      Offset(30, 28),
      Offset(46, 42),
      Offset(28, 50),
      Offset(50, 24),
      Offset(44, 60),
    ]) {
      canvas.drawCircle(at, 3.6, chip);
    }
  }

  @override
  bool shouldRepaint(_CookiePainter old) =>
      old.bites != bites || old.fill != fill;
}
