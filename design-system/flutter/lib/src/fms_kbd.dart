import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Gambar satu tombol papan ketik. Ikut turun saat tombol aslinya ditekan.
class FmsKey extends StatefulWidget {
  const FmsKey(this.label, {super.key, this.trigger});

  final String label;

  /// Tombol asli yang membuatnya ikut turun.
  final LogicalKeyboardKey? trigger;

  @override
  State<FmsKey> createState() => _FmsKeyState();
}

class _FmsKeyState extends State<FmsKey> {
  bool _down = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_key);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    super.dispose();
  }

  bool _key(KeyEvent event) {
    if (event.logicalKey == widget.trigger && event is! KeyRepeatEvent) {
      setState(() => _down = event is KeyDownEvent);
    }
    return false; // the key keeps doing its normal work
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final double height = fms.by(36, 25);
    final double depth = fms.by(5, 1);
    return AnimatedContainer(
      duration: _down ? const Duration(milliseconds: 50) : fms.time(180),
      height: height,
      constraints: BoxConstraints(minWidth: height),
      margin: EdgeInsets.only(bottom: depth),
      transform: Matrix4.translationValues(0, _down ? depth - 1 : 0, 0),
      padding: EdgeInsets.symmetric(horizontal: fms.by(10, 7)),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _down ? c.primary : fms.by(c.surface, c.surfaceContainerHighest),
        borderRadius: BorderRadius.circular(fms.smallRadius.clamp(3, 12)),
        border: Border.all(
          color: _down ? c.primary : c.outlineVariant,
          width: fms.line,
        ),
        boxShadow: [
          BoxShadow(
            color: c.outlineVariant,
            offset: Offset(0, _down ? 0 : depth),
          ),
        ],
      ),
      child: Text(
        widget.label,
        style: TextStyle(
          color: _down ? c.onPrimary : c.onSurface,
          fontSize: fms.by(fms.text - 2, fms.text - 3),
          height: 1.1,
          fontWeight: fms.by(fms.bold, fms.semi),
        ),
      ),
    );
  }
}
