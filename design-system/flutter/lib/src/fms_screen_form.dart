import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Isi form di [FmsFormScreen].
@immutable
class FmsProductDraft {
  const FmsProductDraft({
    this.name = '',
    this.kind = '',
    this.price = 0,
    this.note = '',
    this.takeaway = true,
    this.featured = false,
  });

  final String name;
  final String kind;
  final int price;
  final String note;
  final bool takeaway;
  final bool featured;
}

/// Halaman tambah data dengan pratinjau yang terisi sambil diketik.
class FmsFormScreen extends StatefulWidget {
  const FmsFormScreen({
    super.key,
    required this.title,
    required this.kinds,
    required this.onSave,
    this.message = '',
  });

  final String title;
  final String message;

  /// Pilihan kategori.
  final List<String> kinds;

  /// Lempar galat kalau gagal, isinya tidak hilang.
  final Future<void> Function(FmsProductDraft menu) onSave;

  @override
  State<FmsFormScreen> createState() => _FmsFormScreenState();
}

class _FmsFormScreenState extends State<FmsFormScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _price = TextEditingController();
  final TextEditingController _note = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _priceFocus = FocusNode();
  String _kind = '';
  bool _takeaway = true;
  bool _featured = false;
  bool _checked = false;
  bool _dirty = false;
  bool _busy = false;
  String _status = '';
  bool _good = false;

  int get _amount =>
      int.tryParse(_price.text.replaceAll(RegExp(r'\D'), '')) ?? 0;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _note.dispose();
    _nameFocus.dispose();
    _priceFocus.dispose();
    super.dispose();
  }

  void _change([VoidCallback? change]) => setState(() {
    change?.call();
    _dirty = true;
    _good = false;
    _status = FmsTokens.of(context).say('Belum disimpan', 'Not saved yet');
  });

  void _clear() => setState(() {
    for (final TextEditingController t in [_name, _price, _note]) {
      t.clear();
    }
    _kind = '';
    _takeaway = true;
    _featured = false;
    _checked = _dirty = _good = false;
    _status = '';
  });

  Future<void> _save() async {
    final FmsTokens fms = FmsTokens.of(context);
    final int missing = [
      _name.text.trim().isEmpty,
      _kind.isEmpty,
      _amount == 0,
    ].where((bool m) => m).length;
    setState(() => _checked = true);
    if (missing > 0) {
      setState(() {
        _good = false;
        _status = fms.say('$missing perlu dicek', '$missing to check');
      });
      if (_name.text.trim().isEmpty) {
        _nameFocus.requestFocus();
      } else if (_kind.isNotEmpty) {
        _priceFocus.requestFocus();
      }
      return;
    }
    setState(() {
      _busy = true;
      _status = fms.say('Menyimpan', 'Saving');
    });
    String result;
    bool good = true;
    try {
      await widget.onSave(
        FmsProductDraft(
          name: _name.text.trim(),
          kind: _kind,
          price: _amount,
          note: _note.text.trim(),
          takeaway: _takeaway,
          featured: _featured,
        ),
      );
      result = fms.say('Tersimpan', 'Saved');
    } on Object {
      good = false;
      result = fms.say('Gagal menyimpan. Coba lagi.', 'Could not save.');
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _good = good;
      _dirty = !good;
      _status = result;
    });
  }

  TextEditingValue _money(TextEditingValue old, TextEditingValue now) {
    final String digits = now.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return TextEditingValue.empty;
    final String text = FmsTokens.of(context)
        .number(int.parse(digits.length > 9 ? digits.substring(0, 9) : digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return ColoredBox(
      color: c.surface,
      child: SafeArea(
        child: PopScope(
          canPop: !_dirty,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) {
              final bool wide = box.maxWidth >= 660;
              final Widget fields = _fields(context);
              final Widget card = _preview(context, wide);
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(wide ? 30 : 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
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
                          ),
                          if (widget.message.isNotEmpty)
                            Text(
                              widget.message,
                              style: TextStyle(
                                color: c.onSurfaceVariant,
                                fontSize: fms.by(fms.text, fms.text - 1),
                                height: 1.5,
                              ),
                            ),
                          const SizedBox(height: 22),
                          if (wide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 36,
                              children: [
                                Expanded(flex: 3, child: fields),
                                Expanded(flex: 2, child: card),
                              ],
                            )
                          else ...[
                            fields,
                            const SizedBox(height: 22),
                            card,
                          ],
                        ],
                      ),
                    ),
                  ),
                  _bar(context, wide),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _fields(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    String? missing(bool empty, String id, String en) =>
        _checked && empty ? fms.say(id, en) : null;
    Widget check(String label, bool value, ValueChanged<bool> onChanged) =>
        MergeSemantics(
          child: InkWell(
            onTap: () => onChanged(!value),
            borderRadius: BorderRadius.circular(fms.radius),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                spacing: 11,
                children: [
                  FmsTick(value: value),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: fms.by(fms.text, fms.text - 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: fms.by(16, 13),
      children: [
        FmsFieldBox(
          label: fms.say('Nama', 'Name'),
          error: missing(
            _name.text.trim().isEmpty,
            'Isi nama produknya.',
            'Enter a name.',
          ),
          onTap: _nameFocus.requestFocus,
          child: FmsPlainInput(
            controller: _name,
            focusNode: _nameFocus,
            label: fms.say('Nama', 'Name'),
            hint: fms.say('Misalnya kaos polos', 'For example rib soup'),
            onChanged: (_) => _change(),
          ),
        ),
        FmsFieldBox(
          label: fms.say('Kategori', 'Category'),
          error: missing(
            _kind.isEmpty,
            'Pilih kategorinya.',
            'Pick a category.',
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _kind.isEmpty ? null : _kind,
              isExpanded: true,
              isDense: true,
              borderRadius: BorderRadius.circular(fms.radius),
              hint: Text(fms.say('Pilih kategori', 'Pick a category')),
              style: FmsPlainInput.styleOf(context),
              onChanged: (String? k) => _change(() => _kind = k ?? ''),
              items: [
                for (final String k in widget.kinds)
                  DropdownMenuItem<String>(value: k, child: Text(k)),
              ],
            ),
          ),
        ),
        FmsFieldBox(
          label: fms.say('Harga', 'Price'),
          error: missing(_amount == 0, 'Isi harganya.', 'Enter a price.'),
          onTap: _priceFocus.requestFocus,
          child: Row(
            spacing: 8,
            children: [
              Text('Rp', style: TextStyle(color: c.onSurfaceVariant)),
              Expanded(
                child: FmsPlainInput(
                  controller: _price,
                  focusNode: _priceFocus,
                  label: fms.say('Harga', 'Price'),
                  hint: '0',
                  keyboardType: TextInputType.number,
                  formatters: [TextInputFormatter.withFunction(_money)],
                  onChanged: (_) => _change(),
                ),
              ),
            ],
          ),
        ),
        FmsFieldBox(
          label: fms.say('Penjelasan singkat', 'Short description'),
          helper: '${_note.text.length}/90',
          child: FmsPlainInput(
            controller: _note,
            label: fms.say('Penjelasan singkat', 'Short description'),
            hint: fms.say(
              'Bahan, ukuran, atau isinya',
              'Taste, contents, or how spicy',
            ),
            lines: 2,
            formatters: [LengthLimitingTextInputFormatter(90)],
            onChanged: (_) => _change(),
          ),
        ),
        Column(
          children: [
            check(
              fms.say('Bisa dikirim', 'Takeaway'),
              _takeaway,
              (bool v) => _change(() => _takeaway = v),
            ),
            check(
              fms.say('Tampilkan paling atas', 'Show at the top'),
              _featured,
              (bool v) => _change(() => _featured = v),
            ),
          ],
        ),
      ],
    );
  }

  /// The customer's side of the form, filled in while typing.
  Widget _preview(BuildContext context, bool wide) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final int kind = widget.kinds.indexOf(_kind);
    const List<(Color, Color)> looks = [
      (Color(0xFFF4C65A), Color(0xFFC98324)),
      (Color(0xFFE8806A), Color(0xFF7A3B2E)),
      (Color(0xFF8CCBD9), Color(0xFFA8652F)),
      (Color(0xFFB6CF8A), Color(0xFFD59A3A)),
    ];
    final (Color back, Color food) = kind < 0
        ? (
            fms.by(c.primary, c.surfaceContainerHighest),
            const Color(0xFF8A5A2B),
          )
        : looks[kind % looks.length];
    final double size = wide ? 116 : 66;
    final Widget plate = AnimatedContainer(
      duration: fms.time(300),
      width: wide ? double.infinity : 92,
      height: wide ? 150 : 92,
      decoration: BoxDecoration(
        color: back,
        borderRadius: BorderRadius.circular(fms.boxRadius * 0.6),
      ),
      child: Center(
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(color: const Color(0x12000000), width: 7),
          ),
          // The food turns a little with every letter of its name.
          child: AnimatedRotation(
            duration: fms.time(450),
            curve: fms.spring,
            turns: _name.text.length / 15,
            child: AnimatedContainer(
              duration: fms.time(300),
              width: size * 0.56,
              height: size * 0.5,
              decoration: BoxDecoration(
                color: food,
                borderRadius: BorderRadius.circular(size * 0.22),
              ),
            ),
          ),
        ),
      ),
    );
    final String name = _name.text.trim();
    final String note = _note.text.trim();
    TextStyle strong(bool empty) => TextStyle(
      color: empty ? c.onSurfaceVariant : c.onSurface,
      fontSize: fms.text,
      fontWeight: empty ? FontWeight.w400 : fms.bold,
    );
    final Widget words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: Text(
                name.isEmpty ? fms.say('Nama produk', 'Menu name') : name,
                style: strong(name.isEmpty),
              ),
            ),
            Text('Rp ${fms.number(_amount)}', style: strong(_amount == 0)),
          ],
        ),
        Text(
          note.isEmpty
              ? fms.say('Penjelasan singkat', 'Short description')
              : note,
          style: TextStyle(
            color: c.onSurfaceVariant,
            fontSize: fms.text - 2,
            height: 1.5,
          ),
        ),
        if (_takeaway)
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
            decoration: BoxDecoration(
              color: fms.by(c.surface, c.surfaceContainerHighest),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              fms.say('Bisa dikirim', 'Takeaway'),
              style: TextStyle(color: c.onSurface, fontSize: fms.text - 3),
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          fms.say('Yang dilihat pelanggan', 'What customers see'),
          style: TextStyle(color: c.onSurfaceVariant, fontSize: fms.text - 1),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: fms.by(c.surfaceContainerHighest, c.surface),
            borderRadius: BorderRadius.circular(fms.boxRadius),
            border: fms.corporate ? Border.all(color: c.outlineVariant) : null,
          ),
          child: wide
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [plate, words],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 14,
                  children: [
                    plate,
                    Expanded(child: words),
                  ],
                ),
        ),
      ],
    );
  }

  /// Stays within reach and says whether anything still has to be saved.
  Widget _bar(BuildContext context, bool wide) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: wide ? 30 : 16, vertical: 10),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.outlineVariant)),
      ),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                _status,
                style: TextStyle(
                  color: _good ? FmsTone.ok.of(c) : c.onSurfaceVariant,
                  fontSize: fms.text - 2,
                  fontWeight: _good ? fms.semi : FontWeight.w400,
                  height: 1.3,
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: _busy ? null : _clear,
            style: TextButton.styleFrom(
              minimumSize: Size(0, fms.buttonHeight),
              foregroundColor: c.onSurface,
              textStyle: TextStyle(
                fontSize: fms.by(fms.text, fms.text - 1),
                fontWeight: fms.bold,
              ),
            ),
            child: Text(fms.say('Kosongkan', 'Clear')),
          ),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(fms.say('Simpan', 'Save')),
          ),
        ],
      ),
    );
  }
}
