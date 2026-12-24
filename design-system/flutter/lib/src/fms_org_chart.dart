import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu orang atau bagian di [FmsOrgChart].
@immutable
class FmsPerson {
  const FmsPerson(
    this.name,
    this.role, {
    this.below = const [],
    this.shut = false,
  });

  final String name;
  final String role;
  final List<FmsPerson> below;

  /// Terlipat saat mulai.
  final bool shut;

  /// Banyaknya orang di bawahnya, semua tingkat.
  int get count => below.fold(0, (int sum, FmsPerson p) => sum + 1 + p.count);
}

/// Susunan orang dalam bentuk pohon, atau daftar bertingkat kalau tidak muat.
class FmsOrgChart extends StatefulWidget {
  const FmsOrgChart({super.key, required this.root, this.cardWidth = 136});

  final FmsPerson root;

  /// Lebar satu kartu di bentuk pohon.
  final double cardWidth;

  @override
  State<FmsOrgChart> createState() => _FmsOrgChartState();
}

class _FmsOrgChartState extends State<FmsOrgChart> {
  final Map<FmsPerson, bool> _open = {};

  bool _isOpen(FmsPerson p) => p.below.isNotEmpty && (_open[p] ?? !p.shut);

  /// Kartu yang berdampingan di tingkat terlebar.
  int _width(FmsPerson p) => _isOpen(p)
      ? p.below.fold(0, (int sum, FmsPerson c) => sum + _width(c))
      : 1;

  Widget _card(BuildContext context, FmsPerson p, {required bool tree}) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool top = p == widget.root;
    final Color front = top
        ? fms.by(c.onPrimary, c.onPrimaryContainer)
        : c.onSurface;
    return Container(
      width: tree ? widget.cardWidth : double.infinity,
      // Room for the circle that hangs over the lower edge.
      padding: EdgeInsets.fromLTRB(
        12,
        10,
        tree ? 12 : 52,
        tree && p.below.isNotEmpty ? 18 : 10,
      ),
      decoration: BoxDecoration(
        color: top
            ? fms.by(c.primary, c.primaryContainer)
            : fms.by(c.surfaceContainerHighest, c.surface),
        borderRadius: BorderRadius.circular(fms.radius),
        border: fms.corporate && !top
            ? Border.all(color: c.outlineVariant)
            : null,
      ),
      child: Column(
        crossAxisAlignment: tree
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Text(
            p.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: front,
              fontSize: fms.text - 1,
              fontWeight: fms.bold,
            ),
          ),
          Text(
            p.role,
            textAlign: tree ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              color: top ? front : c.onSurfaceVariant,
              fontSize: fms.text - fms.by(1, 2),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggle(BuildContext context, FmsPerson p) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool open = _isOpen(p);
    final double size = fms.by(26, 22);
    return Semantics(
      button: true,
      expanded: open,
      label: fms.say(
        '${p.name}, ${p.count} orang di bawahnya',
        '${p.name}, ${p.count} people below',
      ),
      excludeSemantics: true,
      child: Material(
        color: open ? c.surface : fms.by(c.onSurface, c.primary),
        shape: StadiumBorder(
          side: open
              ? BorderSide(color: fms.edge(c), width: fms.line)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _open[p] = !open),
          child: Container(
            height: size,
            constraints: BoxConstraints(minWidth: size),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Center(
              widthFactor: 1,
              child: open
                  ? Icon(Icons.remove_rounded, size: 16, color: c.onSurface)
                  : Text(
                      '${p.count}',
                      style: TextStyle(
                        color: fms.by(c.surface, c.onPrimary),
                        fontSize: 13,
                        height: 1,
                        fontWeight: fms.bold,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fresh(Widget child) {
    final FmsTokens fms = FmsTokens.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: fms.time(420),
      curve: fms.spring,
      builder: (BuildContext context, double t, Widget? child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, fms.lively ? -26 * (1 - t) : 0),
          child: child,
        ),
      ),
      child: child,
    );
  }

  Widget _tree(BuildContext context, FmsPerson p) {
    final FmsTokens fms = FmsTokens.of(context);
    final Color line = fms.by(
      fms.edge(Theme.of(context).colorScheme),
      Theme.of(context).colorScheme.outlineVariant,
    );
    final bool open = _isOpen(p);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (p.below.isEmpty)
          _card(context, p, tree: true)
        else
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: _card(context, p, tree: true),
              ),
              _toggle(context, p),
            ],
          ),
        if (open) ...[
          Container(width: fms.line, height: 12, color: line),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < p.below.length; i++)
                // Each child draws its own half of the bar above it.
                CustomPaint(
                  painter: _BranchPainter(
                    color: line,
                    width: fms.line,
                    first: i == 0,
                    last: i == p.below.length - 1,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(5, 13, 5, 0),
                    child: _fresh(_tree(context, p.below[i])),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _list(BuildContext context, FmsPerson p) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          alignment: Alignment.centerRight,
          children: [
            _card(context, p, tree: false),
            if (p.below.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _toggle(context, p),
              ),
          ],
        ),
        if (_isOpen(p))
          Container(
            margin: const EdgeInsets.only(left: 20, top: 8),
            padding: const EdgeInsets.only(left: 16),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: c.outlineVariant,
                  width: FmsTokens.of(context).line,
                ),
              ),
            ),
            child: Column(
              spacing: 8,
              children: [
                for (final FmsPerson child in p.below)
                  _fresh(_list(context, child)),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) =>
        _width(widget.root) * (widget.cardWidth + 10) <= box.maxWidth
        ? _tree(context, widget.root)
        : _list(context, widget.root),
  );
}

class _BranchPainter extends CustomPainter {
  const _BranchPainter({
    required this.color,
    required this.width,
    required this.first,
    required this.last,
  });

  final Color color;
  final double width;
  final bool first;
  final bool last;

  @override
  void paint(Canvas canvas, Size size) {
    final double x = size.width / 2;
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = width;
    canvas
      ..drawLine(Offset(x, 0), Offset(x, 13), paint)
      ..drawLine(
        Offset(first ? x - width / 2 : 0, width / 2),
        Offset(last ? x + width / 2 : size.width, width / 2),
        paint,
      );
  }

  @override
  bool shouldRepaint(_BranchPainter old) =>
      old.color != color || old.first != first || old.last != last;
}
