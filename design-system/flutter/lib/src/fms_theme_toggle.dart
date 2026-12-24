import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Memilih tema terang, gelap, atau mengikuti perangkat.
///
/// Simpan pilihannya, lalu teruskan ke `MaterialApp(themeMode: ...)`.
class FmsThemeToggle extends StatefulWidget {
  const FmsThemeToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.radius,
  });

  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;
  final double? radius;

  @override
  State<FmsThemeToggle> createState() => _FmsThemeToggleState();
}

class _FmsThemeToggleState extends State<FmsThemeToggle> {
  static const List<ThemeMode> _order = [
    ThemeMode.light,
    ThemeMode.dark,
    ThemeMode.system,
  ];
  late ThemeMode _value = widget.value;

  @override
  void didUpdateWidget(FmsThemeToggle old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) _value = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double pad = fms.by(4, 3);
    final double side = fms.buttonHeight - 4;
    final double radius = widget.radius ?? fms.buttonRadius;
    final int at = _order.indexOf(_value);

    Widget button(ThemeMode mode) {
      final bool on = mode == _value;
      final (IconData icon, String name) = switch (mode) {
        ThemeMode.light => (
          Icons.light_mode_outlined,
          fms.say('Terang', 'Light'),
        ),
        ThemeMode.dark => (Icons.dark_mode_outlined, fms.say('Gelap', 'Dark')),
        ThemeMode.system => (
          Icons.desktop_windows_outlined,
          fms.say('Ikuti perangkat', 'Follow the device'),
        ),
      };
      return Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        label: name,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: () {
            setState(() => _value = mode);
            widget.onChanged(mode);
          },
          child: SizedBox(
            width: side,
            height: side - 2,
            child: AnimatedRotation(
              turns: on && fms.lively && mode != ThemeMode.system ? 1 : 0,
              duration: fms.duration,
              curve: fms.spring,
              child: Icon(
                icon,
                size: fms.by(21, 17),
                color: on
                    ? fms.by(c.onPrimary, c.onSurface)
                    : c.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: c.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius + pad),
        side: BorderSide(color: c.outlineVariant, width: fms.line),
      ),
      child: Padding(
        padding: EdgeInsets.all(pad),
        child: SizedBox(
          width: side * 3,
          height: side - 2,
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: fms.duration,
                curve: fms.spring,
                left: at * side,
                top: 0,
                bottom: 0,
                width: side,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fms.by(c.primary, c.surface),
                    borderRadius: BorderRadius.circular(radius),
                    border: fms.corporate
                        ? Border.all(color: c.outlineVariant)
                        : null,
                  ),
                ),
              ),
              Row(
                children: [for (final ThemeMode mode in _order) button(mode)],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
