import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Shows a code with a button that copies it and confirms in place.
class FmsCopyField extends StatefulWidget {
  const FmsCopyField({super.key, required this.text, this.radius = 14});

  final String text;
  final double radius;

  @override
  State<FmsCopyField> createState() => _FmsCopyFieldState();
}

class _FmsCopyFieldState extends State<FmsCopyField> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Color _success = Color(0xFF16794A);

  Timer? _timer;
  bool _done = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _done = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _done = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color ink = _done ? Colors.white : c.onPrimary;

    // Keeps its own size, even where a ListView forces full width.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 7, 7, 7),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(widget.radius + 7),
          border: Border.all(color: c.outlineVariant, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                widget.text,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.onSurface,
                  fontFamily: 'monospace',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 18),
            Semantics(
              button: true,
              liveRegion: true,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _done ? _success : c.primary,
                  borderRadius: BorderRadius.circular(widget.radius),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: _copy,
                    child: SizedBox(
                      height: 48,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 18, 0),
                        child: Row(
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 320),
                              switchInCurve: _spring,
                              transitionBuilder: (
                                Widget child,
                                Animation<double> a,
                              ) => ScaleTransition(scale: a, child: child),
                              child: Icon(
                                _done
                                    ? Icons.check_rounded
                                    : Icons.copy_rounded,
                                key: ValueKey<bool>(_done),
                                size: 22,
                                color: ink,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _done ? 'Tersalin' : 'Salin',
                              style: TextStyle(
                                color: ink,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
