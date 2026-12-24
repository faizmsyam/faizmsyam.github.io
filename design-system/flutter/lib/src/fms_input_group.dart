import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Kolom yang menyatu dengan teks tetap, pilihan, atau tombol di sisinya.
class FmsInputGroup extends StatefulWidget {
  const FmsInputGroup({
    super.key,
    this.label,
    this.hint,
    this.prefix,
    this.suffix,
    this.value = '',
    this.controller,
    this.onChanged,
    this.choices = const [],
    this.choice,
    this.onChoice,
    this.action,
    this.onAction,
    this.keyboardType,
    this.radius,
  });

  final String? label;
  final String? hint;
  final String? prefix;
  final String? suffix;
  final String value;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  /// Pilihan kecil di depan kolom, misalnya mata uang.
  final List<String> choices;
  final String? choice;
  final ValueChanged<String>? onChoice;

  /// Teks tombol di belakang kolom.
  final String? action;
  final ValueChanged<String>? onAction;
  final TextInputType? keyboardType;
  final double? radius;

  @override
  State<FmsInputGroup> createState() => _FmsInputGroupState();
}

class _FmsInputGroupState extends State<FmsInputGroup> {
  FmsTokens get _fms => FmsTokens.of(context);

  late final TextEditingController _text =
      widget.controller ?? TextEditingController(text: widget.value);
  final FocusNode _focus = FocusNode();
  late String? _choice = widget.choice ?? widget.choices.firstOrNull;
  bool _open = false;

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

  /// Fixed text at one side: plain in Global, a grey cell with a line in Corporate.
  Widget _side(Widget child, {bool first = false}) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final BorderSide line = BorderSide(color: _fms.edge(c), width: _fms.line);
    return Container(
      height: _fms.fieldHeight,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: _fms.by(0, 10)),
      decoration: _fms.outlined
          ? BoxDecoration(
              color: c.surfaceContainerHighest,
              border: BorderDirectional(
                end: first ? line : BorderSide.none,
                start: first ? BorderSide.none : line,
              ),
            )
          : null,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextStyle quiet = TextStyle(
      color: c.onSurfaceVariant,
      fontSize: _fms.text,
    );
    final double gap = _fms.outlined ? _fms.fieldPad : 4;
    return FmsFieldBox(
      label: widget.label,
      active: _focus.hasFocus || _open,
      radius: widget.radius,
      padding: EdgeInsetsDirectional.only(
        start: _fms.outlined && (widget.prefix != null || _choice != null)
            ? 0
            : _fms.fieldPad,
        end: widget.action != null
            ? 5
            : _fms.outlined && widget.suffix != null
            ? 0
            : _fms.fieldPad,
      ),
      child: Row(
        children: [
          if (widget.prefix != null)
            _side(Text(widget.prefix!, style: quiet), first: true),
          if (_choice != null)
            FmsPopover(
              open: _open,
              width: 120,
              onClose: () => setState(() => _open = false),
              panel: (BuildContext context) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final String name in widget.choices)
                    FmsRow(
                      selected: name == _choice,
                      onTap: () {
                        setState(() {
                          _choice = name;
                          _open = false;
                        });
                        widget.onChoice?.call(name);
                      },
                      child: Text(name),
                    ),
                ],
              ),
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () => setState(() => _open = !_open),
                  child: _side(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _choice!,
                          style: FmsPlainInput.styleOf(context)
                              .copyWith(fontWeight: _fms.semi),
                        ),
                        Icon(
                          Icons.arrow_drop_down_rounded,
                          size: 22,
                          color: c.onSurfaceVariant,
                        ),
                      ],
                    ),
                    first: true,
                  ),
                ),
              ),
            ),
          SizedBox(width: widget.prefix != null || _choice != null ? gap : 0),
          Expanded(
            child: FmsPlainInput(
              controller: _text,
              focusNode: _focus,
              label: widget.label,
              hint: widget.hint,
              keyboardType: widget.keyboardType,
              onChanged: widget.onChanged,
              onSubmitted: widget.onAction == null
                  ? null
                  : () => widget.onAction!(_text.text),
            ),
          ),
          if (widget.suffix != null) _side(Text(widget.suffix!, style: quiet)),
          if (widget.action != null)
            Semantics(
              button: true,
              child: Material(
                color: c.primary,
                borderRadius: BorderRadius.circular(
                  _fms.fieldRadius - _fms.by(4, 2),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => widget.onAction?.call(_text.text),
                  child: Container(
                    height: _fms.fieldHeight - 10,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      widget.action!,
                      style: TextStyle(
                        color: c.onPrimary,
                        fontSize: _fms.text - 1,
                        fontWeight: _fms.by(_fms.bold, _fms.semi),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
