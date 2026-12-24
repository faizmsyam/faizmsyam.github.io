import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

enum FmsActivityKind { note, ok, file }

/// Satu kejadian di [FmsFeed].
@immutable
class FmsActivity {
  const FmsActivity({
    required this.who,
    required this.text,
    required this.time,
    this.quote,
    this.kind = FmsActivityKind.note,
  });

  final String who;
  final String text;
  final String time;

  /// Isi komentar, kalau ada.
  final String? quote;
  final FmsActivityKind kind;
}

/// Riwayat kejadian. Yang baru ditaruh di depan dan mendorong yang lama ke bawah.
class FmsFeed extends StatelessWidget {
  const FmsFeed({super.key, required this.items, this.title});

  final List<FmsActivity> items;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double text = fms.by(fms.text, fms.text - 1);
    final double side = fms.by(34, 26);

    Widget row(FmsActivity item, bool last) {
      final (IconData icon, FmsTone tone) = switch (item.kind) {
        FmsActivityKind.ok => (Icons.check_rounded, FmsTone.ok),
        FmsActivityKind.file => (Icons.arrow_upward_rounded, FmsTone.brand),
        FmsActivityKind.note => (
          Icons.chat_bubble_outline_rounded,
          FmsTone.brand,
        ),
      };
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                Container(
                  width: side,
                  height: side,
                  decoration: BoxDecoration(
                    color: tone.fill(c),
                    borderRadius: BorderRadius.circular(
                      fms.by(fms.buttonRadius.clamp(0, 17), side),
                    ),
                  ),
                  child: Icon(icon, size: fms.by(18, 14), color: tone.of(c)),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: fms.line,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: c.outlineVariant,
                    ),
                  ),
              ],
            ),
            SizedBox(width: fms.by(12, 10)),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  top: fms.by(5, 2),
                  bottom: last ? 0 : fms.by(18, 14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: item.who,
                                  style: TextStyle(
                                    fontWeight: fms.by(fms.bold, fms.semi),
                                  ),
                                ),
                                TextSpan(text: ' ${item.text}'),
                              ],
                            ),
                            style: TextStyle(
                              color: c.onSurface,
                              fontSize: text,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          item.time,
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: fms.text - 3,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                    if (item.quote != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.fromLTRB(13, 9, 13, 9),
                        decoration: BoxDecoration(
                          color: c.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(fms.buttonRadius),
                        ),
                        child: Text(
                          item.quote!,
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: fms.text - 1,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: EdgeInsets.only(bottom: fms.by(14, 10)),
            child: Text(
              title!,
              style: TextStyle(
                color: c.onSurface,
                fontSize: fms.by(fms.text + 2, fms.text),
                fontWeight: fms.by(fms.heavy, fms.semi),
              ),
            ),
          ),
        for (final (int i, FmsActivity item) in items.indexed)
          TweenAnimationBuilder<double>(
            key: ObjectKey(item),
            tween: Tween<double>(begin: 0, end: 1),
            duration: fms.time(500),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double t, Widget? child) =>
                ClipRect(
                  child: Align(
                    alignment: Alignment.topCenter,
                    heightFactor: t,
                    child: Opacity(opacity: t, child: child),
                  ),
                ),
            child: row(item, i == items.length - 1),
          ),
      ],
    );
  }
}
