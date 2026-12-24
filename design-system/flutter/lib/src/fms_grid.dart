import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Kotak sama besar yang jumlah kolomnya menyesuaikan lebar.
///
/// Isinya meluncur ke tempat baru saat jumlah kolomnya berubah. Beri `key`
/// pada anaknya kalau urutannya bisa berubah.
class FmsGrid extends StatefulWidget {
  const FmsGrid({
    super.key,
    required this.children,
    this.min = 84,
    this.ratio = 1,
    this.gap,
  });

  final List<Widget> children;

  /// Lebar terkecil satu kotak.
  final double min;

  /// Lebar dibanding tinggi.
  final double ratio;
  final double? gap;

  @override
  State<FmsGrid> createState() => _FmsGridState();
}

class _FmsGridState extends State<FmsGrid> {
  int _columns = 0;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final double gap = widget.gap ?? fms.gap;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final int count = widget.children.length;
        final int columns = ((box.maxWidth + gap) / (widget.min + gap))
            .floor()
            .clamp(1, 99);
        final double w = (box.maxWidth - gap * (columns - 1)) / columns;
        final double h = w / widget.ratio;
        final int rows = (count / columns).ceil();
        // While only the width changes, the tiles simply follow it.
        final bool glide =
            _columns != 0 && (_columns != columns || _count != count);
        _columns = columns;
        _count = count;
        return SizedBox(
          height: rows == 0 ? 0 : rows * (h + gap) - gap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (int i = 0; i < count; i++)
                AnimatedPositioned(
                  key: widget.children[i].key ?? ValueKey<int>(i),
                  duration: glide ? fms.time(480) : Duration.zero,
                  curve: fms.spring,
                  left: (i % columns) * (w + gap),
                  top: (i ~/ columns) * (h + gap),
                  width: w,
                  height: h,
                  child: widget.children[i],
                ),
            ],
          ),
        );
      },
    );
  }
}
