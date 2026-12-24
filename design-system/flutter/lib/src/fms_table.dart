import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

class FmsCell {
  const FmsCell(this.text, {this.sort});

  final String text;

  /// Raw value used for sorting. Cells with a number align to the right.
  final num? sort;
}

/// Table whose rows slide to their new place when a column is sorted.
class FmsSortableTable extends StatefulWidget {
  const FmsSortableTable({
    super.key,
    required this.columns,
    required this.rows,
    this.sortColumn,
    this.radius,
  });

  final List<String> columns;
  final List<List<FmsCell>> rows;
  final int? sortColumn;
  final double? radius;

  @override
  State<FmsSortableTable> createState() => _FmsSortableTableState();
}

class _FmsSortableTableState extends State<FmsSortableTable> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const double _height = 50;

  late int? _column = widget.sortColumn;
  bool _ascending = true;

  void _sort(int column) {
    setState(() {
      _ascending = column != _column || !_ascending;
      _column = column;
    });
  }

  /// For every row, the position it should take on screen.
  List<int> get _places {
    final int? column = _column;
    final List<int> order = [for (int i = 0; i < widget.rows.length; i++) i];
    if (column != null) {
      order.sort((int a, int b) {
        final FmsCell x = widget.rows[a][column];
        final FmsCell y = widget.rows[b][column];
        final num? m = x.sort;
        final num? n = y.sort;
        final int result = m != null && n != null
            ? m.compareTo(n)
            : x.text.toLowerCase().compareTo(y.text.toLowerCase());
        return _ascending ? result : -result;
      });
    }
    return [for (int i = 0; i < order.length; i++) order.indexOf(i)];
  }

  /// Natural width of every column: its longest text plus padding.
  late List<double> _widths;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measure();
  }

  @override
  void didUpdateWidget(FmsSortableTable old) {
    super.didUpdateWidget(old);
    _measure();
  }

  void _measure() {
    final TextStyle base =
        Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    final TextPainter painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    double measure(String text, FontWeight weight) {
      painter.text = TextSpan(
        text: text,
        style: base.copyWith(fontSize: _fms.font(15), fontWeight: weight),
      );
      painter.layout();
      return painter.width;
    }

    _widths = [
      for (int i = 0; i < widget.columns.length; i++)
        widget.rows.fold(
              // The head keeps room for the sort arrow.
              measure(widget.columns[i], _fms.bold) + 20,
              (double widest, List<FmsCell> row) =>
                  math.max(widest, measure(row[i].text, FontWeight.w400)),
            ) +
            22,
    ];
    painter.dispose();
  }

  int _flex(int column) => (_widths[column] * 10).ceil();

  bool _isNumber(int column) =>
      widget.rows.isNotEmpty && widget.rows.first[column].sort != null;

  Widget _head(int i, ColorScheme c) {
    final bool on = i == _column;
    final Color ink = on ? c.onSurface : c.onSurfaceVariant;

    return Expanded(
      flex: _flex(i),
      child: Semantics(
        button: true,
        label: 'Urutkan ${widget.columns[i]}',
        excludeSemantics: true,
        onTap: () => _sort(i),
        child: InkWell(
          onTap: () => _sort(i),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _fms.by(10, _fms.cellPad),
            ),
            child: Row(
              mainAxisAlignment: _isNumber(i)
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    widget.columns[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ink,
                      fontSize: _fms.font(15),
                      fontWeight: _fms.bold,
                    ),
                  ),
                ),
                AnimatedOpacity(
                  opacity: on ? 1 : 0,
                  duration: _fms.time(200),
                  child: AnimatedRotation(
                    turns: _ascending ? 0.5 : 0,
                    duration: _fms.time(300),
                    child: Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: ink,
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

  Widget _row(List<FmsCell> cells, ColorScheme c) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.outlineVariant)),
      ),
      child: Row(
        children: [
          for (final (int i, FmsCell cell) in cells.indexed)
            Expanded(
              flex: _flex(i),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: _fms.by(10, _fms.cellPad),
                ),
                child: Text(
                  cell.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: cell.sort != null
                      ? TextAlign.end
                      : TextAlign.start,
                  style: TextStyle(
                    color: i == 0 ? c.onSurfaceVariant : c.onSurface,
                    fontSize: _fms.font(15),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<int> places = _places;

    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius + 4),
        side: BorderSide(color: c.outlineVariant, width: _fms.line),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double natural = _widths.fold(0, (double a, double b) => a + b);
          // Scrolls sideways instead of cutting numbers off on narrow phones.
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: math.max(
                natural,
                box.maxWidth.isFinite ? box.maxWidth : 0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: _height,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = 0; i < widget.columns.length; i++)
                          _head(i, c),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: _height * widget.rows.length,
                    child: Stack(
                      children: [
                        for (int i = 0; i < widget.rows.length; i++)
                          AnimatedPositioned(
                            key: ValueKey<int>(i),
                            duration: _fms.duration,
                            curve: _fms.spring,
                            top: places[i] * _height,
                            left: 0,
                            right: 0,
                            height: _height,
                            child: _row(widget.rows[i], c),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
