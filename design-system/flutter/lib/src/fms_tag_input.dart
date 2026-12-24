import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Mengetik banyak kata pendek tanpa pindah kolom.
class FmsTagInput extends StatefulWidget {
  const FmsTagInput({
    super.key,
    this.label,
    this.hint,
    this.values = const [],
    required this.onChanged,
    this.max,
    this.validator,
    this.radius,
  });

  final String? label;
  final String? hint;

  /// Isi awal.
  final List<String> values;
  final ValueChanged<List<String>> onChanged;

  /// Jumlah tag paling banyak.
  final int? max;

  /// Mengembalikan pesan galat, atau null kalau tag-nya boleh dipakai.
  final String? Function(String tag)? validator;
  final double? radius;

  @override
  State<FmsTagInput> createState() => _FmsTagInputState();
}

class _FmsTagInputState extends State<FmsTagInput> {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  late final List<String> _tags = [...widget.values];
  Timer? _calm;
  String? _twin; // the tag that was typed again
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _add(_text.text);
      setState(() {});
    });
  }

  @override
  void dispose() {
    _calm?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add(String typed) {
    bool changed = false;
    String? error;
    String left = '';
    for (final String part in typed.split(RegExp(r'[,;\n]'))) {
      final String tag = part.trim();
      if (tag.isEmpty) continue;
      final int twin = _tags.indexWhere(
        (String t) => t.toLowerCase() == tag.toLowerCase(),
      );
      if (twin >= 0) {
        _twin = _tags[twin];
        _calm?.cancel();
        _calm = Timer(
          const Duration(milliseconds: 700),
          () => setState(() => _twin = null),
        );
        continue;
      }
      error = widget.max != null && _tags.length >= widget.max!
          ? _fms.say(
              'Paling banyak ${widget.max} tag.',
              'At most ${widget.max} tags.',
            )
          : widget.validator?.call(tag);
      if (error != null) {
        left = tag;
        break;
      }
      _tags.add(tag);
      changed = true;
    }
    _text.value = TextEditingValue(
      text: left,
      selection: TextSelection.collapsed(offset: left.length),
    );
    setState(() => _error = error);
    if (changed) widget.onChanged([..._tags]);
  }

  void _remove(String tag) {
    setState(() {
      _tags.remove(tag);
      _error = null;
    });
    widget.onChanged([..._tags]);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final bool erase =
        event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _text.text.isEmpty &&
        _tags.isNotEmpty;
    if (!erase) return KeyEventResult.ignored;
    _remove(_tags.last);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return FmsFieldBox(
      label: widget.label,
      error: _error,
      active: _focus.hasFocus,
      radius: widget.radius,
      padding: EdgeInsets.fromLTRB(
        _tags.isEmpty ? _fms.fieldPad : 8,
        _fms.by(8, 5),
        8,
        _fms.by(8, 5),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final String tag in _tags)
            FmsTag(
              tag,
              key: ValueKey<String>(tag),
              flash: tag == _twin,
              onRemove: () => _remove(tag),
            ),
          Container(
            constraints: const BoxConstraints(minWidth: 120),
            height: _fms.chipHeight - _fms.by(8, 4),
            alignment: AlignmentDirectional.centerStart,
            child: IntrinsicWidth(
              child: Focus(
                onKeyEvent: _key,
                canRequestFocus: false,
                skipTraversal: true,
                child: FmsPlainInput(
                  controller: _text,
                  focusNode: _focus,
                  label: widget.label,
                  hint: widget.hint,
                  onChanged: (String value) {
                    if (value.contains(RegExp(r'[,;\n]'))) _add(value);
                  },
                  onSubmitted: () {
                    _add(_text.text);
                    _focus.requestFocus();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
