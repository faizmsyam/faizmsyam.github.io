import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Kode dengan nomor baris, pewarnaan ringan, dan baris yang ditambah atau dihapus.
class FmsCodeBlock extends StatefulWidget {
  const FmsCodeBlock({
    super.key,
    required this.code,
    required this.title,
    this.radius,
  });

  /// Baris yang diawali "+ " atau "- " ditampilkan sebagai perubahan.
  final String code;
  final String title;
  final double? radius;

  @override
  State<FmsCodeBlock> createState() => _FmsCodeBlockState();
}

class _FmsCodeBlockState extends State<FmsCodeBlock> {
  static final RegExp _rules = RegExp(
    r"(//.*|/\*.*?\*/)|('(?:[^'\\]|\\.)*'|"
    '"(?:[^"\\\\]|\\\\.)*")'
    r'|\b(import|export|class|extends|with|final|const|var|late|return|if|else|'
    r'for|while|in|new|throw|async|await|void|int|double|bool|true|false|null|'
    r'required|this|static|override|switch|function|let|from)\b',
  );
  bool _done = false;

  List<String> get _lines => widget.code.trimRight().split('\n');
  bool get _diff =>
      _lines.any((String l) => l.startsWith('+ ') || l.startsWith('- '));

  Future<void> _copy() async {
    // A diff copies as the finished code: without removed lines and signs.
    final String text = _diff
        ? [
            for (final String l in _lines)
              if (!l.startsWith('- '))
                l.startsWith('+ ') ? '  ${l.substring(2)}' : l,
          ].join('\n')
        : widget.code;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    setState(() => _done = true);
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (mounted) setState(() => _done = false);
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    // Stays dark in both themes, so the colors of the code keep their contrast.
    final bool dark = c.brightness == Brightness.dark;
    final Color ground = fms.by(
      dark ? c.surfaceContainerHighest : c.onSurface,
      c.surfaceContainerHighest,
    );
    final Color ink = fms.by(dark ? c.onSurface : c.surface, c.onSurface);
    final Color quiet = Color.lerp(ink, ground, 0.35)!;
    // The brand can be dark too, so keywords take a step toward the text color.
    final Color word = fms.by(
      Color.lerp(c.primary, ink, 0.55)!,
      Color.lerp(c.onPrimaryContainer, ink, 0.22)!,
    );
    final bool darkGround =
        ThemeData.estimateBrightnessForColor(ground) == Brightness.dark;
    final Color green = darkGround
        ? const Color(0xFF7FE0A6)
        : const Color(0xFF16794A);
    final Color red = darkGround
        ? const Color(0xFFFF5A52)
        : const Color(0xFFC8232C);
    final TextStyle mono = TextStyle(
      color: ink,
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Menlo', 'Consolas', 'Courier'],
      fontSize: fms.text - 3,
      height: 1.75,
    );

    TextSpan paint(String line) {
      final List<TextSpan> parts = [];
      int at = 0;
      for (final Match hit in _rules.allMatches(line)) {
        parts
          ..add(TextSpan(text: line.substring(at, hit.start)))
          ..add(
            TextSpan(
              text: hit[0],
              style: TextStyle(
                color: hit[1] != null
                    ? quiet
                    : hit[2] != null
                    ? green
                    : word,
                fontWeight: hit[3] != null ? fms.bold : null,
              ),
            ),
          );
        at = hit.end;
      }
      return TextSpan(
        children: [
          ...parts,
          TextSpan(text: line.substring(at)),
        ],
      );
    }

    final BorderSide line = BorderSide(
      color: fms.by(Color.lerp(ink, ground, 0.86)!, c.outlineVariant),
      width: fms.line,
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(
          widget.radius ?? fms.by(fms.boxRadius, fms.radius + 2),
        ),
        border: fms.corporate ? Border.fromBorderSide(line) : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsetsDirectional.only(start: 16, end: 6),
              height: fms.by(48, 40),
              decoration: BoxDecoration(border: Border(bottom: line)),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontSize: fms.text - 2,
                        fontWeight: fms.by(fms.semi, FontWeight.w400),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _copy,
                    style: TextButton.styleFrom(
                      foregroundColor: _done ? green : ink,
                      textStyle: TextStyle(
                        fontSize: fms.text - 2,
                        fontWeight: fms.by(fms.bold, fms.semi),
                      ),
                    ),
                    icon: Icon(
                      _done ? Icons.check_rounded : Icons.copy_rounded,
                      size: 17,
                    ),
                    label: Text(
                      _done
                          ? fms.say('Tersalin', 'Copied')
                          : fms.say('Salin', 'Copy'),
                    ),
                  ),
                ],
              ),
            ),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) =>
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: box.maxWidth),
                      child: IntrinsicWidth(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (int i, String text) in _lines.indexed)
                              Container(
                                color: !_diff
                                    ? null
                                    : text.startsWith('+ ')
                                    ? green.withValues(alpha: 0.18)
                                    : text.startsWith('- ')
                                    ? red.withValues(alpha: 0.2)
                                    : null,
                                padding: const EdgeInsets.only(right: 20),
                                child: Row(
                                  children: [
                                    ExcludeSemantics(
                                      child: SizedBox(
                                        width: 44,
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            right: 16,
                                          ),
                                          child: Text(
                                            '${i + 1}',
                                            textAlign: TextAlign.right,
                                            style: mono.copyWith(color: quiet),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Text.rich(paint(text), style: mono),
                                  ],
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
      ),
    );
  }
}
