import 'package:material_ui/material_ui.dart';

class FmsSideItem {
  const FmsSideItem(this.icon, this.label, {this.badge});

  final IconData icon;
  final String label;
  final String? badge;
}

/// Side menu for tablets and desktop that shrinks to a column of icons.
class FmsSidebar extends StatefulWidget {
  const FmsSidebar({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    this.radius = 14,
  });

  final List<FmsSideItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final double radius;

  @override
  State<FmsSidebar> createState() => _FmsSidebarState();
}

class _FmsSidebarState extends State<FmsSidebar> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _row = 50;
  static const double _gap = 4;
  bool _small = false;

  Widget _item(int i, ColorScheme c) {
    final FmsSideItem item = widget.items[i];
    final bool on = i == widget.index;
    final String? badge = item.badge;
    final Color ink = on ? c.onPrimary : c.onSurfaceVariant;

    return Tooltip(
      message: _small ? item.label : '',
      child: Semantics(
        button: true,
        selected: on,
        label: item.label,
        excludeSemantics: true,
        onTap: () => widget.onChanged(i),
        child: InkWell(
          borderRadius: BorderRadius.circular(widget.radius),
          onTap: () => widget.onChanged(i),
          child: SizedBox(
            height: _row,
            child: Row(
              children: [
                const SizedBox(width: 13),
                Icon(item.icon, size: 25, color: ink),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: TextStyle(
                      color: ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    margin: const EdgeInsets.only(right: 13),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        color: c.onPrimaryContainer,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutQuint,
        width: _small ? 75 : 250,
        padding: const EdgeInsets.all(10),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(widget.radius + 10),
          border: Border.all(color: c.outlineVariant, width: 2),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                tooltip: _small ? 'Lebarkan menu' : 'Ciutkan menu',
                onPressed: () => setState(() => _small = !_small),
                icon: AnimatedRotation(
                  turns: _small ? 0.5 : 0,
                  duration: const Duration(milliseconds: 420),
                  curve: _spring,
                  child: Icon(Icons.arrow_back_rounded, color: c.onSurface),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: widget.items.length * (_row + _gap),
                child: ClipRect(
                  // Rows keep their full width: labels are cut, not squeezed.
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: 226,
                    maxWidth: 226,
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 420),
                          curve: _spring,
                          top: widget.index * (_row + _gap),
                          left: 0,
                          width: _small ? 51 : 226,
                          height: _row,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: c.primary,
                              borderRadius: BorderRadius.circular(
                                widget.radius,
                              ),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (int i = 0; i < widget.items.length; i++) ...[
                              _item(i, c),
                              const SizedBox(height: _gap),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
