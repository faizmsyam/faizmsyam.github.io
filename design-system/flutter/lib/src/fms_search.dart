import 'package:material_ui/material_ui.dart';

/// Search button that unfolds into a field and highlights the matches.
class FmsSearch extends StatefulWidget {
  const FmsSearch({
    super.key,
    required this.items,
    required this.onPicked,
    this.hint = 'Cari',
    this.radius = 14,
  });

  final List<String> items;
  final ValueChanged<String> onPicked;
  final String hint;
  final double radius;

  @override
  State<FmsSearch> createState() => _FmsSearchState();
}

class _FmsSearchState extends State<FmsSearch> {
  static const double _size = 60;

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _open = false;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _toggle(bool open) {
    setState(() => _open = open);
    if (open) {
      _focus.requestFocus();
    } else {
      _text.clear();
      _focus.unfocus();
    }
  }

  void _pick(String item) {
    setState(() => _text.text = item);
    _focus.unfocus();
    widget.onPicked(item);
  }

  Widget _result(String item, String query, int index, ColorScheme c) {
    final int at = item.toLowerCase().indexOf(query);
    final int end = at + query.length;

    return TweenAnimationBuilder<double>(
      key: ValueKey<String>(item),
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 220 + index * 50),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, Widget? child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, -10 * (1 - t)),
          child: child,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(widget.radius),
          onTap: () => _pick(item),
          child: Container(
            height: 44,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 17),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: item.substring(0, at)),
                  TextSpan(
                    text: item.substring(at, end),
                    style: TextStyle(
                      color: c.onPrimary,
                      backgroundColor: c.primary,
                    ),
                  ),
                  TextSpan(text: item.substring(end)),
                ],
              ),
              style: TextStyle(color: c.onSurface, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color ink = _open ? c.onSurface : c.onPrimary;
    final String query = _text.text.trim().toLowerCase();
    final List<String> hits = widget.items
        .where((String item) => item.toLowerCase().contains(query))
        .toList();

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutQuint,
            width: _open ? box.maxWidth : _size,
            height: _size,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: _open ? c.surfaceContainerHighest : c.primary,
              borderRadius: BorderRadius.circular(widget.radius * 1.2),
            ),
            child: Material(
              type: MaterialType.transparency,
              // Lay the row out at its final width while the box still grows.
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: _open ? box.maxWidth : _size,
                maxWidth: _open ? box.maxWidth : _size,
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: _size,
                      child: IconButton(
                        tooltip: 'Buka pencarian',
                        onPressed: () => _toggle(true),
                        icon: Icon(Icons.search_rounded, color: ink),
                      ),
                    ),
                    if (_open) ...[
                      Expanded(
                        child: TextField(
                          cursorColor: c.onSurface,
                          controller: _text,
                          focusNode: _focus,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(
                            color: ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            hintText: widget.hint,
                            hintStyle: TextStyle(color: c.onSurfaceVariant),
                            border: InputBorder.none,
                            filled: false,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup pencarian',
                        onPressed: () => _toggle(false),
                        icon: Icon(Icons.close_rounded, color: ink),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (_open) ...[
            const SizedBox(height: 8),
            for (final (int i, String item) in hits.indexed)
              _result(item, query, i, c),
            if (hits.isEmpty)
              Padding(
                padding: const EdgeInsets.all(17),
                child: Text(
                  'Tidak ada "${_text.text}". Coba kata lain.',
                  style: TextStyle(color: c.onSurfaceVariant, fontSize: 16),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
