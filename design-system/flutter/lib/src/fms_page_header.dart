import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu aksi di [FmsPageHeader].
@immutable
class FmsHeaderAction {
  const FmsHeaderAction(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;
}

/// Judul, status, dan aksi satu halaman.
///
/// Aksi yang tidak muat pindah sendiri ke menu titik tiga.
class FmsPageHeader extends StatefulWidget {
  const FmsPageHeader({
    super.key,
    required this.title,
    this.note,
    this.tag,
    this.tone = FmsTone.ok,
    this.back,
    this.onBack,
    this.actions = const [],
    this.main,
  });

  final String title;
  final String? note;

  /// Status di samping judul.
  final String? tag;
  final FmsTone tone;

  /// Teks tautan kembali, misalnya "Semua pesanan".
  final String? back;
  final VoidCallback? onBack;
  final List<FmsHeaderAction> actions;

  /// Aksi utama. Tidak pernah masuk menu.
  final FmsHeaderAction? main;

  @override
  State<FmsPageHeader> createState() => _FmsPageHeaderState();
}

class _FmsPageHeaderState extends State<FmsPageHeader> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextStyle label = TextStyle(
      fontSize: fms.by(fms.text, fms.text - 1),
      fontWeight: fms.bold,
    );
    final double pad = fms.buttonPad - 4;

    Widget button(FmsHeaderAction action, {bool main = false}) => FilledButton(
      onPressed: action.onTap,
      style: FilledButton.styleFrom(
        minimumSize: Size(0, fms.buttonHeight),
        padding: EdgeInsets.symmetric(horizontal: pad),
        textStyle: label,
        backgroundColor: main
            ? c.primary
            : fms.by(c.surfaceContainerHighest, c.surface),
        foregroundColor: main ? c.onPrimary : c.onSurface,
        side: main || !fms.corporate
            ? null
            : BorderSide(color: c.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fms.buttonRadius),
        ),
      ),
      child: Text(action.label, softWrap: false),
    );

    double wide(FmsHeaderAction action) {
      final TextPainter text = TextPainter(
        text: TextSpan(
          text: action.label,
          style: DefaultTextStyle.of(context).style.merge(label),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final double width = text.width + pad * 2;
      text.dispose();
      return width;
    }

    final Widget title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        if (widget.back != null)
          InkWell(
            onTap: widget.onBack,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.chevron_left_rounded,
                    color: c.onPrimaryContainer,
                    size: 24,
                  ),
                  Text(
                    widget.back!,
                    style: TextStyle(
                      color: c.onPrimaryContainer,
                      fontSize: fms.by(fms.text, fms.text - 1),
                      fontWeight: fms.by(fms.semi, FontWeight.w400),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(
                widget.title,
                style: TextStyle(
                  color: c.onSurface,
                  fontSize: fms.by(fms.text * 1.65, fms.text + 7),
                  height: 1.2,
                  letterSpacing: -0.3,
                  fontWeight: fms.heavy,
                ),
              ),
            ),
            if (widget.tag != null)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: fms.by(11, 8),
                  vertical: fms.by(3, 1),
                ),
                decoration: BoxDecoration(
                  color: widget.tone.fill(c),
                  borderRadius: BorderRadius.circular(fms.smallRadius),
                ),
                child: Text(
                  widget.tag!,
                  style: TextStyle(
                    color: widget.tone.of(c),
                    fontSize: fms.text - 2,
                    fontWeight: fms.bold,
                  ),
                ),
              ),
          ],
        ),
        if (widget.note != null)
          Text(
            widget.note!,
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: fms.by(fms.text, fms.text - 1),
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final bool side = box.maxWidth >= 560;

        Widget bar(double room) {
          final double gap = fms.gap;
          final double main = widget.main == null
              ? 0
              : wide(widget.main!) + gap;
          double used = -gap;
          int shown = 0;
          for (final FmsHeaderAction action in widget.actions) {
            used += wide(action) + gap;
            shown++;
          }
          if (used + main > room) {
            while (shown > 0 && used + main + fms.buttonHeight + gap > room) {
              shown--;
              used -= wide(widget.actions[shown]) + gap;
            }
          }
          final List<FmsHeaderAction> rest = widget.actions.sublist(shown);
          return Row(
            mainAxisAlignment: side
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            spacing: gap,
            children: [
              for (final FmsHeaderAction action in widget.actions.take(shown))
                button(action),
              if (rest.isNotEmpty)
                FmsPopover(
                  open: _open,
                  onClose: () => setState(() => _open = false),
                  width: 210,
                  panel: (BuildContext context) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final FmsHeaderAction action in rest)
                        FmsRow(
                          onTap: () {
                            setState(() => _open = false);
                            action.onTap();
                          },
                          child: Text(action.label),
                        ),
                    ],
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fms.by(c.surfaceContainerHighest, c.surface),
                      borderRadius: BorderRadius.circular(fms.buttonRadius),
                      border: fms.corporate
                          ? Border.all(color: c.outlineVariant)
                          : null,
                    ),
                    child: FmsIconTap(
                      Icons.more_horiz_rounded,
                      label: fms.say('Aksi lainnya', 'More actions'),
                      size: fms.buttonHeight,
                      color: c.onSurface,
                      onTap: () => setState(() => _open = !_open),
                    ),
                  ),
                ),
              if (widget.main != null)
                side
                    ? button(widget.main!, main: true)
                    : Expanded(child: button(widget.main!, main: true)),
            ],
          );
        }

        if (widget.actions.isEmpty && widget.main == null) return title;
        if (!side) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [title, bar(box.maxWidth)],
          );
        }
        return Row(
          spacing: 20,
          children: [
            Expanded(flex: 2, child: title),
            Expanded(
              flex: 3,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints box) =>
                    bar(box.maxWidth),
              ),
            ),
          ],
        );
      },
    );
  }
}
