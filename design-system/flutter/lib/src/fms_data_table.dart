import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu kolom di [FmsDataTable].
@immutable
class FmsColumn {
  const FmsColumn(
    this.key,
    this.label, {
    this.numeric = false,
    this.filter = false,
    this.format,
  });

  /// Kunci nilainya di setiap baris.
  final String key;
  final String label;
  final bool numeric;

  /// Menambah pilihan filter dan menampilkan nilainya sebagai status.
  final bool filter;
  final String Function(Object? value)? format;
}

/// Permintaan ke server: halaman, urutan, pencarian, dan filter yang berlaku.
@immutable
class FmsTableQuery {
  const FmsTableQuery({
    required this.page,
    required this.size,
    required this.search,
    required this.filters,
    this.sort,
    this.ascending = true,
  });

  final int page;
  final int size;
  final String search;
  final Map<String, Object> filters;
  final String? sort;
  final bool ascending;
}

/// Jawaban server: baris untuk satu halaman, dan jumlah seluruhnya.
@immutable
class FmsTablePage {
  const FmsTablePage(this.rows, this.total);

  final List<Map<String, Object?>> rows;
  final int total;
}

/// Tabel dengan pencarian, filter, urutan, halaman, dan pilih banyak.
///
/// Kolom pertama menjadi penanda baris, dan tetap terlihat saat tabel digeser.
class FmsDataTable extends StatefulWidget {
  const FmsDataTable({
    super.key,
    required this.title,
    required this.columns,
    this.rows = const [],
    this.pageSize = 10,
    this.tones = const {},
    this.bulkActions = const {},
    this.onQuery,
    this.radius,
  });

  final String title;
  final List<FmsColumn> columns;
  final List<Map<String, Object?>> rows;
  final int pageSize;

  /// Warna untuk nilai di kolom filter, misalnya `{'Lunas': FmsTone.ok}`.
  final Map<Object, FmsTone> tones;

  /// Aksi untuk baris terpilih. Kosong berarti baris tidak bisa dipilih.
  final Map<String, void Function(Set<Object?> ids)> bulkActions;

  /// Mengambil data dari server. Kalau diisi, [rows] hanya dipakai untuk isi filter.
  final Future<FmsTablePage> Function(FmsTableQuery query)? onQuery;
  final double? radius;

  @override
  State<FmsDataTable> createState() => _FmsDataTableState();
}

class _FmsDataTableState extends State<FmsDataTable> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _find = TextEditingController();
  final Map<String, Object> _filters = {};
  final Set<Object?> _picked = {};
  String? _sort;
  bool _up = true;
  int _page = 0;
  String? _menu; // the filter that is open
  FmsTablePage? _answer;
  bool _busy = false;
  bool _failed = false;
  int _ask = 0;

  bool get _pickable => widget.bulkActions.isNotEmpty;
  Object? _id(Map<String, Object?> row) => row[widget.columns.first.key];

  @override
  void initState() {
    super.initState();
    _load(wait: Duration.zero);
  }

  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  String _show(FmsColumn column, Object? value) =>
      column.format?.call(value) ??
      (value is num
          ? _fms.number(value, decimals: value is int ? 0 : 2)
          : '${value ?? ''}');

  Future<void> _load({
    Duration wait = const Duration(milliseconds: 250),
    bool first = true,
  }) async {
    if (first) _page = 0;
    if (widget.onQuery == null) return;
    final int mine = ++_ask;
    await Future<void>.delayed(wait);
    if (!mounted || mine != _ask) return; // a newer question took over
    setState(() {
      _busy = true;
      _failed = false;
    });
    FmsTablePage? answer;
    try {
      answer = await widget.onQuery!(
        FmsTableQuery(
          page: _page,
          size: widget.pageSize,
          search: _find.text.trim(),
          filters: {..._filters},
          sort: _sort,
          ascending: _up,
        ),
      );
    } on Object {
      answer = null;
    }
    if (!mounted || mine != _ask) return;
    setState(() {
      _busy = false;
      _failed = answer == null;
      _answer = answer ?? const FmsTablePage([], 0);
    });
  }

  FmsTablePage _shown() {
    if (widget.onQuery != null) return _answer ?? const FmsTablePage([], 0);
    final String query = _find.text.trim().toLowerCase();
    final List<Map<String, Object?>> rows = [
      for (final Map<String, Object?> row in widget.rows)
        if (_filters.entries.every(
              (MapEntry<String, Object> f) => row[f.key] == f.value,
            ) &&
            widget.columns.any(
              (FmsColumn c) =>
                  _show(c, row[c.key]).toLowerCase().contains(query),
            ))
          row,
    ];
    final String? sort = _sort;
    if (sort != null) {
      rows.sort((Map<String, Object?> a, Map<String, Object?> b) {
        final Object? x = a[sort];
        final Object? y = b[sort];
        final int order = x is num && y is num
            ? x.compareTo(y)
            : x is DateTime && y is DateTime
            ? x.compareTo(y)
            : '$x'.toLowerCase().compareTo('$y'.toLowerCase());
        return _up ? order : -order;
      });
    }
    final int from = _page * widget.pageSize;
    return FmsTablePage(
      rows.skip(from).take(widget.pageSize).toList(),
      rows.length,
    );
  }

  void _order(String key) {
    setState(() {
      // Up, down, then back to the original order.
      if (_sort != key) {
        _sort = key;
        _up = true;
      } else if (_up) {
        _up = false;
      } else {
        _sort = null;
      }
    });
    _load(wait: Duration.zero);
  }

  Widget _filter(FmsColumn column) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Object? now = _filters[column.key];
    final String all =
        '${_fms.say('Semua', 'All')} ${column.label.toLowerCase()}';
    void pick(Object? value) {
      setState(() {
        value == null
            ? _filters.remove(column.key)
            : _filters[column.key] = value;
        _menu = null;
      });
      _load(wait: Duration.zero);
    }

    return FmsPopover(
      open: _menu == column.key,
      width: 180,
      onClose: () => setState(() => _menu = null),
      panel: (BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FmsRow(
            selected: now == null,
            onTap: () => pick(null),
            child: Text(all),
          ),
          for (final Object value in {
            for (final Map<String, Object?> row in widget.rows)
              if (row[column.key] != null) row[column.key]!,
          })
            FmsRow(
              selected: now == value,
              onTap: () => pick(value),
              child: Text(_show(column, value)),
            ),
        ],
      ),
      child: Semantics(
        button: true,
        label: column.label,
        child: Material(
          color: _fms.field(c),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_fms.fieldRadius),
            side: _fms.fieldSide(c),
          ),
          child: InkWell(
            onTap: () => setState(() => _menu = column.key),
            child: Container(
              height: _fms.buttonHeight - 6,
              padding: const EdgeInsets.only(left: 12, right: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    now == null ? all : _show(column, now),
                    style: TextStyle(
                      color: c.onSurface,
                      fontSize: _fms.by(_fms.text, _fms.text - 1),
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    size: 22,
                    color: c.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _head(FmsColumn column) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool on = _sort == column.key;
    final List<Widget> parts = [
      Text(
        column.label,
        style: TextStyle(
          color: on ? c.onSurface : c.onSurfaceVariant,
          fontSize: _fms.text - 2,
          fontWeight: _fms.by(_fms.bold, _fms.semi),
        ),
      ),
      const SizedBox(width: 4),
      AnimatedOpacity(
        opacity: on ? 1 : 0,
        duration: _fms.time(150),
        child: AnimatedRotation(
          turns: _up ? 0 : 0.5,
          duration: _fms.time(300),
          child: Icon(Icons.arrow_upward_rounded, size: 15, color: c.onSurface),
        ),
      ),
    ];
    return Semantics(
      button: true,
      label: on
          ? (_up
                ? _fms.say('urut naik', 'sorted ascending')
                : _fms.say('urut turun', 'sorted descending'))
          : null,
      child: InkWell(
        onTap: () => _order(column.key),
        child: Container(
          height: _fms.cellHeight - 6,
          padding: EdgeInsets.symmetric(horizontal: _fms.cellPad),
          child: Row(
            mainAxisAlignment: column.numeric
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: column.numeric ? parts.reversed.toList() : parts,
          ),
        ),
      ),
    );
  }

  Widget _cell(
    FmsColumn column,
    Map<String, Object?> row, {
    bool first = false,
  }) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Object? value = row[column.key];
    final String text = _show(column, value);
    final FmsTone tone = widget.tones[value] ?? FmsTone.muted;
    return Container(
      height: _fms.cellHeight,
      padding: EdgeInsets.symmetric(horizontal: _fms.cellPad),
      alignment: column.numeric ? Alignment.centerRight : Alignment.centerLeft,
      child: column.filter
          ? Container(
              padding: EdgeInsets.symmetric(
                horizontal: _fms.by(9, 7),
                vertical: _fms.by(3, 2),
              ),
              decoration: BoxDecoration(
                color: tone.fill(c),
                borderRadius: BorderRadius.circular(
                  _fms.smallRadius.clamp(3, 12),
                ),
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: tone.of(c),
                  fontSize: _fms.by(_fms.text - 2, _fms.text - 3),
                  fontWeight: _fms.by(_fms.bold, _fms.semi),
                ),
              ),
            )
          : Text(
              text,
              maxLines: 1,
              style: TextStyle(
                color: c.onSurface,
                fontSize: _fms.by(_fms.text, _fms.text - 1),
                fontWeight: first ? _fms.by(_fms.bold, _fms.semi) : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsTablePage page = _shown();
    final int pages = (page.total / widget.pageSize).ceil().clamp(1, 1 << 30);
    final int from = _page * widget.pageSize;
    final BorderSide line = BorderSide(
      color: c.outlineVariant,
      width: _fms.line,
    );
    final int on = page.rows
        .where((Map<String, Object?> row) => _picked.contains(_id(row)))
        .length;

    BoxDecoration ground(Map<String, Object?> row) => BoxDecoration(
      color: _picked.contains(_id(row))
          ? Color.alphaBlend(c.primary.withValues(alpha: 0.11), c.surface)
          : null,
      border: Border(top: line),
    );
    final BoxDecoration headGround = BoxDecoration(
      color: c.surfaceContainerHighest,
    );
    Widget tick(bool? value, String label, VoidCallback onTap) => Semantics(
      checked: value ?? false,
      mixed: value == null ? true : null,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: _fms.cellHeight - 6,
          width: _fms.control + _fms.cellPad * 2,
          child: Center(child: FmsTick(value: value)),
        ),
      ),
    );

    final Widget table = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The first column stays while the rest scrolls sideways.
          Container(
            decoration: BoxDecoration(border: Border(right: line)),
            child: Table(
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              columnWidths: {
                if (_pickable)
                  0: FixedColumnWidth(_fms.control + _fms.cellPad * 2),
              },
              defaultColumnWidth: const IntrinsicColumnWidth(),
              children: [
                TableRow(
                  decoration: headGround,
                  children: [
                    if (_pickable)
                      tick(
                        on == 0
                            ? false
                            : on == page.rows.length
                            ? true
                            : null,
                        _fms.say('Pilih semua', 'Select all'),
                        () => setState(() {
                          final Iterable<Object?> ids = page.rows.map(_id);
                          on == page.rows.length
                              ? _picked.removeAll(ids)
                              : _picked.addAll(ids);
                        }),
                      ),
                    _head(widget.columns.first),
                  ],
                ),
                for (final Map<String, Object?> row in page.rows)
                  TableRow(
                    decoration: ground(row),
                    children: [
                      if (_pickable)
                        tick(
                          _picked.contains(_id(row)),
                          '${_fms.say('Pilih', 'Select')} ${_id(row)}',
                          () => setState(
                            () => _picked.contains(_id(row))
                                ? _picked.remove(_id(row))
                                : _picked.add(_id(row)),
                          ),
                        ),
                      _cell(widget.columns.first, row, first: true),
                    ],
                  ),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints rest) =>
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: rest.maxWidth),
                      child: Table(
                        defaultVerticalAlignment:
                            TableCellVerticalAlignment.middle,
                        defaultColumnWidth: const IntrinsicColumnWidth(flex: 1),
                        children: [
                          TableRow(
                            decoration: headGround,
                            children: [
                              for (final FmsColumn column
                                  in widget.columns.skip(1))
                                _head(column),
                            ],
                          ),
                          for (final Map<String, Object?> row in page.rows)
                            TableRow(
                              decoration: ground(row),
                              children: [
                                for (final FmsColumn column
                                    in widget.columns.skip(1))
                                  _cell(column, row),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
            ),
          ),
        ],
      ),
    );

    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          widget.radius ?? _fms.by(_fms.boxRadius, _fms.radius + 2),
        ),
        side: line,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _fms.cellPad,
              vertical: 12,
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      color: c.onSurface,
                      fontSize: _fms.by(_fms.text + 2, _fms.text),
                      fontWeight: _fms.by(_fms.heavy, _fms.semi),
                    ),
                  ),
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    SizedBox(
                      width: 180,
                      child: FmsFindField(
                        controller: _find,
                        hint: _fms.say('Cari', 'Search'),
                        onChanged: (_) {
                          setState(() => _page = 0);
                          _load();
                        },
                      ),
                    ),
                    for (final FmsColumn column in widget.columns)
                      if (column.filter) _filter(column),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: _fms.by(3, 2),
            child: _busy
                ? LinearProgressIndicator(
                    color: c.onPrimaryContainer,
                    backgroundColor: c.outlineVariant,
                  )
                : Center(
                    child: Container(
                      height: _fms.line,
                      color: c.outlineVariant,
                    ),
                  ),
          ),
          Opacity(opacity: _busy ? 0.45 : 1, child: table),
          if (page.rows.isEmpty && !_busy)
            Padding(
              padding: const EdgeInsets.all(34),
              child: Text(
                _failed
                    ? _fms.say('Data gagal dimuat.', 'Could not load the data.')
                    : _fms.say(
                        'Tidak ada baris yang cocok. Ubah pencarian atau filternya.',
                        'No rows match. Change the search or the filter.',
                      ),
                textAlign: TextAlign.center,
                style: TextStyle(color: c.onSurfaceVariant),
              ),
            ),
          Container(
            decoration: BoxDecoration(border: Border(top: line)),
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: _fms.cellPad,
                    vertical: _fms.by(12, 10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            page.total == 0
                                ? ''
                                : '${from + 1}\u2013${from + page.rows.length} ${_fms.say('dari', 'of')} ${page.total}',
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: _fms.by(_fms.text - 1, _fms.text - 2),
                            ),
                          ),
                        ),
                      ),
                      for (final int step in const [-1, 1])
                        FmsIconTap(
                          step < 0
                              ? Icons.chevron_left_rounded
                              : Icons.chevron_right_rounded,
                          label: step < 0
                              ? _fms.say('Halaman sebelumnya', 'Previous page')
                              : _fms.say('Halaman berikutnya', 'Next page'),
                          onTap: _page + step < 0 || _page + step >= pages
                              ? null
                              : () {
                                  setState(() => _page += step);
                                  _load(wait: Duration.zero, first: false);
                                },
                        ),
                    ],
                  ),
                ),
                // Ticking rows slides the actions over the page buttons.
                if (_pickable)
                  Positioned.fill(
                    child: ClipRect(
                      child: IgnorePointer(
                        ignoring: _picked.isEmpty,
                        child: ExcludeSemantics(
                          excluding: _picked.isEmpty,
                          child: AnimatedSlide(
                            offset: Offset(0, _picked.isEmpty ? 1 : 0),
                            duration: _fms.time(400),
                            curve: Curves.easeOutCubic,
                            child: _bulk(c),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bulk(ColorScheme c) {
    Widget button(String text, VoidCallback onTap) => TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: c.surface,
        backgroundColor: c.surface.withValues(alpha: 0.16),
        minimumSize: Size(0, _fms.buttonHeight - 8),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_fms.buttonRadius),
        ),
        textStyle: TextStyle(
          fontSize: _fms.by(_fms.text, _fms.text - 1),
          fontWeight: _fms.by(_fms.bold, _fms.semi),
        ),
      ),
      child: Text(text),
    );
    return ColoredBox(
      color: c.onSurface,
      child: Padding(
        padding: EdgeInsets.only(left: _fms.cellPad, right: 10),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: Text(
                '${_picked.length} ${_fms.say('dipilih', 'selected')}',
                style: TextStyle(
                  color: c.surface,
                  fontSize: _fms.text,
                  fontWeight: _fms.by(_fms.bold, _fms.semi),
                ),
              ),
            ),
            for (final MapEntry<String, void Function(Set<Object?>)> action
                in widget.bulkActions.entries)
              button(action.key, () {
                action.value({..._picked});
                setState(_picked.clear);
              }),
            FmsIconTap(
              Icons.close_rounded,
              label: _fms.say('Batal pilih', 'Clear selection'),
              color: c.surface,
              onTap: () => setState(_picked.clear),
            ),
          ],
        ),
      ),
    );
  }
}
