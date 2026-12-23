import 'dart:async';

import 'package:material_ui/material_ui.dart';

class FmsTipItem {
  const FmsTipItem(this.icon, this.label, this.onPressed);

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// Icon bar with one shared tooltip that glides between the buttons.
class FmsTipBar extends StatefulWidget {
  const FmsTipBar({super.key, required this.items, this.radius = 14});

  final List<FmsTipItem> items;
  final double radius;

  @override
  State<FmsTipBar> createState() => _FmsTipBarState();
}

class _FmsTipBarState extends State<FmsTipBar> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const double _cell = 54;

  Timer? _timer;
  int _index = 0;
  bool _visible = false;

  void _show(int i) {
    _timer?.cancel();
    setState(() {
      _index = i;
      _visible = true;
    });
  }

  void _hide([int delay = 90]) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: delay), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _button(int i, ColorScheme c) {
    final FmsTipItem item = widget.items[i];
    final bool on = _visible && i == _index;

    return MouseRegion(
      onEnter: (_) => _show(i),
      onExit: (_) => _hide(),
      child: Semantics(
        button: true,
        label: item.label,
        child: InkWell(
          borderRadius: BorderRadius.circular(widget.radius),
          onTap: item.onPressed,
          // On touch screens a long press shows the name for a moment.
          onLongPress: () {
            _show(i);
            _hide(1600);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: _cell,
            height: _cell,
            decoration: BoxDecoration(
              color: on
                  ? c.primaryContainer
                  : c.primaryContainer.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(widget.radius),
            ),
            child: Icon(
              item.icon,
              size: 25,
              color: on ? c.onPrimaryContainer : c.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(widget.radius + 6),
            side: BorderSide(color: c.outlineVariant, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < widget.items.length; i++) _button(i, c),
              ],
            ),
          ),
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 420),
          curve: _spring,
          left: 8 + _cell * (_index + 0.5),
          top: -52,
          child: FractionalTranslation(
            translation: const Offset(-0.5, 0),
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: AnimatedOpacity(
                  opacity: _visible ? 1 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: AnimatedScale(
                    scale: _visible ? 1 : 0.8,
                    alignment: Alignment.bottomCenter,
                    duration: const Duration(milliseconds: 300),
                    curve: _spring,
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: c.onSurface,
                        borderRadius: BorderRadius.circular(widget.radius),
                      ),
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            widget.items[_index].label,
                            maxLines: 1,
                            style: TextStyle(
                              color: c.surface,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
