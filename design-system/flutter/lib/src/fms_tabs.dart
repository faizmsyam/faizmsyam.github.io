import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

class FmsTab {
  const FmsTab(this.label, {required this.child, this.badge});

  final String label;
  final String? badge;
  final Widget child;
}

/// Tabs whose underline stretches toward the next tab.
class FmsTabs extends StatefulWidget {
  const FmsTabs({
    super.key,
    required this.tabs,
    this.initial = 0,
    this.onChanged,
    this.radius,
  });

  final List<FmsTab> tabs;
  final int initial;
  final ValueChanged<int>? onChanged;
  final double? radius;

  @override
  State<FmsTabs> createState() => _FmsTabsState();
}

class _FmsTabsState extends State<FmsTabs> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const Duration _fast = Duration(milliseconds: 260);
  static const Duration _slow = Duration(milliseconds: 480);

  late int _index = widget.initial;
  bool _forward = true;

  void _select(int next) {
    if (next == _index) return;
    setState(() {
      _forward = next > _index;
      _index = next;
    });
    widget.onChanged?.call(next);
  }

  Widget _tab(int i, ColorScheme c) {
    final FmsTab tab = widget.tabs[i];
    final String? badge = tab.badge;
    final bool on = i == _index;

    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _select(i),
          child: SizedBox(
            height: _fms.by(52, 42),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: _fms.time(200),
                    style: TextStyle(
                      color: on ? c.onSurface : c.onSurfaceVariant,
                      fontSize: _fms.by(_fms.text, _fms.text - 1),
                      fontWeight: _fms.by(_fms.bold, _fms.semi),
                    ),
                    child: Text(
                      tab.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _fms.by(
                        c.primaryContainer,
                        c.surfaceContainerHighest,
                      ),
                      borderRadius: BorderRadius.circular(
                        _fms.by((_radius * 0.8).clamp(5.0, 11.0), 99),
                      ),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        color: _fms.by(
                          c.onPrimaryContainer,
                          c.onSurfaceVariant,
                        ),
                        fontSize: _fms.font(13),
                        fontWeight: _fms.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _underline(double slot, ColorScheme c) {
    final double left = slot * _index;

    // Each edge has its own speed: the leading one runs ahead.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: left),
      duration: _forward ? _slow : _fast,
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double start, _) {
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: left + slot),
          duration: _forward ? _fast : _slow,
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double end, _) => Positioned(
            left: start,
            width: end - start,
            bottom: 0,
            height: _fms.by(5, 2),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(5),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) => Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _fms.line,
                child: ColoredBox(color: c.outlineVariant),
              ),
              Row(
                children: [
                  for (int i = 0; i < widget.tabs.length; i++) _tab(i, c),
                ],
              ),
              _underline(box.maxWidth / widget.tabs.length, c),
            ],
          ),
        ),
        SizedBox(height: _fms.by(18, 14)),
        // The page enters from the side the underline is heading to.
        TweenAnimationBuilder<double>(
          key: ValueKey<int>(_index),
          tween: Tween<double>(begin: 1, end: 0),
          duration: _fms.time(380),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double t, Widget? child) => Opacity(
            opacity: 1 - t,
            child: Transform.translate(
              offset: Offset((_forward ? 60 : -60) * t, 0),
              child: child,
            ),
          ),
          child: widget.tabs[_index].child,
        ),
      ],
    );
  }
}
