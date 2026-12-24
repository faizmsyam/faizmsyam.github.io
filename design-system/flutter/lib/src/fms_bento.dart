import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

enum FmsBentoTone { plain, brand, ink }

/// Satu kotak di [FmsBento].
@immutable
class FmsBentoTile {
  const FmsBentoTile({
    required this.title,
    required this.value,
    this.note,
    this.child,
    this.wide = false,
    this.tall = false,
    this.tone = FmsBentoTone.plain,
  });

  final String title;
  final String value;

  /// Penjelasan yang muncul kalau tempatnya cukup.
  final String? note;

  /// Isi tambahan saat kotaknya besar, misalnya grafik.
  final Widget? child;

  /// Selebar dua kolom.
  final bool wide;

  /// Setinggi dua baris.
  final bool tall;
  final FmsBentoTone tone;
}

/// Kotak berbeda ukuran yang tersusun rapat. Ketuk satu untuk membesarkannya.
class FmsBento extends StatefulWidget {
  const FmsBento({
    super.key,
    required this.tiles,
    this.row = 128,
    this.selected,
    this.onSelected,
  });

  final List<FmsBentoTile> tiles;

  /// Tinggi satu baris.
  final double row;

  /// Kotak yang besar saat mulai.
  final int? selected;
  final ValueChanged<int?>? onSelected;

  @override
  State<FmsBento> createState() => _FmsBentoState();
}

class _FmsBentoState extends State<FmsBento> {
  late int? _big = widget.selected;

  /// First free spot for every tile, row by row. The big one goes first, so the
  /// small ones always close up behind it.
  (List<Rect>, int) _pack(int columns) {
    final Set<(int, int)> taken = {};
    final List<Rect> spots = List<Rect>.filled(widget.tiles.length, Rect.zero);
    int rows = 0;
    for (final int i in [
      if (_big != null) _big!,
      for (int i = 0; i < widget.tiles.length; i++)
        if (i != _big) i,
    ]) {
      final FmsBentoTile tile = widget.tiles[i];
      final int w = i == _big || tile.wide ? 2 : 1;
      final int h = i == _big || tile.tall ? 2 : 1;
      bool free(int x, int y) {
        for (int dy = 0; dy < h; dy++) {
          for (int dx = 0; dx < w; dx++) {
            if (x + dx >= columns || taken.contains((x + dx, y + dy))) {
              return false;
            }
          }
        }
        return true;
      }

      int at = 0;
      while (!free(at % columns, at ~/ columns)) {
        at++;
      }
      final int x = at % columns;
      final int y = at ~/ columns;
      for (int dy = 0; dy < h; dy++) {
        for (int dx = 0; dx < w; dx++) {
          taken.add((x + dx, y + dy));
        }
      }
      if (y + h > rows) rows = y + h;
      spots[i] = Rect.fromLTWH(
        x.toDouble(),
        y.toDouble(),
        w.toDouble(),
        h.toDouble(),
      );
    }
    return (spots, rows);
  }

  void _toggle(int i) {
    setState(() => _big = _big == i ? null : i);
    widget.onSelected?.call(_big);
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final double gap = fms.gap;
    final double row = widget.row * fms.by(1, 0.88);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final int columns = box.maxWidth >= 620 ? 4 : 2;
        final double cell = (box.maxWidth - gap * (columns - 1)) / columns;
        final (List<Rect> spots, int rows) = _pack(columns);
        return AnimatedContainer(
          duration: fms.time(520),
          curve: Curves.easeOutCubic,
          height: rows * (row + gap) - gap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (int i = 0; i < widget.tiles.length; i++)
                AnimatedPositioned(
                  key: ValueKey<int>(i),
                  duration: fms.time(520),
                  curve: fms.by(
                    const Cubic(0.34, 1.3, 0.5, 1),
                    Curves.easeOutCubic,
                  ),
                  left: spots[i].left * (cell + gap),
                  top: spots[i].top * (row + gap),
                  width: spots[i].width * (cell + gap) - gap,
                  height: spots[i].height * (row + gap) - gap,
                  child: _tile(context, i),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _tile(BuildContext context, int i) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsBentoTile tile = widget.tiles[i];
    final bool big = i == _big;
    final bool loud = tile.tone != FmsBentoTone.plain && !fms.corporate;
    final Color fill = switch (tile.tone) {
      FmsBentoTone.brand when !fms.corporate => c.primary,
      FmsBentoTone.ink when !fms.corporate => c.onSurface,
      FmsBentoTone.ink => c.surfaceContainerHighest,
      _ => fms.by(c.surfaceContainerHighest, c.surface),
    };
    final Color front = !loud
        ? c.onSurface
        : tile.tone == FmsBentoTone.brand
        ? c.onPrimary
        : c.surface;
    final Color soft = loud ? front : c.onSurfaceVariant;
    return Semantics(
      button: true,
      expanded: big,
      hint: big
          ? fms.say('Kecilkan', 'Shrink')
          : fms.say('Perbesar', 'Enlarge'),
      child: Material(
        color: fill,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fms.boxRadius),
          side: fms.corporate
              ? BorderSide(color: c.outlineVariant)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: () => _toggle(i),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) => Padding(
              padding: EdgeInsets.all(fms.boxPad - 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tile.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: soft,
                            fontSize: fms.by(fms.text - 1, fms.text - 2),
                            fontWeight: fms.by(fms.semi, FontWeight.w400),
                          ),
                        ),
                      ),
                      Icon(
                        big
                            ? Icons.close_fullscreen_rounded
                            : Icons.open_in_full_rounded,
                        size: fms.by(18, 15),
                        color: soft,
                      ),
                    ],
                  ),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        tile.value,
                        maxLines: 1,
                        style: TextStyle(
                          color: front,
                          fontSize: fms.by(
                            (box.maxWidth * 0.11).clamp(23, 44),
                            (box.maxWidth * 0.07).clamp(20, 29),
                          ),
                          height: 1.25,
                          letterSpacing: -0.4,
                          fontWeight: fms.by(fms.heavy, fms.semi),
                        ),
                      ),
                    ),
                  ),
                  // What does not fit is left out, not squeezed.
                  if (tile.child != null && box.maxHeight > 190)
                    Expanded(
                      flex: 4,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: tile.child,
                      ),
                    )
                  else
                    const Spacer(),
                  if (tile.note != null && box.maxWidth > 190)
                    Text(
                      tile.note!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: soft,
                        fontSize: fms.by(fms.text - 1, fms.text - 2),
                        height: 1.4,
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
