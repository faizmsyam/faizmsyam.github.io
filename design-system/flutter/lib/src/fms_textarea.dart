import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Multi-line field that grows with its text and shows what is left in a ring.
class FmsTextArea extends StatefulWidget {
  const FmsTextArea({
    super.key,
    required this.label,
    this.hint,
    this.maxLength = 120,
    this.controller,
    this.onChanged,
    this.radius,
  });

  final String label;
  final String? hint;
  final int maxLength;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final double? radius;

  @override
  State<FmsTextArea> createState() => _FmsTextAreaState();
}

class _FmsTextAreaState extends State<FmsTextArea> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.fieldRadius;

  static const Color _warning = Color(0xFF9A5700);

  late final TextEditingController _text =
      widget.controller ?? TextEditingController();

  @override
  void dispose() {
    if (widget.controller == null) _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int left = widget.maxLength - _text.text.characters.length;
    final double used = (1 - left / widget.maxLength).clamp(0.0, 1.0);
    final Color ring = switch (used) {
      >= 1 => c.error,
      >= 0.8 => _warning,
      _ => c.onPrimaryContainer,
    };
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(_radius),
      borderSide: _fms.fieldSide(c),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: TextStyle(
              color: c.onSurface,
              fontSize: _fms.text,
              fontWeight: _fms.bold,
            ),
          ),
        ),
        SizedBox(height: _fms.by(8, 6)),
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            AnimatedSize(
              duration: _fms.time(180),
              alignment: Alignment.topCenter,
              child: Semantics(
                label: widget.label,
                child: TextField(
                  cursorColor: c.onSurface,
                  controller: _text,
                  minLines: 2,
                  maxLines: null,
                  maxLength: widget.maxLength,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: _fms.text,
                    height: 1.5,
                  ),
                  onChanged: (String value) {
                    setState(() {});
                    widget.onChanged?.call(value);
                  },
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: TextStyle(color: c.onSurfaceVariant),
                    counterText: '',
                    filled: true,
                    fillColor: _fms.field(c),
                    contentPadding: EdgeInsets.fromLTRB(
                      _fms.fieldPad,
                      _fms.by(14, 10),
                      58,
                      _fms.by(14, 10),
                    ),
                    border: border,
                    enabledBorder: border,
                    focusedBorder: border.copyWith(
                      borderSide: _fms.fieldSide(c, active: true),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox.square(
                dimension: 34,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: used),
                      duration: _fms.time(200),
                      builder: (BuildContext context, double value, _) {
                        return CircularProgressIndicator(
                          value: value,
                          strokeWidth: 3.5,
                          color: ring,
                          backgroundColor: c.outlineVariant,
                        );
                      },
                    ),
                    Center(
                      child: Text(
                        '$left',
                        semanticsLabel: 'Sisa $left huruf',
                        style: TextStyle(
                          fontSize: _fms.font(12),
                          fontWeight: _fms.bold,
                          color: left == 0 ? c.error : c.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
