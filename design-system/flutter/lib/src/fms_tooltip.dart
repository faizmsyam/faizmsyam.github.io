import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

class FmsTipItem {
  const FmsTipItem(this.icon, this.label, this.onPressed);

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// Icon bar with one shared tooltip that glides between the buttons.
class FmsTipBar extends StatefulWidget {
  const FmsTipBar({super.key, required this.items, this.radius});

  final List<FmsTipItem> items;
  final double? radius;

  @override
  State<FmsTipBar> createState() => _FmsTipBarState();
}

class _FmsTipBarState extends State<FmsTipBar> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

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
          borderRadius: BorderRadius.circular(_radius),
          onTap: item.onPressed,
          // On touch screens a long press shows the name for a moment.
          onLongPress: () {
            _show(i);
            _hide(1600);
          },
          child: AnimatedContainer(
            duration: _fms.time(200),
            width: _cell,
            height: _cell,
            decoration: BoxDecoration(
              color: on
                  ? c.primaryContainer
                  : c.primaryContainer.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(_radius),
            ),
            child: Icon(
              item.icon,
              size: _fms.by(25, 20),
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
            borderRadius: BorderRadius.circular(_radius + 6),
            side: BorderSide(color: c.outlineVariant, width: _fms.line),
          ),
          child: Padding(
            padding: EdgeInsets.all(_fms.by(8, 4)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < widget.items.length; i++) _button(i, c),
              ],
            ),
          ),
        ),
        AnimatedPositioned(
          duration: _fms.time(420),
          curve: _fms.spring,
          left: 8 + _cell * (_index + 0.5),
          top: -52,
          child: FractionalTranslation(
            translation: const Offset(-0.5, 0),
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: AnimatedOpacity(
                  opacity: _visible ? 1 : 0,
                  duration: _fms.time(150),
                  child: AnimatedScale(
                    scale: _visible ? 1 : 0.8,
                    alignment: Alignment.bottomCenter,
                    duration: _fms.time(300),
                    curve: _fms.spring,
                    child: Container(
                      height: _fms.by(40, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: c.onSurface,
                        borderRadius: BorderRadius.circular(_radius),
                      ),
                      child: AnimatedSize(
                        duration: _fms.time(260),
                        curve: Curves.easeOutCubic,
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            widget.items[_index].label,
                            maxLines: 1,
                            style: TextStyle(
                              color: c.surface,
                              fontSize: _fms.font(15),
                              fontWeight: _fms.semi,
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
