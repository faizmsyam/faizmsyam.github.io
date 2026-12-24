import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

import 'package:flutter/services.dart';

class FmsSwipeItem {
  const FmsSwipeItem(this.title, this.subtitle);

  final String title;
  final String subtitle;
}

/// List rows that open two actions. A long swipe deletes right away.
class FmsSwipeList extends StatefulWidget {
  const FmsSwipeList({
    super.key,
    required this.items,
    required this.onArchive,
    required this.onDelete,
    this.radius,
  });

  final List<FmsSwipeItem> items;
  final ValueChanged<FmsSwipeItem> onArchive;
  final ValueChanged<FmsSwipeItem> onDelete;
  final double? radius;

  @override
  State<FmsSwipeList> createState() => _FmsSwipeListState();
}

class _FmsSwipeListState extends State<FmsSwipeList> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  late final List<FmsSwipeItem> _items = [...widget.items];
  FmsSwipeItem? _opened;

  void _remove(FmsSwipeItem item, ValueChanged<FmsSwipeItem> report) {
    setState(() => _items.remove(item));
    report(item);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius + 4),
        side: BorderSide(color: c.outlineVariant, width: _fms.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final FmsSwipeItem item in _items)
            _SwipeRow(
              key: ObjectKey(item),
              item: item,
              opened: identical(item, _opened),
              onOpened: (bool open) =>
                  setState(() => _opened = open ? item : null),
              onArchive: () => _remove(item, widget.onArchive),
              onDelete: () => _remove(item, widget.onDelete),
            ),
        ],
      ),
    );
  }
}

class _SwipeRow extends StatefulWidget {
  const _SwipeRow({
    super.key,
    required this.item,
    required this.opened,
    required this.onOpened,
    required this.onArchive,
    required this.onDelete,
  });

  final FmsSwipeItem item;
  final bool opened;
  final ValueChanged<bool> onOpened;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  @override
  State<_SwipeRow> createState() => _SwipeRowState();
}

class _SwipeRowState extends State<_SwipeRow>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);

  static const double _open = -164;
  static const double _height = 76;

  late final AnimationController _fold = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );
  late final Animation<double> _size = CurvedAnimation(
    parent: _fold,
    curve: Curves.easeOutCubic,
  );
  double _x = 0;
  bool _dragging = false;

  @override
  void didUpdateWidget(_SwipeRow old) {
    super.didUpdateWidget(old);
    if (old.opened && !widget.opened) _x = 0;
  }

  @override
  void dispose() {
    _fold.dispose();
    super.dispose();
  }

  Future<void> _leave(double width, VoidCallback report) async {
    setState(() => _x = -width);
    await Future<void>.delayed(_fms.time(160));
    if (!mounted) return;
    await _fold.reverse();
    report();
  }

  void _release(double width) {
    _dragging = false;
    if (_x < -width * 0.62) {
      HapticFeedback.mediumImpact();
      _leave(width, widget.onDelete);
      return;
    }
    final bool open = _x < _open / 2;
    setState(() => _x = open ? _open : 0);
    widget.onOpened(open);
  }

  Widget _action(
    String label,
    IconData icon,
    Color fill,
    Color ink,
    VoidCallback onTap,
  ) {
    return Material(
      color: fill,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 82,
          height: _height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 23, color: ink),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  color: ink,
                  fontSize: _fms.font(14),
                  fontWeight: _fms.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return SizeTransition(
      sizeFactor: _size,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double width = box.maxWidth;

          return SizedBox(
            height: _height,
            child: Stack(
              children: [
                // Hidden once closed, so no color shows through the corners.
                AnimatedOpacity(
                  opacity: _x == 0 ? 0 : 1,
                  duration: Duration(milliseconds: _x == 0 ? 420 : 1),
                  curve: const Interval(0.9, 1),
                  alwaysIncludeSemantics: true,
                  child: ColoredBox(
                    color: c.primary,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _action(
                            'Arsip',
                            Icons.archive_outlined,
                            c.primary,
                            c.onPrimary,
                            () => _leave(width, widget.onArchive),
                          ),
                          _action(
                            'Hapus',
                            Icons.delete_outline_rounded,
                            c.error,
                            c.onError,
                            () => _leave(width, widget.onDelete),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: Duration(milliseconds: _dragging ? 0 : 420),
                  curve: _fms.spring,
                  left: _x,
                  width: width,
                  top: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onHorizontalDragStart: (_) => _dragging = true,
                    onHorizontalDragUpdate: (DragUpdateDetails d) {
                      setState(() {
                        _x = (_x + d.delta.dx).clamp(-width, 0.0);
                      });
                    },
                    onHorizontalDragEnd: (_) => _release(width),
                    onHorizontalDragCancel: () => _release(width),
                    child: Container(
                      decoration: BoxDecoration(
                        color: c.surface,
                        // Covers the left edge while the row bounces back.
                        boxShadow: [
                          BoxShadow(
                            color: c.surface,
                            offset: const Offset(-24, 0),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.onSurface,
                              fontSize: _fms.text,
                              fontWeight: _fms.bold,
                            ),
                          ),
                          Text(
                            widget.item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: _fms.font(15),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
