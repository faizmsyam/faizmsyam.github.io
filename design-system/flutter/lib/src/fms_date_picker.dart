import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Month calendar in Indonesian. Weeks start on Monday.
class FmsCalendar extends StatefulWidget {
  const FmsCalendar({super.key, this.selected, this.onChanged, this.radius});

  final DateTime? selected;
  final ValueChanged<DateTime>? onChanged;
  final double? radius;

  @override
  State<FmsCalendar> createState() => _FmsCalendarState();
}

class _FmsCalendarState extends State<FmsCalendar> {
  FmsTokens get _fms => FmsTokens.of(context);
  double get _radius => widget.radius ?? _fms.radius;

  static const List<String> _days = [
    'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min', //
  ];
  static const List<String> _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _picked = DateUtils.dateOnly(widget.selected ?? _today);
  late DateTime _month = DateTime(_picked.year, _picked.month);
  int _dir = 1;

  void _move(int dir) {
    setState(() {
      _dir = dir;
      _month = DateTime(_month.year, _month.month + dir);
    });
  }

  void _pick(DateTime day) {
    setState(() => _picked = day);
    widget.onChanged?.call(day);
  }

  Widget _day(int number, ColorScheme c) {
    final DateTime date = DateTime(_month.year, _month.month, number);
    final bool on = date == _picked;

    return Semantics(
      button: true,
      selected: on,
      label: '$number ${_months[date.month - 1]} ${date.year}',
      excludeSemantics: true,
      onTap: () => _pick(date),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _pick(date),
        child: TweenAnimationBuilder<double>(
          key: ValueKey<bool>(on),
          tween: Tween<double>(begin: on ? 0.5 : 1, end: 1),
          duration: _fms.duration,
          curve: _fms.spring,
          builder: (BuildContext context, double t, Widget? child) =>
              Transform.scale(scale: t, child: child),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? c.primary : null,
              borderRadius: BorderRadius.circular(_radius),
              border: date == _today
                  ? Border.all(color: c.primary, width: 2)
                  : null,
            ),
            child: Text(
              '$number',
              style: TextStyle(
                color: on ? c.onPrimary : c.onSurface,
                fontSize: _fms.font(15),
                fontWeight: on ? _fms.heavy : _fms.semi,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _grid(ColorScheme c) {
    final int count = DateUtils.getDaysInMonth(_month.year, _month.month);
    final int blanks = _month.weekday - 1;

    return GridView.count(
      key: ValueKey<DateTime>(_month),
      crossAxisCount: 7,
      childAspectRatio: 1.15,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (int i = 0; i < blanks; i++) const SizedBox.shrink(),
        for (int day = 1; day <= count; day++) _day(day, c),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Container(
      width: _fms.by(344, 296),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(_radius + 10),
        border: Border.all(color: c.outlineVariant, width: _fms.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Bulan sebelumnya',
                onPressed: () => _move(-1),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              Expanded(
                child: Text(
                  '${_months[_month.month - 1]} ${_month.year}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: _fms.font(17),
                    fontWeight: _fms.heavy,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Bulan berikutnya',
                onPressed: () => _move(1),
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final String day in _days)
                Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.2),
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.font(13),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: _fms.by(240, 206),
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: _fms.time(340),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (Widget child, Animation<double> a) {
                  final bool incoming = child.key == ValueKey<DateTime>(_month);
                  final double from = incoming ? _dir * 1.0 : _dir * -1.0;
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(from, 0),
                      end: Offset.zero,
                    ).animate(a),
                    child: child,
                  );
                },
                child: _grid(c),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
