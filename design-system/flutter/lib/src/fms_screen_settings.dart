import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

enum _SettingKind { toggle, choice, level }

/// Satu pengaturan di [FmsSettingGroup].
@immutable
class FmsSetting {
  /// Sakelar hidup atau mati.
  const FmsSetting.toggle(
    this.name,
    this.label, {
    bool value = false,
    this.note,
    this.needs,
  }) : _kind = _SettingKind.toggle,
       initial = value,
       choices = const [],
       max = 1;

  /// Satu pilihan dari daftar.
  const FmsSetting.choice(
    this.name,
    this.label, {
    required this.choices,
    required String value,
    this.note,
    this.needs,
  }) : _kind = _SettingKind.choice,
       initial = value,
       max = 1;

  /// Angka 1 sampai [max].
  const FmsSetting.level(
    this.name,
    this.label, {
    int value = 1,
    this.max = 10,
    this.note,
    this.needs,
  }) : _kind = _SettingKind.level,
       initial = value,
       choices = const [];

  final String name;
  final String label;
  final String? note;

  /// Nama sakelar yang harus aktif lebih dulu.
  final String? needs;
  final Object initial;
  final List<String> choices;
  final int max;
  final _SettingKind _kind;
}

/// Beberapa pengaturan dengan satu judul.
@immutable
class FmsSettingGroup {
  const FmsSettingGroup(this.title, this.settings);

  final String title;
  final List<FmsSetting> settings;
}

/// Pengaturan yang tersimpan sendiri setiap diubah.
class FmsSettingsScreen extends StatefulWidget {
  const FmsSettingsScreen({
    super.key,
    required this.title,
    required this.groups,
    required this.onChanged,
    this.onDelete,
    this.deleteWord = '',
  });

  final String title;
  final List<FmsSettingGroup> groups;

  /// Simpan nilainya. Kembalikan false untuk membatalkan.
  final Future<bool> Function(String name, Object value) onChanged;
  final VoidCallback? onDelete;

  /// Kata yang harus diketik sebelum menghapus.
  final String deleteWord;

  @override
  State<FmsSettingsScreen> createState() => _FmsSettingsScreenState();
}

class _FmsSettingsScreenState extends State<FmsSettingsScreen> {
  late final Map<String, Object> _values = {
    for (final FmsSettingGroup g in widget.groups)
      for (final FmsSetting s in g.settings) s.name: s.initial,
  };
  late final List<GlobalKey> _keys = [
    for (int i = 0; i <= widget.groups.length; i++) GlobalKey(),
  ];
  final TextEditingController _word = TextEditingController();
  int _at = 0;
  String _saved = '';
  bool _deleting = false;

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  Future<void> _set(String name, Object value) async {
    final Object before = _values[name]!;
    setState(() => _values[name] = value);
    final bool kept = await widget.onChanged(name, value);
    if (!mounted) return;
    setState(() {
      if (!kept) _values[name] = before; // refused: back to how it was
      _saved = kept ? name : '';
    });
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (mounted && _saved == name) setState(() => _saved = '');
  }

  void _go(int i) {
    setState(() => _at = i);
    Scrollable.ensureVisible(
      _keys[i].currentContext!,
      duration: FmsTokens.of(context).time(380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<String> titles = [
      for (final FmsSettingGroup g in widget.groups) g.title,
      if (widget.onDelete != null) fms.say('Akun', 'Account'),
    ];
    Widget link(int i, bool wide) => Semantics(
      selected: i == _at,
      button: true,
      child: Material(
        color: i == _at ? c.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(fms.buttonRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _go(i),
          child: Container(
            width: wide ? double.infinity : null,
            height: fms.buttonHeight - fms.by(10, 6),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: 1,
              child: Text(
                titles[i],
                style: TextStyle(
                  color: i == _at ? c.onPrimaryContainer : c.onSurfaceVariant,
                  fontSize: fms.by(fms.text, fms.text - 1),
                  fontWeight: i == _at
                      ? fms.semi
                      : fms.by(fms.semi, FontWeight.w400),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final Widget title = Semantics(
      header: true,
      child: Text(
        widget.title,
        style: TextStyle(
          color: c.onSurface,
          fontSize: fms.text * fms.by(1.6, 1.35),
          letterSpacing: -0.4,
          fontWeight: fms.by(fms.heavy, fms.semi),
        ),
      ),
    );
    final Widget groups = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 26,
      children: [
        for (int i = 0; i < widget.groups.length; i++)
          _group(context, i, widget.groups[i]),
        if (widget.onDelete != null)
          Column(
            key: _keys[widget.groups.length],
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_heading(context, titles.last), _delete(context)],
          ),
      ],
    );
    return ColoredBox(
      color: c.surface,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) =>
              box.maxWidth >= 660
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(32, 28, 32, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 18,
                    children: [
                      title,
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 36,
                          children: [
                            SizedBox(
                              width: 180,
                              child: Column(
                                children: [
                                  for (int i = 0; i < titles.length; i++)
                                    link(i, true),
                                ],
                              ),
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.only(bottom: 60),
                                child: Align(
                                  alignment: Alignment.topLeft,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 640,
                                    ),
                                    child: groups,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
                      child: title,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: c.outlineVariant),
                        ),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: Row(
                          spacing: 2,
                          children: [
                            for (int i = 0; i < titles.length; i++)
                              link(i, false),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                        child: groups,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, String text) {
    final FmsTokens fms = FmsTokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: fms.text + fms.by(3, 0),
            fontWeight: fms.by(fms.heavy, fms.semi),
          ),
        ),
      ),
    );
  }

  Widget _group(BuildContext context, int i, FmsSettingGroup group) => Column(
    key: _keys[i],
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _heading(context, group.title),
      for (int n = 0; n < group.settings.length; n++)
        _row(context, group.settings[n], first: n == 0),
    ],
  );

  Widget _row(BuildContext context, FmsSetting s, {required bool first}) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    // A setting that depends on another one switches off together with it.
    final bool on = s.needs == null || _values[s.needs] == true;
    final Object value = _values[s.name]!;
    final Widget control = switch (s._kind) {
      _SettingKind.toggle => Switch(
        value: value as bool,
        onChanged: on ? (bool v) => _set(s.name, v) : null,
      ),
      _SettingKind.choice => DropdownButtonHideUnderline(
        child: Container(
          height: fms.buttonHeight - 4,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: fms.field(c),
            borderRadius: BorderRadius.circular(fms.fieldRadius),
            border: fms.outlined ? Border.all(color: fms.edge(c)) : null,
          ),
          child: DropdownButton<String>(
            value: value as String,
            borderRadius: BorderRadius.circular(fms.radius),
            style: FmsPlainInput.styleOf(context)
                .copyWith(fontWeight: FontWeight.w400),
            onChanged: on ? (String? v) => _set(s.name, v!) : null,
            items: [
              for (final String choice in s.choices)
                DropdownMenuItem<String>(value: choice, child: Text(choice)),
            ],
          ),
        ),
      ),
      _SettingKind.level => SizedBox(
        width: 172,
        child: Slider(
          value: (value as int).toDouble(),
          min: 1,
          max: s.max.toDouble(),
          divisions: s.max - 1,
          label: '$value',
          onChanged: on
              ? (double v) => setState(() => _values[s.name] = v.round())
              : null,
          onChangeEnd: (double v) => _set(s.name, v.round()),
        ),
      ),
    };
    return AnimatedOpacity(
      duration: fms.time(200),
      opacity: on ? 1 : 0.45,
      child: InkWell(
        onTap: on && s._kind == _SettingKind.toggle
            ? () => _set(s.name, !(value as bool))
            : null,
        child: Container(
          constraints: BoxConstraints(minHeight: fms.cellHeight + 10),
          padding: EdgeInsets.only(
            left: s.needs == null ? 0 : 18,
            top: 8,
            bottom: 8,
          ),
          decoration: BoxDecoration(
            border: first
                ? null
                : Border(top: BorderSide(color: c.outlineVariant)),
          ),
          child: Row(
            spacing: 16,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.label,
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: fms.by(fms.text, fms.text - 1),
                        fontWeight: fms.by(fms.semi, FontWeight.w400),
                      ),
                    ),
                    if (s.note != null)
                      Text(
                        s.note!,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: fms.text - 2,
                          height: 1.5,
                        ),
                      ),
                  ],
                ),
              ),
              // Saved: a word at the row itself.
              Semantics(
                liveRegion: true,
                child: AnimatedOpacity(
                  duration: fms.time(200),
                  opacity: _saved == s.name ? 1 : 0,
                  child: Text(
                    _saved == s.name ? fms.say('Tersimpan', 'Saved') : '',
                    style: TextStyle(
                      color: FmsTone.ok.of(c),
                      fontSize: 12,
                      fontWeight: fms.semi,
                    ),
                  ),
                ),
              ),
              control,
            ],
          ),
        ),
      ),
    );
  }

  /// Deleting asks for the name, typed out.
  Widget _delete(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool right = _word.text.trim() == widget.deleteWord;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Text(
          fms.say(
            'Semua pesanan dan laporan ikut terhapus dan tidak bisa '
                'dikembalikan.',
            'All orders and reports are deleted too and cannot be restored.',
          ),
          style: TextStyle(
            color: c.onSurfaceVariant,
            fontSize: fms.text - 1,
            height: 1.5,
          ),
        ),
        if (_deleting)
          FmsFieldBox(
            active: true,
            child: FmsPlainInput(
              controller: _word,
              autofocus: true,
              hint: fms.say(
                'Ketik ${widget.deleteWord} untuk melanjutkan',
                'Type ${widget.deleteWord} to confirm',
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        Row(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: !_deleting
                  ? () => setState(() => _deleting = true)
                  : right
                  ? () {
                      setState(() => _deleting = false);
                      _word.clear();
                      widget.onDelete!();
                    }
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: _deleting ? c.error : FmsTone.bad.fill(c),
                foregroundColor: _deleting ? c.surface : c.error,
              ),
              child: Text(fms.say('Hapus', 'Delete')),
            ),
            if (_deleting)
              FmsTextTap(
                fms.say('Batal', 'Cancel'),
                onTap: () => setState(() {
                  _deleting = false;
                  _word.clear();
                }),
              ),
          ],
        ),
      ],
    );
  }
}
