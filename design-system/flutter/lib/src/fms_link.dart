import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

enum FmsLinkKind {
  /// Di dalam kalimat, selalu bergaris bawah.
  inline,

  /// Lanjut ke halaman berikutnya.
  go,

  /// Membuka aplikasi atau situs lain.
  external,

  /// Kembali ke halaman sebelumnya.
  back,
}

/// Tautan teks. Panahnya bergerak ke arah tujuannya saat ditunjuk.
class FmsLink extends StatefulWidget {
  const FmsLink(
    this.text, {
    super.key,
    required this.onTap,
    this.kind = FmsLinkKind.inline,
  });

  final String text;
  final VoidCallback onTap;
  final FmsLinkKind kind;

  @override
  State<FmsLink> createState() => _FmsLinkState();
}

class _FmsLinkState extends State<FmsLink> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool inline = widget.kind == FmsLinkKind.inline;
    final bool back = widget.kind == FmsLinkKind.back;
    final Color ink = back ? c.onSurface : c.onPrimaryContainer;
    final double far = fms.by(5, 2);
    final Widget? arrow = inline
        ? null
        : AnimatedContainer(
            duration: fms.duration,
            curve: fms.spring,
            transform: Matrix4.translationValues(
              !_over
                  ? 0
                  : back
                  ? -far
                  : far,
              _over && widget.kind == FmsLinkKind.external ? -far : 0,
              0,
            ),
            child: Icon(
              switch (widget.kind) {
                FmsLinkKind.external => Icons.arrow_outward_rounded,
                FmsLinkKind.back => Icons.arrow_back_rounded,
                _ => Icons.arrow_forward_rounded,
              },
              size: fms.by(19, 16),
              color: ink,
            ),
          );
    return Semantics(
      link: true,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (bool over) => setState(() => _over = over),
        onHighlightChanged: (bool down) => setState(() => _over = down),
        hoverColor: Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: inline ? 0 : 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              if (back) arrow!,
              Flexible(
                child: Text(
                  widget.text,
                  style: TextStyle(
                    color: ink,
                    fontSize: fms.text,
                    fontWeight: inline
                        ? fms.by(fms.semi, FontWeight.w400)
                        : fms.by(fms.bold, fms.semi),
                    decoration: inline || _over
                        ? TextDecoration.underline
                        : TextDecoration.none,
                    decorationColor: ink,
                    decorationThickness: 1.4,
                  ),
                ),
              ),
              if (!inline && !back) arrow!,
            ],
          ),
        ),
      ),
    );
  }
}
