import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Password field with a reveal button and a four-step strength meter.
class FmsPasswordField extends StatefulWidget {
  const FmsPasswordField({
    super.key,
    required this.label,
    this.controller,
    this.onChanged,
    this.radius = 14,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final double radius;

  @override
  State<FmsPasswordField> createState() => _FmsPasswordFieldState();
}

class _FmsPasswordFieldState extends State<FmsPasswordField> {
  static const Color _success = Color(0xFF16794A);
  static const Color _warning = Color(0xFF9A5700);
  static const List<String> _levels = [
    'Minimal 8 karakter.',
    'Lemah. Tambah panjangnya.',
    'Sedang. Campur huruf dan angka.',
    'Kuat.',
    'Sangat kuat.',
  ];

  late final TextEditingController _text =
      widget.controller ?? TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    if (widget.controller == null) _text.dispose();
    super.dispose();
  }

  // A hint for people, not a security check: always validate on the server.
  int _score(String value) {
    if (value.isEmpty) return 0;
    if (value.length < 8) return 1;
    final int kinds = [
      RegExp('[a-z]'),
      RegExp('[A-Z]'),
      RegExp(r'\d'),
      RegExp(r'[^\w\s]'),
    ].where((RegExp rule) => rule.hasMatch(value)).length;
    return math.min(4, kinds + (value.length >= 14 ? 1 : 0));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int level = _score(_text.text);
    final Color color = switch (level) {
      1 => c.error,
      2 => _warning,
      _ => _success,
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
        Semantics(
          label: widget.label,
          child: TextField(
            cursorColor: c.onSurface,
            controller: _text,
            obscureText: _hidden,
            autofillHints: const [AutofillHints.newPassword],
            style: TextStyle(
              color: c.onSurface,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
            onChanged: (String value) {
              setState(() {});
              widget.onChanged?.call(value);
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: c.surfaceContainerHighest,
              contentPadding: const EdgeInsets.all(17),
              border: border,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(color: c.onSurface, width: 2),
              ),
              suffixIcon: IconButton(
                tooltip: _hidden ? 'Tampilkan kata sandi' : 'Sembunyikan',
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    _hidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    key: ValueKey<bool>(_hidden),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (int i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: ColoredBox(
                    color: c.outlineVariant,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: i < level ? 1 : 0),
                      duration: Duration(milliseconds: 300 + i * 60),
                      curve: Curves.easeOutCubic,
                      builder:
                          (BuildContext context, double t, Widget? child) =>
                              Transform.scale(
                                alignment: Alignment.centerLeft,
                                scaleX: t,
                                child: child,
                              ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 7,
                        color: color,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(
            _levels[level],
            style: TextStyle(color: c.onSurfaceVariant, fontSize: 14),
          ),
        ),
      ],
    );
  }
}
