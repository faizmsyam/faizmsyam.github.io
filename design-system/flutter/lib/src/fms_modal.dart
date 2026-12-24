import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Jendela isian di atas halaman. Selesai dengan true hanya kalau disimpan.
Future<bool> showFmsModal(
  BuildContext context, {
  required String title,
  required Widget child,
  String? saveLabel,
  String? cancelLabel,
  bool Function()? changed,
  bool Function()? onSave,
  double width = 480,
}) async {
  final FmsTokens fms = FmsTokens.of(context);
  final bool? saved = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: fms.say('Tutup', 'Close'),
    barrierColor: Colors.black.withValues(alpha: fms.by(0.5, 0.4)),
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
          return Opacity(
            opacity: (a.value * 3).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, (1 - t) * (fms.lively ? 44 : 10)),
              child: child,
            ),
          );
        },
    pageBuilder:
        (
          BuildContext context,
          Animation<double> enter,
          Animation<double> exit,
        ) => _FmsModalCard(
          title: title,
          saveLabel: saveLabel,
          cancelLabel: cancelLabel,
          changed: changed,
          onSave: onSave,
          width: width,
          child: child,
        ),
  );
  return saved ?? false;
}

class _FmsModalCard extends StatefulWidget {
  const _FmsModalCard({
    required this.title,
    required this.child,
    required this.saveLabel,
    required this.cancelLabel,
    required this.changed,
    required this.onSave,
    required this.width,
  });

  final String title;
  final Widget child;
  final String? saveLabel;
  final String? cancelLabel;
  final bool Function()? changed;
  final bool Function()? onSave;
  final double width;

  @override
  State<_FmsModalCard> createState() => _FmsModalCardState();
}

class _FmsModalCardState extends State<_FmsModalCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  bool _asking = false;
  bool _above = false;
  bool _below = false;

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  /// Lines show where content is hidden above or below.
  bool _edges(ScrollMetrics at) {
    final bool above = at.extentBefore > 1;
    final bool below = at.extentAfter > 1;
    if (above != _above || below != _below) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _above = above;
            _below = below;
          });
        }
      });
    }
    return false;
  }

  void _leave() {
    if (_asking) return;
    if (!(widget.changed?.call() ?? false)) {
      return Navigator.of(context).pop(false);
    }
    setState(() => _asking = true);
    if (FmsTokens.of(context).lively) _shake.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final MediaQueryData view = MediaQuery.of(context);
    final bool phone = view.size.width < 520;
    final double side = fms.boxPad + 4;
    final BorderSide line = BorderSide(color: c.outlineVariant);
    final BorderRadius corner = phone
        ? BorderRadius.vertical(top: Radius.circular(fms.boxRadius))
        : BorderRadius.circular(fms.boxRadius);

    Widget button(
      String label,
      VoidCallback onPressed, {
      Color? fill,
      Color? ink,
    }) => FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: Size(64, fms.buttonHeight),
        padding: EdgeInsets.symmetric(horizontal: fms.buttonPad - 2),
        backgroundColor: fill ?? Colors.transparent,
        foregroundColor: ink ?? c.onSurface,
        textStyle: TextStyle(fontSize: fms.text, fontWeight: fms.bold),
        side: fill == null
            ? BorderSide(color: c.outlineVariant, width: fms.line)
            : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fms.buttonRadius),
        ),
      ),
      child: Text(label),
    );

    final Widget actions = _asking
        ? Row(
            key: const ValueKey<bool>(true),
            spacing: fms.gap,
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    fms.say('Buang perubahan?', 'Discard your changes?'),
                    style: TextStyle(
                      color: c.onSurface,
                      fontSize: fms.text,
                      fontWeight: fms.bold,
                    ),
                  ),
                ),
              ),
              button(
                fms.say('Lanjut', 'Keep editing'),
                () => setState(() => _asking = false),
              ),
              button(
                fms.say('Buang', 'Discard'),
                () => Navigator.of(context).pop(false),
                fill: c.error,
                ink: c.onError,
              ),
            ],
          )
        : Row(
            key: const ValueKey<bool>(false),
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: fms.gap,
            children: [
              button(widget.cancelLabel ?? fms.say('Batal', 'Cancel'), _leave),
              button(
                widget.saveLabel ?? fms.say('Simpan', 'Save'),
                () {
                  if (widget.onSave?.call() ?? true) {
                    Navigator.of(context).pop(true);
                  }
                },
                fill: c.primary,
                ink: c.onPrimary,
              ),
            ],
          );

    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (bool done, bool? _) {
        if (!done) _leave();
      },
      child: SafeArea(
        bottom: !phone,
        child: Padding(
          padding: EdgeInsets.only(bottom: view.viewInsets.bottom),
          child: Align(
            alignment: phone ? Alignment.bottomCenter : Alignment.center,
            child: AnimatedBuilder(
              animation: _shake,
              builder: (BuildContext context, Widget? card) =>
                  Transform.translate(
                    offset: Offset(
                      math.sin(_shake.value * math.pi * 4) *
                          7 *
                          (1 - _shake.value),
                      0,
                    ),
                    child: card,
                  ),
              child: Container(
                width: phone ? double.infinity : widget.width,
                margin: phone ? EdgeInsets.zero : const EdgeInsets.all(16),
                constraints: const BoxConstraints(maxHeight: 720),
                decoration: BoxDecoration(
                  borderRadius: corner,
                  boxShadow: fms.lift(),
                ),
                child: Material(
                  color: c.surface,
                  borderRadius: corner,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.fromLTRB(side, 10, 10, 10),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: _above || fms.corporate
                                ? line
                                : BorderSide.none,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  widget.title,
                                  style: TextStyle(
                                    color: c.onSurface,
                                    fontSize: fms.font(22),
                                    height: 1.25,
                                    fontWeight: fms.by(fms.heavy, fms.semi),
                                  ),
                                ),
                              ),
                            ),
                            FmsIconTap(
                              Icons.close_rounded,
                              label: fms.say('Tutup', 'Close'),
                              onTap: _leave,
                              color: c.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: NotificationListener<ScrollMetricsNotification>(
                          onNotification: (ScrollMetricsNotification n) =>
                              _edges(n.metrics),
                          child: NotificationListener<ScrollNotification>(
                            onNotification: (ScrollNotification n) =>
                                _edges(n.metrics),
                            child: SingleChildScrollView(
                              padding: EdgeInsets.fromLTRB(side, 10, side, 18),
                              child: SizedBox(
                                width: double.infinity,
                                child: widget.child,
                              ),
                            ),
                          ),
                        ),
                      ),
                      AnimatedContainer(
                        duration: fms.time(260),
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(
                          side,
                          12,
                          side,
                          12 + (phone ? view.padding.bottom : 0),
                        ),
                        decoration: BoxDecoration(
                          color: _asking
                              ? FmsTone.bad.fill(c)
                              : fms.by(c.surface, c.surfaceContainerHighest),
                          border: Border(
                            top: _below || fms.corporate
                                ? line
                                : BorderSide.none,
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: fms.time(260),
                          transitionBuilder:
                              (Widget child, Animation<double> a) =>
                                  FadeTransition(
                                    opacity: a,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.4),
                                        end: Offset.zero,
                                      ).animate(a),
                                      child: child,
                                    ),
                                  ),
                          child: actions,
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
