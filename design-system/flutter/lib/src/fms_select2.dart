import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu pilihan di [FmsSelect2].
@immutable
class FmsSelectOption<T> {
  const FmsSelectOption(this.value, this.label, {this.group});

  final T value;
  final String label;

  /// Judul kelompoknya, kalau ada.
  final String? group;
}

/// Dropdown dengan pencarian, banyak pilihan, grup, data server, dan pilihan baru.
class FmsSelect2<T> extends StatefulWidget {
  const FmsSelect2({
    super.key,
    this.label,
    this.hint,
    required this.options,
    this.selected = const [],
    required this.onChanged,
    this.multiple = false,
    this.onSearch,
    this.onCreate,
    this.radius,
  });

  final String? label;
  final String? hint;
  final List<FmsSelectOption<T>> options;
  final List<T> selected;
  final ValueChanged<List<T>> onChanged;
  final bool multiple;

  /// Mengambil pilihan dari server. Dipanggil setelah berhenti mengetik.
  final Future<List<FmsSelectOption<T>>> Function(String query)? onSearch;

  /// Membuat pilihan dari teks yang belum ada di daftar.
  final FmsSelectOption<T> Function(String text)? onCreate;
  final double? radius;

  @override
  State<FmsSelect2<T>> createState() => _FmsSelect2State<T>();
}

class _FmsSelect2State<T> extends State<FmsSelect2<T>> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _find = TextEditingController();
  final GlobalKey _activeKey = GlobalKey();
  late List<T> _selected = [...widget.selected];
  late List<FmsSelectOption<T>> _options = widget.options;

  /// Labels of everything seen so far, so a choice from an old search keeps its name.
  final Map<T, FmsSelectOption<T>> _known = {};
  bool _open = false;
  int _active = 0;
  int _request = 0;
  bool _loading = false;
  bool _failed = false;

  @override
  void didUpdateWidget(FmsSelect2<T> old) {
    super.didUpdateWidget(old);
    if (!listEquals(widget.selected, old.selected)) {
      _selected = [...widget.selected];
    }
    if (widget.onSearch == null) _options = widget.options;
  }

  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  List<FmsSelectOption<T>> get _shown {
    if (widget.onSearch != null) return _options;
    final String query = _find.text.trim().toLowerCase();
    return [
      for (final FmsSelectOption<T> option in _options)
        if (option.label.toLowerCase().contains(query)) option,
    ];
  }

  bool get _canCreate {
    final String text = _find.text.trim();
    return widget.onCreate != null &&
        text.isNotEmpty &&
        !_options.any(
          (FmsSelectOption<T> o) => o.label.toLowerCase() == text.toLowerCase(),
        );
  }

  void _toggle(bool open) {
    setState(() {
      _open = open;
      _active = 0;
      _find.clear();
    });
    if (open && widget.onSearch != null) _search('');
  }

  Future<void> _search(String query) async {
    setState(() => _active = 0);
    if (widget.onSearch == null) return;
    final int mine = ++_request;
    setState(() {
      _loading = true;
      _failed = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (mine != _request) return; // a newer keystroke took over
    List<FmsSelectOption<T>>? found;
    try {
      found = await widget.onSearch!(query);
    } on Object {
      found = null;
    }
    if (!mounted || mine != _request) return;
    setState(() {
      _loading = false;
      _failed = found == null;
      _options = found ?? const [];
    });
  }

  void _pick(FmsSelectOption<T> option) {
    _known[option.value] = option;
    setState(() {
      if (!widget.multiple) {
        _selected = [option.value];
        _open = false;
      } else if (!_selected.remove(option.value)) {
        _selected.add(option.value);
      }
    });
    widget.onChanged([..._selected]);
  }

  void _create() {
    final FmsSelectOption<T> option = widget.onCreate!(_find.text.trim());
    if (widget.onSearch == null) _options = [..._options, option];
    _find.clear();
    _pick(option);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final List<FmsSelectOption<T>> shown = _shown;
    final int count = shown.length + (_canCreate ? 1 : 0);
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace &&
        _find.text.isEmpty &&
        widget.multiple &&
        _selected.isNotEmpty) {
      setState(() => _selected.removeLast());
      widget.onChanged([..._selected]);
      return KeyEventResult.handled;
    }
    if (count == 0) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.enter) {
      _active < shown.length ? _pick(shown[_active]) : _create();
      return KeyEventResult.handled;
    }
    final int step = key == LogicalKeyboardKey.arrowDown
        ? 1
        : key == LogicalKeyboardKey.arrowUp
        ? -1
        : 0;
    if (step == 0) return KeyEventResult.ignored;
    setState(() => _active = (_active + step) % count);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? row = _activeKey.currentContext;
      if (row != null) Scrollable.ensureVisible(row, alignment: 0.5);
    });
    return KeyEventResult.handled;
  }

  Widget _panel(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<FmsSelectOption<T>> shown = _shown;
    final String query = _find.text.trim();
    Widget note(String text) => Padding(
      padding: const EdgeInsets.all(12),
      child: Text(text, style: TextStyle(color: c.onSurfaceVariant)),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Focus(
          onKeyEvent: _key,
          skipTraversal: true,
          canRequestFocus: false,
          child: FmsFindField(
            controller: _find,
            autofocus: true,
            hint: _fms.say('Cari', 'Search'),
            onChanged: _search,
          ),
        ),
        const SizedBox(height: 6),
        if (_loading)
          LinearProgressIndicator(
            minHeight: 2,
            color: c.primary,
            backgroundColor: c.outlineVariant,
          ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 248),
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: [
              for (int i = 0; i < shown.length; i++) ...[
                if (shown[i].group != null &&
                    (i == 0 || shown[i].group != shown[i - 1].group))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
                    child: Text(
                      shown[i].group!,
                      style: TextStyle(
                        color: c.onSurfaceVariant,
                        fontSize: _fms.text - 3,
                        fontWeight: _fms.semi,
                      ),
                    ),
                  ),
                ColoredBox(
                  key: i == _active ? _activeKey : null,
                  color: Colors.transparent,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(_fms.buttonRadius),
                      color: i == _active ? c.surfaceContainerHighest : null,
                    ),
                    child: FmsRow(
                      onTap: () => _pick(shown[i]),
                      trailing: AnimatedScale(
                        scale: _selected.contains(shown[i].value) ? 1 : 0,
                        duration: _fms.duration,
                        curve: _fms.spring,
                        child: Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: c.onPrimaryContainer,
                        ),
                      ),
                      child: FmsMatch(shown[i].label, query),
                    ),
                  ),
                ),
              ],
              if (_canCreate)
                FmsRow(
                  onTap: _create,
                  leading: Icon(
                    Icons.add_rounded,
                    size: 20,
                    color: c.onPrimaryContainer,
                  ),
                  child: Text(_fms.say('Tambah "$query"', 'Add "$query"')),
                )
              else if (_failed)
                note(
                  _fms.say(
                    'Pilihan gagal dimuat. Coba ketik lagi.',
                    'Could not load the options. Type again to retry.',
                  ),
                )
              else if (shown.isEmpty && !_loading)
                note(
                  _fms.say(
                    'Tidak ada yang cocok dengan "$query".',
                    'Nothing matches "$query".',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    for (final FmsSelectOption<T> option in widget.options) {
      _known.putIfAbsent(option.value, () => option);
    }
    String name(T value) => _known[value]?.label ?? '$value';
    return FmsFieldBox(
      label: widget.label,
      active: _open,
      radius: widget.radius,
      onTap: () => _toggle(!_open),
      padding: widget.multiple && _selected.isNotEmpty
          ? const EdgeInsets.fromLTRB(8, 6, 10, 6)
          : null,
      wrap: (Widget box) => FmsPopover(
        open: _open,
        onClose: () => _toggle(false),
        panel: _panel,
        child: box,
      ),
      child: Row(
        children: [
          Expanded(
            child: _selected.isEmpty
                ? Text(
                    widget.hint ?? _fms.say('Pilih', 'Choose'),
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.text,
                    ),
                  )
                : widget.multiple
                ? Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final T value in _selected)
                        FmsTag(
                          name(value),
                          key: ValueKey<T>(value),
                          onRemove: () {
                            setState(() => _selected.remove(value));
                            widget.onChanged([..._selected]);
                          },
                        ),
                    ],
                  )
                : Text(
                    name(_selected.first),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FmsPlainInput.styleOf(context),
                  ),
          ),
          AnimatedRotation(
            turns: _open ? 0.5 : 0,
            duration: _fms.duration,
            curve: _fms.spring,
            child: Icon(
              Icons.expand_more_rounded,
              size: _fms.by(24, 20),
              color: c.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
