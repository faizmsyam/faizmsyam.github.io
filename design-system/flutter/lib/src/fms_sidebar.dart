import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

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
    this.radius,
  });

  final List<FmsSideItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final double? radius;

  @override
  State<FmsSidebar> createState() => _FmsSidebarState();
}

class _FmsSidebarState extends State<FmsSidebar> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  double get _row => _fms.by(50, 40);
  static const double _gap = 4;
  bool _small = false;

  Widget _item(int i, ColorScheme c) {
    final FmsSideItem item = widget.items[i];
    final bool on = i == widget.index;
    final String? badge = item.badge;
    final Color ink = on ? _fms.onPick(c) : c.onSurfaceVariant;

    return Tooltip(
      message: _small ? item.label : '',
      child: Semantics(
        button: true,
        selected: on,
        label: item.label,
        excludeSemantics: true,
        onTap: () => widget.onChanged(i),
        child: InkWell(
          borderRadius: BorderRadius.circular(_radius),
          onTap: () => widget.onChanged(i),
          child: SizedBox(
            height: _row,
            child: Row(
              children: [
                SizedBox(width: _fms.by(13, 10)),
                Icon(item.icon, size: _fms.by(25, 20), color: ink),
                SizedBox(width: _fms.by(13, 10)),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: TextStyle(
                      color: ink,
                      fontSize: _fms.by(_fms.text, _fms.text - 1),
                      fontWeight: _fms.by(_fms.bold, _fms.semi),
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
                        fontSize: _fms.font(13),
                        fontWeight: _fms.bold,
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
        duration: _fms.time(420),
        curve: Curves.easeOutQuint,
        width: _small ? _fms.by(75, 58) : _fms.by(250, 220),
        padding: EdgeInsets.all(_fms.by(10, 8)),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(_radius + _fms.by(10, 4)),
          border: Border.all(color: c.outlineVariant, width: _fms.line),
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
                  duration: _fms.time(420),
                  curve: _fms.spring,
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
                    minWidth: _fms.by(226, 202),
                    maxWidth: _fms.by(226, 202),
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: _fms.time(420),
                          curve: _fms.spring,
                          top: widget.index * (_row + _gap),
                          left: 0,
                          width: _small ? _fms.by(51, 40) : _fms.by(226, 202),
                          height: _row,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _fms.pick(c),
                              borderRadius: BorderRadius.circular(_radius),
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
