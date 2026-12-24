import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Dua kolom sama lebar yang bertumpuk kalau tempatnya kurang.
class FmsDuo extends StatelessWidget {
  const FmsDuo({
    super.key,
    required this.first,
    required this.second,
    this.min = 270,
    this.flip = false,
    this.gap,
    this.align = CrossAxisAlignment.center,
  });

  /// Biasanya teksnya. Saat bertumpuk selalu di atas.
  final Widget first;
  final Widget second;

  /// Lebar terkecil satu kolom sebelum bertumpuk.
  final double min;

  /// Menukar tempatnya saat berdampingan.
  final bool flip;
  final double? gap;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      final double space =
          gap ?? (box.maxWidth * 0.05).clamp(FmsTokens.of(context).gap * 2, 56);
      if (box.maxWidth < min * 2 + space) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: space,
          children: [first, second],
        );
      }
      final List<Widget> columns = [
        Expanded(child: first),
        Expanded(child: second),
      ];
      // Read out in the same order, whichever side the picture is on.
      return Row(
        crossAxisAlignment: align,
        spacing: space,
        textDirection: flip ? TextDirection.rtl : TextDirection.ltr,
        children: columns,
      );
    },
  );
}
