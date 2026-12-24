import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Kolom berpola, misalnya NIK, NPWP, atau nomor HP.
class FmsMaskedField extends StatefulWidget {
  const FmsMaskedField({
    super.key,
    this.label,
    required this.mask,
    this.value = '',
    required this.onChanged,
    this.minLength,
    this.helper,
    this.error,
    this.radius,
  });

  final String? label;

  /// 0 untuk angka, A untuk huruf, selain itu ditulis otomatis.
  final String mask;
  final String value;

  /// Dipanggil dengan karakter polosnya, tanpa spasi dan tanda hubung.
  final ValueChanged<String> onChanged;

  /// Jumlah karakter paling sedikit. Kosong berarti sepanjang polanya.
  final int? minLength;
  final String? helper;

  /// Pesan saat belum lengkap.
  final String? error;
  final double? radius;

  @override
  State<FmsMaskedField> createState() => _FmsMaskedFieldState();
}

class _FmsMaskedFieldState extends State<FmsMaskedField> {
  FmsTokens get _fms => FmsTokens.of(context);

  late final _MaskFormatter _mask = _MaskFormatter(widget.mask);
  late final TextEditingController _text = TextEditingController(
    text: _mask.write(widget.value),
  );
  final FocusNode _focus = FocusNode();
  bool _wrong = false;

  int get _slots => RegExp('[0A]').allMatches(widget.mask).length;
  String get _raw => _mask.read(_text.text);
  bool get _full => _raw.length >= (widget.minLength ?? _slots);

  @override
  void initState() {
    super.initState();
    _focus.addListener(
      () => setState(
        () => _wrong = !_focus.hasFocus && _raw.isNotEmpty && !_full,
      ),
    );
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextStyle style = FmsPlainInput.styleOf(context).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
      letterSpacing: 0.4,
    );
    return FmsFieldBox(
      label: widget.label,
      helper: widget.helper,
      error: _wrong
          ? widget.error ?? _fms.say('Belum lengkap.', 'Not complete yet.')
          : null,
      active: _focus.hasFocus,
      radius: widget.radius,
      child: Row(
        children: [
          Expanded(
            child: Stack(
              children: [
                // What is still missing, right behind the typed part.
                ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: _text.text,
                          style: const TextStyle(color: Colors.transparent),
                        ),
                        TextSpan(
                          text: widget.mask
                              .substring(
                                _text.text.length.clamp(0, widget.mask.length),
                              )
                              .replaceAll(RegExp('[0A]'), '0'),
                          style: TextStyle(
                            color: c.onSurfaceVariant.withValues(alpha: 0.4),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: Theme.of(context).textTheme.bodyLarge?.merge(style),
                  ),
                ),
                FmsPlainInput(
                  controller: _text,
                  focusNode: _focus,
                  label: widget.label,
                  style: style,
                  keyboardType: widget.mask.contains('A')
                      ? TextInputType.text
                      : TextInputType.number,
                  formatters: [_mask],
                  onChanged: (_) {
                    setState(() => _wrong = false);
                    widget.onChanged(_raw);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AnimatedSwitcher(
            duration: _fms.duration,
            switchInCurve: _fms.spring,
            transitionBuilder: (Widget child, Animation<double> a) =>
                ScaleTransition(scale: a, child: child),
            child: _full
                ? Icon(
                    Icons.check_circle_rounded,
                    key: const ValueKey<bool>(true),
                    size: 20,
                    color: c.brightness == Brightness.dark
                        ? const Color(0xFF5BD08D)
                        : const Color(0xFF16794A),
                    semanticLabel: _fms.say('Lengkap', 'Complete'),
                  )
                : Text(
                    '${_raw.length}/$_slots',
                    key: const ValueKey<bool>(false),
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.text - 3,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MaskFormatter extends TextInputFormatter {
  _MaskFormatter(this.mask);

  final String mask;

  String read(String text) => text.replaceAll(RegExp('[^0-9A-Za-z]'), '');

  String write(String text) {
    final StringBuffer out = StringBuffer();
    final List<String> left = read(text).split('');
    for (final String slot in mask.split('')) {
      if (left.isEmpty) break;
      if (slot != '0' && slot != 'A') {
        out.write(slot);
        continue;
      }
      final RegExp fits = RegExp(slot == '0' ? '[0-9]' : '[A-Za-z]');
      while (left.isNotEmpty && !fits.hasMatch(left.first)) {
        left.removeAt(0);
      }
      if (left.isNotEmpty) out.write(left.removeAt(0).toUpperCase());
    }
    return out.toString().trimRight();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue next,
  ) {
    final String text = write(next.text);
    int left = read(
      next.text.substring(0, next.selection.end.clamp(0, next.text.length)),
    ).length;
    int at = 0;
    while (at < text.length && left > 0) {
      if (RegExp('[0-9A-Z]').hasMatch(text[at])) left--;
      at++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at),
    );
  }
}
