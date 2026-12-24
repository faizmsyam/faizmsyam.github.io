import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Task list with drawn check marks, strike-through and a progress bar.
class FmsChecklist extends StatefulWidget {
  const FmsChecklist({
    super.key,
    required this.title,
    required this.items,
    this.initial = const {},
    this.onChanged,
    this.radius,
  });

  final String title;
  final List<String> items;
  final Set<int> initial;
  final ValueChanged<Set<int>>? onChanged;
  final double? radius;

  @override
  State<FmsChecklist> createState() => _FmsChecklistState();
}

class _FmsChecklistState extends State<FmsChecklist> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  late final Set<int> _done = {...widget.initial};

  void _toggle(int i) {
    setState(() {
      if (!_done.add(i)) _done.remove(i);
    });
    widget.onChanged?.call({..._done});
  }

  Widget _row(int i, ColorScheme c) {
    final bool on = _done.contains(i);

    return Semantics(
      checked: on,
      label: widget.items[i],
      excludeSemantics: true,
      onTap: () => _toggle(i),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _toggle(i),
        child: SizedBox(
          height: _fms.by(46, 34),
          child: Row(
            children: [
              AnimatedContainer(
                duration: _fms.time(200),
                width: _fms.control,
                height: _fms.control,
                decoration: BoxDecoration(
                  color: on ? c.primary : c.primary.withValues(alpha: 0),
                  borderRadius: BorderRadius.circular(
                    (_radius * 0.6).clamp(4.0, 14.0),
                  ),
                  border: Border.all(
                    color: on ? c.primary : c.outlineVariant,
                    width: 2.5,
                  ),
                ),
                child: AnimatedScale(
                  scale: on ? 1 : 0,
                  duration: _fms.time(320),
                  curve: _fms.spring,
                  child: Icon(
                    Icons.check_rounded,
                    size: _fms.control * 20 / 28,
                    color: c.onPrimary,
                  ),
                ),
              ),
              SizedBox(width: _fms.by(13, 10)),
              Flexible(
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: _fms.time(300),
                      style: TextStyle(
                        color: on ? c.onSurfaceVariant : c.onSurface,
                        fontSize: _fms.text,
                        fontWeight: _fms.semi,
                      ),
                      child: Text(
                        widget.items[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedFractionallySizedBox(
                          duration: _fms.time(350),
                          curve: Curves.easeOut,
                          alignment: Alignment.centerLeft,
                          widthFactor: on ? 1 : 0,
                          child: Container(
                            height: 2,
                            color: c.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int total = widget.items.length;
    final bool finished = _done.length == total;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.title,
                style: TextStyle(
                  color: c.onSurface,
                  fontSize: _fms.font(18),
                  fontWeight: _fms.heavy,
                ),
              ),
            ),
            Semantics(
              liveRegion: true,
              child: Text(
                finished ? 'Selesai' : '${_done.length} dari $total',
                style: TextStyle(
                  color: c.onSurfaceVariant,
                  fontSize: _fms.font(15),
                  fontWeight: _fms.semi,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: ColoredBox(
            color: c.outlineVariant,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: total == 0 ? 0 : _done.length / total),
              duration: _fms.duration,
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double t, Widget? child) =>
                  Transform.scale(
                    alignment: Alignment.centerLeft,
                    scaleX: t,
                    child: child,
                  ),
              child: Container(height: 8, color: c.primary),
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < total; i++) _row(i, c),
      ],
    );
  }
}
