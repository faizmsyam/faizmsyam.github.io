import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu baris di [FmsSortableList].
@immutable
class FmsSortItem {
  const FmsSortItem(this.id, this.title, {this.note});

  final String id;
  final String title;

  /// Keterangan di kanan.
  final String? note;
}

/// Baris yang bisa dipindah dengan ditarik atau dari keyboard.
class FmsSortableList extends StatefulWidget {
  const FmsSortableList({
    super.key,
    required this.items,
    this.onChanged,
    this.maxWidth = 360,
  });

  final List<FmsSortItem> items;

  /// Daftar id dengan urutan baru.
  final ValueChanged<List<String>>? onChanged;
  final double maxWidth;

  @override
  State<FmsSortableList> createState() => _FmsSortableListState();
}

class _FmsSortableListState extends State<FmsSortableList> {
  late List<FmsSortItem> _items = List<FmsSortItem>.of(widget.items);
  FmsSortItem? _held;
  double? _top;
  int _start = 0;
  bool _byKey = false;

  @override
  void didUpdateWidget(FmsSortableList old) {
    super.didUpdateWidget(old);
    if (old.items != widget.items) _items = List<FmsSortItem>.of(widget.items);
  }

  void _move(FmsSortItem item, int to) {
    final int at = to.clamp(0, _items.length - 1);
    if (_items.indexOf(item) == at) return;
    setState(() {
      _items
        ..remove(item)
        ..insert(at, item);
    });
  }

  void _lift(FmsSortItem item, {bool byKey = false}) => setState(() {
    _held = item;
    _byKey = byKey;
    _start = _items.indexOf(item);
  });

  void _drop({bool back = false}) {
    final FmsSortItem? item = _held;
    if (item == null) return;
    if (back) _move(item, _start);
    setState(() {
      _held = null;
      _top = null;
    });
    if (_items.indexOf(item) != _start) {
      widget.onChanged?.call([for (final FmsSortItem i in _items) i.id]);
    }
  }

  KeyEventResult _key(FmsSortItem item, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    final bool held = _held == item;
    if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter) {
      held ? _drop() : _lift(item, byKey: true);
      return KeyEventResult.handled;
    }
    if (!held) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.arrowUp) {
      _move(item, _items.indexOf(item) - 1);
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _move(item, _items.indexOf(item) + 1);
    }
    if (key == LogicalKeyboardKey.escape) _drop(back: true);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double height = fms.cellHeight + fms.by(6, 0);
    final double step = height + fms.by(6, 0);

    String place(int at) => fms.say(
      'posisi ${at + 1} dari ${_items.length}',
      'position ${at + 1} of ${_items.length}',
    );

    Widget row(FmsSortItem item, int at) {
      final bool held = _held == item;
      return AnimatedPositioned(
        key: ValueKey<String>(item.id),
        duration: held && !_byKey ? Duration.zero : fms.time(380),
        curve: fms.by(const Cubic(0.34, 1.4, 0.64, 1), Curves.easeOut),
        left: 0,
        right: 0,
        top: held && _top != null ? _top : at * step,
        height: height,
        child: AnimatedScale(
          duration: fms.time(200),
          scale: held && !_byKey && fms.lively ? 1.03 : 1,
          child: AnimatedContainer(
            duration: fms.time(180),
            padding: EdgeInsets.only(left: fms.by(16, 12), right: 4),
            decoration: BoxDecoration(
              color: held
                  ? c.surface
                  : fms.by(c.surfaceContainerHighest, c.surface),
              borderRadius: held || !fms.corporate
                  ? BorderRadius.circular(fms.radius)
                  : BorderRadius.vertical(
                      top: Radius.circular(at == 0 ? fms.boxRadius : 0),
                      bottom: Radius.circular(
                        at == _items.length - 1 ? fms.boxRadius : 0,
                      ),
                    ),
              border: held || fms.corporate
                  ? Border.all(color: c.outlineVariant, width: fms.line)
                  : null,
              boxShadow: held ? fms.lift() : null,
            ),
            child: Row(
              spacing: 12,
              children: [
                SizedBox(
                  width: fms.text * 1.4,
                  child: Text(
                    '${at + 1}',
                    style: TextStyle(
                      color: fms.by(c.onPrimaryContainer, c.onSurfaceVariant),
                      fontSize: fms.by(fms.text, fms.text - 1),
                      fontWeight: fms.by(fms.heavy, FontWeight.w400),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: c.onSurface,
                      fontSize: fms.by(fms.text, fms.text - 1),
                      fontWeight: fms.by(fms.semi, FontWeight.w400),
                    ),
                  ),
                ),
                if (item.note != null)
                  Text(
                    item.note!,
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: fms.text - 2,
                    ),
                  ),
                Semantics(
                  button: true,
                  label: '${fms.say('Pindahkan', 'Move')} ${item.title}',
                  value: place(at),
                  increasedValue: at == _items.length - 1
                      ? null
                      : place(at + 1),
                  decreasedValue: at == 0 ? null : place(at - 1),
                  onIncrease: at == _items.length - 1
                      ? null
                      : () {
                          _lift(item, byKey: true);
                          _move(item, at + 1);
                          _drop();
                        },
                  onDecrease: at == 0
                      ? null
                      : () {
                          _lift(item, byKey: true);
                          _move(item, at - 1);
                          _drop();
                        },
                  child: Focus(
                    onKeyEvent: (FocusNode _, KeyEvent e) => _key(item, e),
                    onFocusChange: (bool on) {
                      if (!on && _held == item && _byKey) _drop();
                    },
                    child: Builder(
                      builder: (BuildContext context) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onVerticalDragStart: (_) {
                          _lift(item);
                          _top = _items.indexOf(item) * step;
                        },
                        onVerticalDragUpdate: (DragUpdateDetails d) {
                          setState(
                            () => _top = (_top! + d.delta.dy).clamp(
                              -14,
                              step * (_items.length - 1) + 14,
                            ),
                          );
                          // The others step aside when their middle is passed.
                          _move(item, (_top! / step).round());
                        },
                        onVerticalDragEnd: (_) => _drop(),
                        onVerticalDragCancel: _drop,
                        child: MouseRegion(
                          cursor: held
                              ? SystemMouseCursors.grabbing
                              : SystemMouseCursors.grab,
                          child: AnimatedContainer(
                            duration: fms.time(150),
                            width: fms.by(44, 38),
                            height: fms.by(44, 38),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(fms.radius),
                              border: Focus.of(context).hasFocus
                                  ? Border.all(
                                      color: c.onPrimaryContainer,
                                      width: 2,
                                    )
                                  : null,
                            ),
                            child: Icon(
                              Icons.drag_indicator_rounded,
                              size: fms.by(24, 20),
                              color: held
                                  ? c.onPrimaryContainer
                                  : c.onSurfaceVariant,
                            ),
                          ),
                        ),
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

    final List<int> order = [
      for (int i = 0; i < _items.length; i++)
        if (_items[i] != _held) i,
      if (_held != null) _items.indexOf(_held!),
    ];
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.maxWidth),
      child: SizedBox(
        height: step * _items.length - (step - height),
        child: Stack(
          clipBehavior: Clip.none,
          // The one in the hand is painted last, above the rest.
          children: [for (final int i in order) row(_items[i], i)],
        ),
      ),
    );
  }
}
