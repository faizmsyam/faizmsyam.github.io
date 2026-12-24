import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu menu di [FmsShell].
@immutable
class FmsShellItem {
  const FmsShellItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// Kerangka aplikasi: kepala, menu, dan isi.
///
/// Mulai 560 px menunya di samping dan bisa dilipat. Di bawah itu pindah ke
/// bawah layar.
class FmsShell extends StatefulWidget {
  const FmsShell({
    super.key,
    required this.title,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.body,
    this.actions = const [],
    this.side = 216,
  });

  final String title;
  final List<FmsShellItem> items;
  final int selected;
  final ValueChanged<int> onSelect;
  final Widget body;

  /// Tombol di kanan kepala.
  final List<Widget> actions;

  /// Lebar menu samping.
  final double side;

  @override
  State<FmsShell> createState() => _FmsShellState();
}

class _FmsShellState extends State<FmsShell> {
  bool _folded = false;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color pick = fms.by(c.primary, c.primaryContainer);
    final Color onPick = fms.by(c.onPrimary, c.onPrimaryContainer);
    final Widget body = DefaultTextStyle.merge(
      style: TextStyle(color: c.onSurface, fontSize: fms.text),
      child: widget.body,
    );
    final Widget title = Text(
      widget.title,
      maxLines: 1,
      overflow: TextOverflow.fade,
      softWrap: false,
      style: TextStyle(
        color: c.onSurface,
        fontSize: fms.by(fms.text + 3, fms.text + 1),
        fontWeight: fms.heavy,
      ),
    );

    /// The patch of color behind the chosen item, gliding between them.
    Widget patch(double at, double size, {required bool down}) =>
        AnimatedPositioned(
          duration: fms.time(460),
          curve: fms.spring,
          left: down ? 0 : at,
          top: down ? at : 0,
          width: down ? null : size,
          height: down ? size : null,
          right: down ? 0 : null,
          bottom: down ? null : 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: pick,
              borderRadius: BorderRadius.circular(fms.radius),
            ),
          ),
        );

    Widget tap(int i, Widget child) => Semantics(
      selected: i == widget.selected,
      button: true,
      label: widget.items[i].label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => widget.onSelect(i),
          borderRadius: BorderRadius.circular(fms.radius),
          child: ExcludeSemantics(child: child),
        ),
      ),
    );

    Color ink(int i) => i == widget.selected ? onPick : c.onSurfaceVariant;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        if (box.maxWidth < 560) {
          return ColoredBox(
            color: fms.by(c.surfaceContainerHighest, c.surface),
            child: Column(
              children: [
                SizedBox(
                  height: fms.by(56, 50),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(child: title),
                        ...widget.actions,
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: c.surface,
                      border: fms.corporate
                          ? Border(top: BorderSide(color: c.outlineVariant))
                          : null,
                      borderRadius: fms.corporate
                          ? null
                          : BorderRadius.vertical(
                              top: Radius.circular(fms.boxRadius),
                            ),
                    ),
                    child: body,
                  ),
                ),
                Container(
                  color: c.surface,
                  child: SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: c.outlineVariant),
                        ),
                      ),
                      child: LayoutBuilder(
                        builder: (BuildContext context, BoxConstraints bar) {
                          final double each =
                              bar.maxWidth / widget.items.length;
                          return Stack(
                            children: [
                              patch(each * widget.selected, each, down: false),
                              Row(
                                children: [
                                  for (int i = 0; i < widget.items.length; i++)
                                    Expanded(
                                      child: tap(
                                        i,
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 6,
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            spacing: 2,
                                            children: [
                                              Icon(
                                                widget.items[i].icon,
                                                color: ink(i),
                                                size: fms.by(24, 21),
                                              ),
                                              Text(
                                                widget.items[i].label,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: ink(i),
                                                  fontSize: 12,
                                                  fontWeight: fms.semi,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final double row = fms.buttonHeight + fms.by(0, -4);
        final double gap = fms.by(4, 2);
        final double edge = fms.by(12, 8);
        return ColoredBox(
          color: c.surfaceContainerHighest,
          child: Row(
            children: [
              AnimatedContainer(
                duration: fms.time(320),
                curve: Curves.easeOutCubic,
                width: _folded ? row + edge * 2 : widget.side,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: fms.by(60, 50),
                      child: Row(
                        children: [
                          SizedBox(width: _folded ? edge : 20),
                          if (!_folded) Expanded(child: title),
                          FmsIconTap(
                            Icons.menu_rounded,
                            label: _folded
                                ? fms.say('Buka menu', 'Open menu')
                                : fms.say('Lipat menu', 'Fold menu'),
                            size: row,
                            color: c.onSurface,
                            onTap: () => setState(() => _folded = !_folded),
                          ),
                          if (!_folded) SizedBox(width: edge),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: edge),
                      child: Stack(
                        children: [
                          patch(widget.selected * (row + gap), row, down: true),
                          Column(
                            spacing: gap,
                            children: [
                              for (int i = 0; i < widget.items.length; i++)
                                Tooltip(
                                  message: _folded ? widget.items[i].label : '',
                                  excludeFromSemantics: true,
                                  child: tap(
                                    i,
                                    SizedBox(
                                      height: row,
                                      child: ClipRect(
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: row,
                                              child: Icon(
                                                widget.items[i].icon,
                                                color: ink(i),
                                                size: fms.by(23, 20),
                                              ),
                                            ),
                                            if (!_folded)
                                              Expanded(
                                                child: Text(
                                                  widget.items[i].label,
                                                  maxLines: 1,
                                                  softWrap: false,
                                                  overflow: TextOverflow.fade,
                                                  style: TextStyle(
                                                    color: ink(i),
                                                    fontSize: fms.by(
                                                      fms.text,
                                                      fms.text - 1,
                                                    ),
                                                    fontWeight:
                                                        i == widget.selected
                                                        ? fms.semi
                                                        : fms.by(
                                                            fms.semi,
                                                            FontWeight.w400,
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
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  height: double.infinity,
                  margin: fms.corporate
                      ? null
                      : const EdgeInsets.fromLTRB(0, 10, 10, 10),
                  padding: EdgeInsets.all(fms.by(26, 22)),
                  decoration: BoxDecoration(
                    color: c.surface,
                    border: fms.corporate
                        ? Border(left: BorderSide(color: c.outlineVariant))
                        : null,
                    borderRadius: fms.corporate
                        ? null
                        : BorderRadius.circular(fms.boxRadius),
                  ),
                  child: widget.actions.isEmpty
                      ? body
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: widget.actions,
                            ),
                            Expanded(child: body),
                          ],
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
