import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Text field whose focus line grows from the point that was tapped.
class FmsTextField extends StatefulWidget {
  const FmsTextField({
    super.key,
    required this.label,
    this.helper,
    this.controller,
    this.validator,
    this.keyboardType,
    this.onChanged,
    this.radius,
  });

  final String label;
  final String? helper;
  final TextEditingController? controller;

  /// Returns an error message, or null when the value is fine.
  final String? Function(String value)? validator;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final double? radius;

  @override
  State<FmsTextField> createState() => _FmsTextFieldState();
}

class _FmsTextFieldState extends State<FmsTextField>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.fieldRadius;

  static const Color _success = Color(0xFF16794A);

  late final TextEditingController _text =
      widget.controller ?? TextEditingController();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  final FocusNode _focus = FocusNode();
  double _origin = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _focus.dispose();
    _shake.dispose();
    if (widget.controller == null) _text.dispose();
    super.dispose();
  }

  String? _check() {
    if (_text.text.isEmpty) return null;
    return widget.validator?.call(_text.text);
  }

  // Validate after leaving the field, not while the person is still typing.
  void _onFocus() {
    setState(() {
      if (_focus.hasFocus) return;
      _error = _check();
      if (_error != null) _shake.forward(from: 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool active = _focus.hasFocus || _error != null;
    final bool valid = _text.text.isNotEmpty && _check() == null;
    final String? note = _error ?? widget.helper;
    final InputBorder edge = _fms.outlined
        ? OutlineInputBorder(
            borderRadius: BorderRadius.circular(_radius),
            borderSide: _fms.fieldSide(
              c,
              active: _focus.hasFocus,
              error: _error != null,
            ),
          )
        : InputBorder.none;

    return AnimatedBuilder(
      animation: _shake,
      builder: (BuildContext context, Widget? child) {
        final double t = _shake.value;
        final double dx = math.sin(t * math.pi * 4) * 7 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_fms.labelInside)
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: _fms.text - 1,
                    fontWeight: _fms.semi,
                  ),
                ),
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(_radius),
            child: Listener(
              onPointerDown: (PointerDownEvent e) {
                final double width = context.size?.width ?? 1;
                _origin = (e.localPosition.dx / width).clamp(0.0, 1.0);
              },
              child: Stack(
                children: [
                  Semantics(
                    label: _fms.labelInside ? null : widget.label,
                    child: TextField(
                      cursorColor: c.onSurface,
                      controller: _text,
                      focusNode: _focus,
                      keyboardType: widget.keyboardType,
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: _fms.text,
                        fontWeight: _fms.by(_fms.semi, FontWeight.w400),
                      ),
                      onChanged: (String value) {
                        setState(() {
                          if (_check() == null) _error = null;
                        });
                        widget.onChanged?.call(value);
                      },
                      decoration: InputDecoration(
                        labelText: _fms.labelInside ? widget.label : null,
                        labelStyle: TextStyle(
                          color: c.onSurfaceVariant,
                          fontWeight: FontWeight.w400,
                        ),
                        filled: true,
                        fillColor: _fms.field(c),
                        isDense: !_fms.labelInside,
                        border: edge,
                        enabledBorder: edge,
                        focusedBorder: edge,
                        contentPadding: _fms.labelInside
                            ? EdgeInsets.fromLTRB(_fms.fieldPad, 10, 8, 10)
                            : EdgeInsets.symmetric(
                                horizontal: _fms.fieldPad,
                                vertical:
                                    (_fms.fieldHeight - _fms.text * 1.5) / 2,
                              ),
                        suffixIcon: AnimatedScale(
                          scale: valid ? 1 : 0,
                          duration: _fms.time(300),
                          curve: Curves.easeOutBack,
                          child: const Icon(
                            Icons.check_rounded,
                            color: _success,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!_fms.outlined)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 3,
                      child: AnimatedFractionallySizedBox(
                        duration: _fms.time(350),
                        curve: Curves.easeOut,
                        alignment: Alignment(_origin * 2 - 1, 0),
                        widthFactor: active ? 1 : 0,
                        heightFactor: 1,
                        child: ColoredBox(
                          color: _error == null ? c.onSurface : c.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (note != null)
            Semantics(
              liveRegion: _error != null,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  _fms.by(_fms.fieldPad, 0),
                  6,
                  _fms.by(_fms.fieldPad, 0),
                  0,
                ),
                child: Text(
                  note,
                  style: TextStyle(
                    fontSize: _fms.font(14),
                    color: _error == null ? c.onSurfaceVariant : c.error,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
