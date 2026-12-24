import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Memilih warna dari bidang, rona, kode hex, atau contoh yang disiapkan.
class FmsColorPicker extends StatefulWidget {
  const FmsColorPicker({
    super.key,
    this.label,
    required this.value,
    required this.onChanged,
    this.swatches = const [],
    this.radius,
  });

  final String? label;
  final Color value;
  final ValueChanged<Color> onChanged;

  /// Contoh warna yang siap dipilih.
  final List<Color> swatches;
  final double? radius;

  @override
  State<FmsColorPicker> createState() => _FmsColorPickerState();
}

class _FmsColorPickerState extends State<FmsColorPicker> {
  FmsTokens get _fms => FmsTokens.of(context);

  late HSVColor _color = HSVColor.fromColor(widget.value);
  final TextEditingController _hex = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _open = false;

  static String _write(Color c) => [c.r, c.g, c.b]
      .map((double v) => (v * 255).round().toRadixString(16).padLeft(2, '0'))
      .join();

  String _codeOf(HSVColor color) => '#${_write(color.toColor())}';
  String get _code => _codeOf(_color);

  @override
  void initState() {
    super.initState();
    _hex.text = _code;
    _focus.addListener(() => setState(() => _hex.text = _code));
  }

  @override
  void didUpdateWidget(FmsColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value || widget.value == _color.toColor()) return;
    _color = HSVColor.fromColor(widget.value);
    _hex.text = _code;
  }

  @override
  void dispose() {
    _hex.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _set(HSVColor color) {
    setState(() => _color = color);
    if (!_focus.hasFocus) _hex.text = _code;
    widget.onChanged(color.toColor());
  }

  void _read(String text) {
    String hex = text.replaceAll(RegExp('[^0-9a-fA-F]'), '');
    if (hex.length == 3) hex = hex.split('').map((String d) => d + d).join();
    if (hex.length != 6) return;
    _set(HSVColor.fromColor(Color(0xFF000000 | int.parse(hex, radix: 16))));
  }

  /// A surface that reports where it is touched, from 0 to 1 on both axes.
  Widget _field({
    required String name,
    required double height,
    required Widget child,
    required Offset dot,
    required Color color,
    required void Function(double x, double y) onMove,
    required HSVColor Function(int dir) step,
  }) {
    final double r = height < 30 ? 9 : 10;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        void at(Offset p) => onMove(
          (p.dx / box.maxWidth).clamp(0, 1),
          (p.dy / height).clamp(0, 1),
        );
        return Semantics(
          slider: true,
          label: name,
          value: _code,
          increasedValue: _codeOf(step(1)),
          decreasedValue: _codeOf(step(-1)),
          onIncrease: () => _set(step(1)),
          onDecrease: () => _set(step(-1)),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanDown: (DragDownDetails d) => at(d.localPosition),
            onPanUpdate: (DragUpdateDetails d) => at(d.localPosition),
            child: SizedBox(
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: child),
                  Positioned(
                    left: dot.dx * box.maxWidth - r,
                    top: dot.dy * height - r,
                    child: Container(
                      width: r * 2,
                      height: r * 2,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(color: Color(0x66000000), blurRadius: 3),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _panel(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color pure = HSVColor.fromAHSV(1, _color.hue, 1, 1).toColor();
    final BorderRadius corner = BorderRadius.circular(_fms.smallRadius);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(
          name: _fms.say('Kecerahan warna', 'Colour brightness'),
          height: 140,
          dot: Offset(_color.saturation, 1 - _color.value),
          color: _color.toColor(),
          onMove: (double x, double y) =>
              _set(_color.withSaturation(x).withValue(1 - y)),
          step: (int dir) =>
              _color.withValue((_color.value + dir * 0.05).clamp(0, 1)),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: corner,
              gradient: LinearGradient(colors: [Colors.white, pure]),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: corner,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xFF000000)],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _field(
          name: _fms.say('Rona', 'Hue'),
          height: 14,
          dot: Offset(_color.hue / 360, 0.5),
          color: pure,
          onMove: (double x, double y) =>
              _set(_color.withHue((x * 360).clamp(0, 359.9))),
          step: (int dir) => _color.withHue((_color.hue + dir * 5) % 360),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              gradient: LinearGradient(
                colors: [
                  for (int h = 0; h <= 360; h += 60)
                    HSVColor.fromAHSV(1, h % 360, 1, 1).toColor(),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        FmsFieldBox(
          minHeight: _fms.buttonHeight - 4,
          active: _focus.hasFocus,
          child: FmsPlainInput(
            controller: _hex,
            focusNode: _focus,
            label: _fms.say('Kode hex', 'Hex code'),
            onChanged: _read,
          ),
        ),
        if (widget.swatches.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final Color swatch in widget.swatches)
                  Semantics(
                    button: true,
                    selected: swatch == _color.toColor(),
                    label: '#${_write(swatch)}',
                    child: InkWell(
                      onTap: () => _set(HSVColor.fromColor(swatch)),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: swatch,
                          borderRadius: BorderRadius.circular(
                            _fms.smallRadius.clamp(0, 14),
                          ),
                          border: Border.all(
                            color: swatch == _color.toColor()
                                ? c.onSurface
                                : c.outlineVariant,
                            width: swatch == _color.toColor() ? 2.5 : 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final double side = _fms.fieldHeight - _fms.by(18, 12);
    return FmsFieldBox(
      label: widget.label,
      active: _open,
      radius: widget.radius,
      padding: EdgeInsets.symmetric(horizontal: _fms.by(9, 6)),
      onTap: () => setState(() => _open = !_open),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        width: 280,
        padding: const EdgeInsets.all(12),
        onClose: () => setState(() => _open = false),
        panel: _panel,
        child: box,
      ),
      child: Row(
        children: [
          Container(
            width: side,
            height: side,
            decoration: BoxDecoration(
              color: _color.toColor(),
              borderRadius: BorderRadius.circular(
                _fms.fieldRadius - _fms.by(5, 2),
              ),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(_code, style: FmsPlainInput.styleOf(context)),
        ],
      ),
    );
  }
}
