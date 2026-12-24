import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Password field with a reveal button and a four-step strength meter.
class FmsPasswordField extends StatefulWidget {
  const FmsPasswordField({
    super.key,
    required this.label,
    this.controller,
    this.onChanged,
    this.radius,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final double? radius;

  @override
  State<FmsPasswordField> createState() => _FmsPasswordFieldState();
}

class _FmsPasswordFieldState extends State<FmsPasswordField> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.fieldRadius;

  static const Color _success = Color(0xFF16794A);
  static const Color _warning = Color(0xFF9A5700);
  static const List<String> _levels = [
    'Minimal 8 karakter.',
    'Lemah. Minimal 8 karakter, campur huruf dan angka.',
    'Sedang. Tambah huruf besar atau simbol.',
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
        Semantics(
          label: widget.label,
          child: TextField(
            cursorColor: c.onSurface,
            controller: _text,
            obscureText: _hidden,
            autofillHints: const [AutofillHints.newPassword],
            style: TextStyle(
              color: c.onSurface,
              fontSize: _fms.by(_fms.font(17), _fms.text),
              fontWeight: _fms.by(_fms.semi, FontWeight.w400),
            ),
            onChanged: (String value) {
              setState(() {});
              widget.onChanged?.call(value);
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: _fms.field(c),
              contentPadding: EdgeInsets.symmetric(
                horizontal: _fms.fieldPad,
                vertical: _fms.by(17, (_fms.fieldHeight - _fms.text * 1.5) / 2),
              ),
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: _fms.fieldSide(c, active: true),
              ),
              suffixIcon: IconButton(
                tooltip: _hidden ? 'Tampilkan kata sandi' : 'Sembunyikan',
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: AnimatedSwitcher(
                  duration: _fms.time(200),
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
        SizedBox(height: _fms.by(8, 6)),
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
                        duration: _fms.time(300),
                        height: _fms.by(7, 4),
                        color: color,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: _fms.by(8, 6)),
        Semantics(
          liveRegion: true,
          child: Text(
            _levels[level],
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: _fms.font(14),
            ),
          ),
        ),
      ],
    );
  }
}
