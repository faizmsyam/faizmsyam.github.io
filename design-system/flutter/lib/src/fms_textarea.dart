import 'package:material_ui/material_ui.dart';

/// Multi-line field that grows with its text and shows what is left in a ring.
class FmsTextArea extends StatefulWidget {
  const FmsTextArea({
    super.key,
    required this.label,
    this.hint,
    this.maxLength = 120,
    this.controller,
    this.onChanged,
    this.radius = 14,
  });

  final String label;
  final String? hint;
  final int maxLength;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final double radius;

  @override
  State<FmsTextArea> createState() => _FmsTextAreaState();
}

class _FmsTextAreaState extends State<FmsTextArea> {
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
      borderRadius: BorderRadius.circular(widget.radius),
      borderSide: BorderSide.none,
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
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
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
                    fontSize: 16,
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
                    fillColor: c.surfaceContainerHighest,
                    contentPadding: const EdgeInsets.fromLTRB(17, 14, 58, 14),
                    border: border,
                    focusedBorder: border.copyWith(
                      borderSide: BorderSide(color: c.onSurface, width: 2),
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
                      duration: const Duration(milliseconds: 200),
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
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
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
