import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu saran di [FmsAutocomplete].
@immutable
class FmsSuggestion {
  const FmsSuggestion(this.value, [this.note]);

  final String value;

  /// Keterangan kecil yang ikut dicari, misalnya nomor HP.
  final String? note;
}

/// Kolom teks bebas dengan saran. Tab melengkapi sisa katanya.
class FmsAutocomplete extends StatefulWidget {
  const FmsAutocomplete({
    super.key,
    this.label,
    this.hint,
    required this.suggestions,
    this.controller,
    this.onChanged,
    this.onPicked,
    this.radius,
  });

  final String? label;
  final String? hint;
  final List<FmsSuggestion> suggestions;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<FmsSuggestion>? onPicked;
  final double? radius;

  @override
  State<FmsAutocomplete> createState() => _FmsAutocompleteState();
}

class _FmsAutocompleteState extends State<FmsAutocomplete> {
  FmsTokens get _fms => FmsTokens.of(context);

  late final TextEditingController _text =
      widget.controller ?? TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _open = false;
  int _active = -1;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    if (widget.controller == null) _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<FmsSuggestion> get _found {
    final String query = _text.text.trim().toLowerCase();
    if (query.isEmpty) return const [];
    bool starts(FmsSuggestion s) => s.value.toLowerCase().startsWith(query);
    final List<FmsSuggestion> hits = [
      for (final FmsSuggestion s in widget.suggestions)
        if ('${s.value} ${s.note ?? ''}'.toLowerCase().contains(query)) s,
    ];
    // Names that start with the typed text come first.
    return [
      ...hits.where(starts),
      ...hits.where((FmsSuggestion s) => !starts(s)),
    ].take(6).toList();
  }

  /// The rest of the best match, shown in grey behind the typed text.
  String get _rest {
    final List<FmsSuggestion> found = _found;
    final String typed = _text.text;
    if (!_focus.hasFocus || found.isEmpty) return '';
    final String best = found.first.value;
    return best.toLowerCase().startsWith(typed.toLowerCase())
        ? best.substring(typed.length)
        : '';
  }

  void _pick(FmsSuggestion item) {
    _text.value = TextEditingValue(
      text: item.value,
      selection: TextSelection.collapsed(offset: item.value.length),
    );
    setState(() {
      _open = false;
      _active = -1;
    });
    widget.onChanged?.call(item.value);
    widget.onPicked?.call(item);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final List<FmsSuggestion> found = _found;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.tab && _rest.isNotEmpty) {
      _pick(found.first);
      return KeyEventResult.handled;
    }
    if (!_open || found.isEmpty) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.enter && _active >= 0) {
      _pick(found[_active]);
      return KeyEventResult.handled;
    }
    final int step = key == LogicalKeyboardKey.arrowDown
        ? 1
        : key == LogicalKeyboardKey.arrowUp
        ? -1
        : 0;
    if (step == 0) return KeyEventResult.ignored;
    setState(
      () => _active = _active < 0 && step < 0
          ? found.length - 1
          : (_active + step) % found.length,
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<FmsSuggestion> found = _found;
    final TextStyle style = FmsPlainInput.styleOf(context);
    return FmsFieldBox(
      label: widget.label,
      active: _focus.hasFocus,
      radius: widget.radius,
      wrap: (Widget box) => FmsPopover(
        open: _open && found.isNotEmpty,
        onClose: () => setState(() => _open = false),
        panel: (BuildContext context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < found.length; i++)
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_fms.buttonRadius),
                  color: i == _active ? c.surfaceContainerHighest : null,
                ),
                child: FmsRow(
                  onTap: () => _pick(found[i]),
                  trailing: found[i].note == null
                      ? null
                      : Text(
                          found[i].note!,
                          style: TextStyle(
                            color: c.onSurfaceVariant,
                            fontSize: _fms.text - 2,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                  child: FmsMatch(found[i].value, _text.text.trim()),
                ),
              ),
          ],
        ),
        child: box,
      ),
      child: Stack(
        children: [
          ExcludeSemantics(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: _text.text,
                    style: const TextStyle(color: Colors.transparent),
                  ),
                  TextSpan(
                    text: _rest,
                    style: TextStyle(
                      color: c.onSurfaceVariant.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: Theme.of(context).textTheme.bodyLarge?.merge(style),
            ),
          ),
          Focus(
            onKeyEvent: _key,
            canRequestFocus: false,
            skipTraversal: true,
            child: FmsPlainInput(
              controller: _text,
              focusNode: _focus,
              label: widget.label,
              hint: widget.hint,
              onChanged: (String value) {
                setState(() {
                  _open = true;
                  _active = -1;
                });
                widget.onChanged?.call(value);
              },
            ),
          ),
        ],
      ),
    );
  }
}
