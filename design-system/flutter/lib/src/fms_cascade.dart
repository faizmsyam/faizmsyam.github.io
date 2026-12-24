import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Pilihan bertingkat: setiap jawaban membuka tingkat berikutnya.
class FmsCascadeField extends StatefulWidget {
  const FmsCascadeField({
    super.key,
    this.label,
    required this.data,
    required this.levels,
    this.value = const [],
    required this.onChanged,
    this.radius,
  });

  final String? label;

  /// Map bertingkat. Tingkat terakhir berupa List<String>.
  final Map<String, Object> data;

  /// Judul tiap tingkat, misalnya Provinsi, Kota, Kecamatan.
  final List<String> levels;
  final List<String> value;

  /// Dipanggil setelah tingkat terakhir dipilih.
  final ValueChanged<List<String>> onChanged;
  final double? radius;

  @override
  State<FmsCascadeField> createState() => _FmsCascadeFieldState();
}

class _FmsCascadeFieldState extends State<FmsCascadeField> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _find = TextEditingController();
  late List<String> _value = widget.value;
  List<String> _path = const [];
  int _level = 0;
  int _dir = 1;
  bool _open = false;

  @override
  void didUpdateWidget(FmsCascadeField old) {
    super.didUpdateWidget(old);
    if (widget.value.join('/') != old.value.join('/')) _value = widget.value;
  }

  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  List<String> _options(int level) {
    Object? at = widget.data;
    for (final String step in _path.take(level)) {
      at = at is Map ? at[step] : null;
    }
    return switch (at) {
      final Map<Object?, Object?> map => [
        for (final Object? k in map.keys) '$k',
      ],
      final List<Object?> list => [for (final Object? x in list) '$x'],
      _ => const [],
    };
  }

  void _go(int level) => setState(() {
    _dir = level < _level ? -1 : 1;
    _level = level;
    _find.clear();
  });

  void _pick(String name) {
    _path = [..._path.take(_level), name];
    if (_level < widget.levels.length - 1) return _go(_level + 1);
    setState(() {
      _value = _path;
      _open = false;
    });
    widget.onChanged(_path);
  }

  Widget _panel(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String query = _find.text.trim();
    final List<String> options = [
      for (final String name in _options(_level))
        if (name.toLowerCase().contains(query.toLowerCase())) name,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (int i = 0; i < widget.levels.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == _level,
                  child: InkWell(
                    onTap: i <= _path.length ? () => _go(i) : null,
                    child: AnimatedContainer(
                      duration: _fms.time(260),
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: i == _level ? c.primary : c.outlineVariant,
                            width: i == _level ? _fms.by(3, 2) : _fms.line,
                          ),
                        ),
                      ),
                      child: Text(
                        i < _path.length ? _path[i] : widget.levels[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: i <= _path.length
                              ? c.onSurface
                              : c.onSurfaceVariant.withValues(alpha: 0.6),
                          fontSize: _fms.text - 2,
                          fontWeight: _fms.semi,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        FmsFindField(
          controller: _find,
          autofocus: true,
          hint:
              '${_fms.say('Cari', 'Search')} ${widget.levels[_level].toLowerCase()}',
          onChanged: (_) => setState(() {}),
          onSubmitted: () {
            if (options.isNotEmpty) _pick(options.first);
          },
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 200,
          child: ClipRect(
            child: AnimatedSwitcher(
              duration: _fms.time(280),
              transitionBuilder: (Widget child, Animation<double> a) =>
                  FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: Offset(
                              _fms.by(0.5, 0.08) *
                                  (child.key == ValueKey<int>(_level)
                                      ? _dir
                                      : -_dir),
                              0,
                            ),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(parent: a, curve: Curves.easeOut),
                          ),
                      child: child,
                    ),
                  ),
              child: ListView(
                key: ValueKey<int>(_level),
                padding: EdgeInsets.zero,
                children: [
                  for (final String name in options)
                    FmsRow(
                      selected: _path.length > _level && _path[_level] == name,
                      onTap: () => _pick(name),
                      child: FmsMatch(name, query),
                    ),
                  if (options.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _fms.say('Tidak ditemukan.', 'Not found.'),
                        style: TextStyle(color: c.onSurfaceVariant),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return FmsFieldBox(
      label: widget.label,
      active: _open,
      radius: widget.radius,
      padding: EdgeInsets.symmetric(horizontal: _fms.fieldPad, vertical: 8),
      onTap: () => setState(() {
        _open = !_open;
        _path = _value;
        _level = _value.isEmpty ? 0 : widget.levels.length - 1;
        _find.clear();
      }),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        onClose: () => setState(() => _open = false),
        panel: _panel,
        child: box,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _value.isEmpty
                  ? _fms.say('Pilih', 'Choose')
                  : _value.reversed.join(', '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: FmsPlainInput.styleOf(context).copyWith(height: 1.3),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.unfold_more_rounded,
            size: _fms.by(22, 18),
            color: c.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
