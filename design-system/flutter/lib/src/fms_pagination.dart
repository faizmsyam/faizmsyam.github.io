import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Page numbers in five fixed slots, so the bar never changes width.
class FmsPagination extends StatelessWidget {
  const FmsPagination({
    super.key,
    required this.total,
    required this.page,
    required this.onChanged,
    this.radius,
  });

  final int total;
  final int page;
  final ValueChanged<int> onChanged;
  final double? radius;
  static const double _slot = 46;

  /// Zero stands for the gap between numbers.
  List<int> get _slots {
    if (total <= 5) return [for (int i = 1; i <= total; i++) i];
    if (page < 4) return [1, 2, 3, 0, total];
    if (page > total - 3) return [1, 0, total - 2, total - 1, total];
    return [1, 0, page, 0, total];
  }

  Widget _arrow(int dir, ColorScheme c) {
    final int to = page + dir;
    final bool enabled = to >= 1 && to <= total;

    return SizedBox.square(
      dimension: _slot,
      child: IconButton(
        tooltip: dir < 0 ? 'Halaman sebelumnya' : 'Halaman berikutnya',
        onPressed: enabled ? () => onChanged(to) : null,
        color: c.onSurface,
        icon: Icon(
          dir < 0 ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
        ),
      ),
    );
  }

  Widget _number(int n, ColorScheme c, FmsTokens fms) {
    if (n == 0) {
      return SizedBox.square(
        dimension: _slot,
        child: Center(
          child: Text(
            '…',
            style: TextStyle(color: c.onSurfaceVariant, fontSize: fms.text),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      selected: n == page,
      label: 'Halaman $n',
      excludeSemantics: true,
      onTap: () => onChanged(n),
      child: InkResponse(
        radius: 24,
        onTap: () => onChanged(n),
        child: SizedBox.square(
          dimension: _slot,
          child: Center(
            child: Text(
              '$n',
              style: TextStyle(
                color: n == page ? fms.onPick(c) : c.onSurface,
                fontSize: fms.text,
                fontWeight: fms.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final double radius = this.radius ?? fms.radius;
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<int> slots = _slots;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _arrow(-1, c),
            Stack(
              children: [
                AnimatedPositioned(
                  duration: fms.duration,
                  curve: fms.spring,
                  left: slots.indexOf(page) * _slot,
                  top: 0,
                  width: _slot,
                  height: _slot,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fms.pick(c),
                      borderRadius: BorderRadius.circular(radius),
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [for (final int n in slots) _number(n, c, fms)],
                ),
              ],
            ),
            _arrow(1, c),
          ],
        ),
      ),
    );
  }
}
