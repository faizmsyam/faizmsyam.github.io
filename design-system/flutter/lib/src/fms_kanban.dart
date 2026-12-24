import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu kolom di [FmsKanban].
@immutable
class FmsKanbanColumn<T> {
  const FmsKanbanColumn({
    required this.id,
    required this.title,
    required this.cards,
    this.max,
  });

  final String id;
  final String title;
  final List<T> cards;

  /// Jumlah kartu paling banyak.
  final int? max;
}

/// Papan kolom dengan kartu yang bisa diseret, atau dipindah dengan papan ketik.
class FmsKanban<T extends Object> extends StatefulWidget {
  const FmsKanban({
    super.key,
    required this.columns,
    required this.cardBuilder,
    required this.onMoved,
    this.columnWidth = 200,
    this.height = 260,
  });

  final List<FmsKanbanColumn<T>> columns;
  final Widget Function(BuildContext context, T card) cardBuilder;

  /// Dipanggil dengan kartu, id kolom tujuan, dan urutannya.
  final void Function(T card, String column, int index) onMoved;

  /// Lebar kolom paling kecil. Kalau muat, kolomnya melebar rata.
  final double columnWidth;
  final double height;

  @override
  State<FmsKanban<T>> createState() => _FmsKanbanState<T>();
}

class _FmsKanbanState<T extends Object> extends State<FmsKanban<T>> {
  FmsTokens get _fms => FmsTokens.of(context);

  late List<List<T>> _cards = _copy();
  final Map<T, GlobalKey> _keys = {};
  T? _dragged;
  (int, int)? _gap; // column and index where the card would land
  T? _held; // the card that is moved with the keyboard
  (int, int)? _from;

  List<List<T>> _copy() => [
    for (final FmsKanbanColumn<T> column in widget.columns) [...column.cards],
  ];

  @override
  void didUpdateWidget(FmsKanban<T> old) {
    super.didUpdateWidget(old);
    if (!identical(widget.columns, old.columns)) _cards = _copy();
  }

  (int, int) _place(T card) {
    final int column = _cards.indexWhere((List<T> list) => list.contains(card));
    return (column, _cards[column].indexOf(card));
  }

  bool _full(int column, T card) {
    final int? max = widget.columns[column].max;
    return max != null &&
        !_cards[column].contains(card) &&
        _cards[column].length >= max;
  }

  void _put(T card, int column, int index) {
    final (int a, int i) = _place(card);
    setState(() {
      _cards[a].removeAt(i);
      _cards[column].insert(index.clamp(0, _cards[column].length), card);
    });
  }

  /// The slot under a dragged card: before the first card whose middle is lower.
  int _slot(int column, double y, T card) {
    int index = 0;
    for (final T other in _cards[column]) {
      if (other == card) continue;
      final RenderObject? box = _keys[other]?.currentContext
          ?.findRenderObject();
      if (box is RenderBox &&
          y < box.localToGlobal(box.size.center(Offset.zero)).dy) {
        return index;
      }
      index++;
    }
    return index;
  }

  KeyEventResult _key(T card, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter) {
      if (_held == null) {
        setState(() {
          _held = card;
          _from = _place(card);
        });
      } else {
        final (int column, int index) = _place(card);
        setState(() => _held = null);
        if (_from != (column, index)) {
          widget.onMoved(card, widget.columns[column].id, index);
        }
      }
      return KeyEventResult.handled;
    }
    if (_held != card) return KeyEventResult.ignored;
    final (int column, int index) = _place(card);
    if (key == LogicalKeyboardKey.escape) {
      _put(card, _from!.$1, _from!.$2);
      setState(() => _held = null);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      if (index > 0) _put(card, column, index - 1);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _put(card, column, index + 1);
    } else if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      final int to = column + (key == LogicalKeyboardKey.arrowLeft ? -1 : 1);
      if (to >= 0 && to < _cards.length && !_full(to, card)) {
        _put(card, to, index);
      }
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _face(T card, {bool lifted = false}) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: _fms.by(13, 11),
        vertical: _fms.by(12, 9),
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(_fms.radius),
        border: Border.all(
          color: lifted ? c.onPrimaryContainer : c.outlineVariant,
          width: _fms.line,
        ),
        boxShadow: lifted ? _fms.lift(0.7) : null,
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: c.onSurface,
          fontSize: _fms.by(_fms.text, _fms.text - 1),
          fontWeight: _fms.by(_fms.bold, _fms.semi),
        ),
        child: widget.cardBuilder(context, card),
      ),
    );
  }

  Widget _card(T card, double width) {
    final (int column, int index) = _place(card);
    final Widget face = _face(card, lifted: _held == card);
    final Widget feedback = SizedBox(
      width: width,
      child: Transform.rotate(
        angle: _fms.by(0.05, 0),
        child: Material(
          type: MaterialType.transparency,
          child: _face(card, lifted: true),
        ),
      ),
    );
    void start() => setState(() {
      _dragged = card;
      _gap = (column, index);
    });
    void end(DraggableDetails _) => setState(() {
      _dragged = null;
      _gap = null;
    });
    final Widget away = Opacity(opacity: 0.25, child: face);
    // A finger holds first, so the board can still be scrolled.
    final bool touch =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    return Padding(
      key: _keys.putIfAbsent(card, GlobalKey.new),
      padding: EdgeInsets.only(bottom: _fms.by(7, 6)),
      child: Focus(
        onKeyEvent: (FocusNode _, KeyEvent event) => _key(card, event),
        child: Builder(
          builder: (BuildContext context) => Semantics(
            customSemanticsActions: {
              for (int i = 0; i < widget.columns.length; i++)
                if (i != column && !_full(i, card))
                  CustomSemanticsAction(
                    label:
                        '${_fms.say('Pindahkan ke', 'Move to')} ${widget.columns[i].title}',
                  ): () {
                    _put(card, i, _cards[i].length);
                    widget.onMoved(
                      card,
                      widget.columns[i].id,
                      _cards[i].length - 1,
                    );
                  },
            },
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_fms.radius),
                border: Focus.of(context).hasPrimaryFocus
                    ? Border.all(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        width: 2,
                      )
                    : null,
              ),
              child: touch
                  ? LongPressDraggable<T>(
                      data: card,
                      delay: const Duration(milliseconds: 260),
                      feedback: feedback,
                      childWhenDragging: away,
                      onDragStarted: start,
                      onDragEnd: end,
                      child: face,
                    )
                  : Draggable<T>(
                      data: card,
                      feedback: feedback,
                      childWhenDragging: away,
                      onDragStarted: start,
                      onDragEnd: end,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.grab,
                        child: face,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _column(int at, double width) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsKanbanColumn<T> column = widget.columns[at];
    final bool over = _gap?.$1 == at && _dragged != null;
    final List<T> cards = _cards[at];
    int shown = 0; // the dragged card itself does not count
    return DragTarget<T>(
      onWillAcceptWithDetails: (DragTargetDetails<T> d) => !_full(at, d.data),
      onMove: (DragTargetDetails<T> d) {
        final (int, int) gap = (at, _slot(at, d.offset.dy + 24, d.data));
        if (gap != _gap && !_full(at, d.data)) setState(() => _gap = gap);
      },
      onAcceptWithDetails: (DragTargetDetails<T> d) {
        final int index = _slot(at, d.offset.dy + 24, d.data);
        final (int, int) from = _place(d.data);
        _put(d.data, at, index);
        if (from != (at, index)) widget.onMoved(d.data, column.id, index);
      },
      builder: (BuildContext context, List<T?> candidates, List<Object?> _) =>
          AnimatedContainer(
            duration: _fms.time(200),
            width: width,
            padding: EdgeInsets.all(_fms.by(6, 5)),
            decoration: BoxDecoration(
              color: c.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(
                _fms.by(_fms.boxRadius, _fms.radius + 2),
              ),
              border: Border.all(
                color: over ? c.onPrimaryContainer : Colors.transparent,
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(9, 7, 9, 9),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          column.title,
                          style: TextStyle(
                            color: c.onSurface,
                            fontSize: _fms.by(_fms.text, _fms.text - 1),
                            fontWeight: _fms.by(_fms.heavy, _fms.semi),
                          ),
                        ),
                      ),
                      Text(
                        column.max == null
                            ? '${cards.length}'
                            : '${cards.length}/${column.max}',
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: _fms.text - 2,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      for (final T card in cards) ...[
                        if (card != _dragged && over && _gap!.$2 == shown++)
                          _slotMark(),
                        _card(card, width - 16),
                      ],
                      if (over && _gap!.$2 >= shown) _slotMark(),
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _slotMark() => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: _fms.time(220),
    curve: Curves.easeOut,
    builder: (BuildContext context, double t, Widget? child) => Container(
      height: 6 * t,
      margin: EdgeInsets.only(bottom: 6 * t),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    const double gap = 12;
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final int n = widget.columns.length;
          final double even = (box.maxWidth - gap * (n - 1)) / n;
          final double width = even > widget.columnWidth
              ? even
              : widget.columnWidth;
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: n,
            separatorBuilder: (BuildContext context, int i) =>
                const SizedBox(width: gap),
            itemBuilder: (BuildContext context, int i) => _column(i, width),
          );
        },
      ),
    );
  }
}
