import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Teks yang berubah jadi kolom saat ditekan. Menunggu server saat menyimpan.
class FmsInlineEdit extends StatefulWidget {
  const FmsInlineEdit({
    super.key,
    required this.label,
    required this.value,
    required this.onSave,
    this.validator,
    this.keyboardType,
  });

  final String label;
  final String value;

  /// Menyimpan nilainya. Kalau melempar exception, kolomnya tetap terbuka.
  final Future<void> Function(String value) onSave;

  /// Mengembalikan pesan galat atau null.
  final String? Function(String value)? validator;
  final TextInputType? keyboardType;

  @override
  State<FmsInlineEdit> createState() => _FmsInlineEditState();
}

class _FmsInlineEditState extends State<FmsInlineEdit> {
  FmsTokens get _fms => FmsTokens.of(context);

  late String _saved = widget.value;
  late final TextEditingController _text = TextEditingController(text: _saved);
  final FocusNode _focus = FocusNode();
  bool _editing = false;
  bool _saving = false;
  bool _done = false;
  String? _error;

  @override
  void didUpdateWidget(FmsInlineEdit old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value && !_editing) _saved = widget.value;
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _edit() {
    setState(() {
      _editing = true;
      _error = null;
      _text.value = TextEditingValue(
        text: _saved,
        selection: TextSelection.collapsed(offset: _saved.length),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  void _undo() => setState(() {
    _editing = false;
    _error = null;
  });

  Future<void> _save() async {
    final String value = _text.text.trim();
    if (value == _saved) return _undo();
    final String? wrong =
        widget.validator?.call(value) ??
        (value.isEmpty
            ? _fms.say(
                'Bagian ini tidak boleh kosong.',
                'This cannot be empty.',
              )
            : null);
    if (wrong != null) return setState(() => _error = wrong);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(value);
      if (!mounted) return;
      setState(() {
        _saved = value;
        _editing = _saving = false;
        _done = true;
      });
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (mounted) setState(() => _done = false);
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _fms.say(
          'Belum tersimpan. Coba lagi.',
          'Not saved. Try again.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextStyle style = TextStyle(
      color: c.onSurface,
      fontSize: _fms.by(_fms.text + 1, _fms.text),
      fontWeight: _fms.by(_fms.bold, FontWeight.w400),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: c.outlineVariant, width: _fms.line),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: _fms.by(8, 6)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Text(
                widget.label,
                style: TextStyle(
                  color: c.onSurfaceVariant,
                  fontSize: _fms.text - 2,
                ),
              ),
            ),
            const SizedBox(height: 2),
            if (_editing)
              CallbackShortcuts(
                bindings: <ShortcutActivator, VoidCallback>{
                  const SingleActivator(LogicalKeyboardKey.escape): _undo,
                },
                child: FmsFieldBox(
                  error: _error,
                  active: true,
                  minHeight: _fms.buttonHeight - 4,
                  padding: const EdgeInsetsDirectional.only(start: 12, end: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Opacity(
                          opacity: _saving ? 0.5 : 1,
                          child: FmsPlainInput(
                            controller: _text,
                            focusNode: _focus,
                            label: widget.label,
                            style: style,
                            keyboardType: widget.keyboardType,
                            onSubmitted: _saving ? null : _save,
                          ),
                        ),
                      ),
                      if (_saving)
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: c.onPrimaryContainer,
                            ),
                          ),
                        )
                      else ...[
                        FmsIconTap(
                          Icons.close_rounded,
                          label: _fms.say('Batal', 'Cancel'),
                          size: _fms.buttonHeight - 10,
                          onTap: _undo,
                        ),
                        const SizedBox(width: 4),
                        FmsIconTap(
                          Icons.check_rounded,
                          label: _fms.say('Simpan', 'Save'),
                          size: _fms.buttonHeight - 10,
                          filled: true,
                          onTap: _save,
                        ),
                      ],
                    ],
                  ),
                ),
              )
            else
              Semantics(
                button: true,
                label: '${_fms.say('Ubah', 'Edit')} ${widget.label}, $_saved',
                excludeSemantics: true,
                child: InkWell(
                  onTap: _edit,
                  borderRadius: BorderRadius.circular(_fms.buttonRadius),
                  child: SizedBox(
                    height: _fms.buttonHeight - 4,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _saved,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: style,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: AnimatedSwitcher(
                            duration: _fms.time(260),
                            transitionBuilder: (
                              Widget child,
                              Animation<double> a,
                            ) => ScaleTransition(scale: a, child: child),
                            child: Icon(
                              _done ? Icons.check_rounded : Icons.edit_outlined,
                              key: ValueKey<bool>(_done),
                              size: _fms.by(20, 17),
                              color: _done
                                  ? const Color(0xFF16794A)
                                  : c.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
