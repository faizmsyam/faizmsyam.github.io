import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu pasangan nama dan nilai di [FmsDescription].
@immutable
class FmsDetail {
  const FmsDetail(
    this.label,
    this.value, {
    this.copy = false,
    this.wide = false,
  });

  final String label;
  final String value;

  /// Menambah tombol salin.
  final bool copy;

  /// Selebar daftarnya, untuk nilai yang panjang.
  final bool wide;
}

/// Pasangan nama dan nilai untuk halaman rincian.
class FmsDescription extends StatelessWidget {
  const FmsDescription({
    super.key,
    required this.items,
    this.minColumnWidth = 180,
  });

  final List<FmsDetail> items;
  final double minColumnWidth;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    const double gap = 26;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final int columns = ((box.maxWidth + gap) / (minColumnWidth + gap))
            .floor()
            .clamp(1, 4);
        final double width = (box.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          children: [
            for (final FmsDetail item in items)
              Container(
                width: item.wide ? box.maxWidth : width - 0.01,
                padding: EdgeInsets.symmetric(vertical: fms.by(12, 9)),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: c.outlineVariant, width: fms.line),
                  ),
                ),
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: fms.text - 2,
                        ),
                      ),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.value,
                              style: TextStyle(
                                color: c.onSurface,
                                fontSize: fms.text,
                                height: 1.4,
                                fontWeight: fms.by(fms.bold, FontWeight.w400),
                              ),
                            ),
                          ),
                          if (item.copy) _CopyButton(item),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CopyButton extends StatefulWidget {
  const _CopyButton(this.item);

  final FmsDetail item;

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  bool _done = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.item.value));
    if (!mounted) return;
    setState(() => _done = true);
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (mounted) setState(() => _done = false);
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return AnimatedSwitcher(
      duration: fms.time(260),
      transitionBuilder: (Widget child, Animation<double> a) =>
          ScaleTransition(scale: a, child: child),
      child: FmsIconTap(
        _done ? Icons.check_rounded : Icons.copy_rounded,
        key: ValueKey<bool>(_done),
        size: 30,
        iconSize: fms.by(18, 16),
        color: _done ? FmsTone.ok.of(c) : null,
        label: _done
            ? fms.say('Tersalin', 'Copied')
            : '${fms.say('Salin', 'Copy')} ${widget.item.label}',
        onTap: _copy,
      ),
    );
  }
}
