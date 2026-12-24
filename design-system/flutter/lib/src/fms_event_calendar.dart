import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu acara di [FmsEventCalendar].
@immutable
class FmsEvent {
  const FmsEvent(
    this.title,
    this.start, {
    this.end,
    this.time,
    this.tone = FmsTone.brand,
  });

  final String title;
  final DateTime start;

  /// Hari terakhir, kalau lebih dari sehari.
  final DateTime? end;
  final String? time;
  final FmsTone tone;

  bool covers(DateTime day) =>
      !day.isBefore(FmsDates.day(start)) &&
      !day.isAfter(FmsDates.day(end ?? start));
}

/// Kalender sebulan berisi acara, dengan daftar untuk hari yang dipilih.
class FmsEventCalendar extends StatefulWidget {
  const FmsEventCalendar({
    super.key,
    required this.events,
    this.month,
    this.onDay,
    this.radius,
  });

  final List<FmsEvent> events;

  /// Bulan yang pertama tampil. Kosong berarti bulan ini.
  final DateTime? month;
  final ValueChanged<DateTime>? onDay;
  final double? radius;

  @override
  State<FmsEventCalendar> createState() => _FmsEventCalendarState();
}

class _FmsEventCalendarState extends State<FmsEventCalendar> {
  FmsTokens get _fms => FmsTokens.of(context);

  final DateTime _today = FmsDates.day(DateTime.now());
  late DateTime _month = DateTime(
    (widget.month ?? _today).year,
    (widget.month ?? _today).month,
  );
  late DateTime _day =
      _month.year == _today.year && _month.month == _today.month
      ? _today
      : _month;
  int _dir = 1;

  /// Longer events come first, so they keep the same line in every cell.
  List<FmsEvent> _on(DateTime day) =>
      widget.events.where((FmsEvent e) => e.covers(day)).toList()
        ..sort((FmsEvent a, FmsEvent b) {
          final int long = (b.end == null ? 0 : 1) - (a.end == null ? 0 : 1);
          return long != 0 ? long : (a.time ?? '').compareTo(b.time ?? '');
        });

  void _turn(int step) => setState(() {
    _dir = step;
    _month = DateTime(_month.year, _month.month + step);
  });

  void _pick(DateTime day) {
    setState(() {
      if (day.month != _month.month) {
        _dir = day.isBefore(_month) ? -1 : 1;
        _month = DateTime(day.year, day.month);
      }
      _day = day;
    });
    widget.onDay?.call(day);
  }

  Widget _cell(DateTime day, bool narrow) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<FmsEvent> events = _on(day);
    final bool out = day.month != _month.month;
    final bool today = day == _today;
    final bool on = day == _day;
    final int room = events.length > 2 ? 1 : 2;
    final double chip = _fms.by(20, 18);
    final Widget number = Container(
      width: _fms.by(26, 23),
      height: _fms.by(26, 23),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: today ? c.primary : null,
        borderRadius: BorderRadius.circular(_fms.buttonRadius.clamp(0, 13)),
      ),
      child: Text(
        '${day.day}',
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
        style: TextStyle(
          color: today
              ? c.onPrimary
              : out
              ? c.onSurfaceVariant
              : c.onSurface,
          fontSize: _fms.text - 2,
          fontWeight: out
              ? FontWeight.w400
              : today
              ? _fms.by(_fms.bold, _fms.semi)
              : _fms.by(_fms.bold, FontWeight.w400),
        ),
      ),
    );

    Widget bar(FmsEvent event) {
      final bool first = FmsDates.same(event.start, day);
      final bool last = FmsDates.same(event.end ?? event.start, day);
      final Radius round = Radius.circular(_fms.by(6, 3));
      return Container(
        height: chip,
        margin: EdgeInsets.fromLTRB(first ? 4 : 0, 0, last ? 4 : 0, 3),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: event.tone.fill(c),
          borderRadius: BorderRadius.horizontal(
            left: first ? round : Radius.zero,
            right: last ? round : Radius.zero,
          ),
        ),
        child: Text(
          first || day.weekday == DateTime.monday ? event.title : '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: event.tone.of(c),
            fontSize: _fms.by(_fms.text - 5, _fms.text - 4),
            height: 1.1,
            fontWeight: _fms.by(_fms.bold, _fms.semi),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      selected: on,
      label: [
        FmsDates.long(day, _fms),
        for (final FmsEvent event in events) event.title,
      ].join(', '),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => _pick(day),
        child: Container(
          height: narrow ? 50 : _fms.by(82, 74),
          padding: const EdgeInsets.only(top: 5),
          decoration: BoxDecoration(
            color: on ? c.primaryContainer : null,
            border: Border(
              top: BorderSide(color: c.outlineVariant, width: _fms.line),
            ),
          ),
          child: narrow
              ? Column(
                  children: [
                    number,
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 2,
                      children: [
                        for (final FmsEvent event in events.take(3))
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: event.tone.of(c),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ],
                )
              : ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    maxHeight: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 3),
                            child: number,
                          ),
                        ),
                        for (final FmsEvent event in events.take(room))
                          bar(event),
                        if (events.length > room)
                          Padding(
                            padding: const EdgeInsets.only(left: 9),
                            child: Text(
                              '+${events.length - room} ${_fms.say('lagi', 'more')}',
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(
                                color: c.onSurfaceVariant,
                                fontSize: _fms.text - 5,
                                fontWeight: _fms.semi,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int blanks = _month.weekday - 1;
    final int count = DateUtils.getDaysInMonth(_month.year, _month.month);
    final int weeks = ((blanks + count) / 7).ceil();
    final List<FmsEvent> chosen = _on(_day);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final bool narrow = box.maxWidth < 520;
        final Widget grid = Column(
          key: ValueKey<DateTime>(_month),
          children: [
            Row(
              children: [
                for (final String name in FmsDates.week(_fms))
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(narrow ? 0 : 9, 7, 0, 6),
                      child: Text(
                        name,
                        textAlign: narrow ? TextAlign.center : TextAlign.start,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: _fms.text - 3,
                          fontWeight: _fms.semi,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (int week = 0; week < weeks; week++)
              Row(
                children: [
                  for (int d = 0; d < 7; d++)
                    Expanded(
                      child: _cell(
                        DateTime(
                          _month.year,
                          _month.month,
                          week * 7 + d - blanks + 1,
                        ),
                        narrow,
                      ),
                    ),
                ],
              ),
          ],
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      '${FmsDates.months(_fms)[_month.month - 1]} ${_month.year}',
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: _fms.font(21),
                        fontWeight: _fms.by(_fms.heavy, _fms.semi),
                      ),
                    ),
                  ),
                ),
                FmsTextTap(
                  _fms.say('Hari ini', 'Today'),
                  color: c.onSurface,
                  onTap: () => _pick(_today),
                ),
                FmsIconTap(
                  Icons.chevron_left_rounded,
                  label: _fms.say('Bulan sebelumnya', 'Previous month'),
                  color: c.onSurface,
                  onTap: () => _turn(-1),
                ),
                FmsIconTap(
                  Icons.chevron_right_rounded,
                  label: _fms.say('Bulan berikutnya', 'Next month'),
                  color: c.onSurface,
                  onTap: () => _turn(1),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Material(
              color: c.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  widget.radius ?? _fms.by(_fms.boxRadius, _fms.radius + 2),
                ),
                side: BorderSide(color: c.outlineVariant, width: _fms.line),
              ),
              child: AnimatedSize(
                duration: _fms.time(260),
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: _fms.time(300),
                  layoutBuilder: (Widget? now, List<Widget> old) =>
                      now ?? const SizedBox.shrink(),
                  transitionBuilder: (Widget child, Animation<double> a) =>
                      FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: Offset(_fms.by(0.08, 0.02) * _dir, 0),
                            end: Offset.zero,
                          ).animate(a),
                          child: child,
                        ),
                      ),
                  child: grid,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              FmsDates.long(_day, _fms),
              style: TextStyle(
                color: c.onSurface,
                fontSize: _fms.by(_fms.text, _fms.text - 1),
                fontWeight: _fms.by(_fms.bold, _fms.semi),
              ),
            ),
            const SizedBox(height: 4),
            if (chosen.isEmpty)
              Text(
                _fms.say('Tidak ada acara.', 'Nothing planned.'),
                style: TextStyle(
                  color: c.onSurfaceVariant,
                  fontSize: _fms.text - 2,
                ),
              ),
            for (final FmsEvent event in chosen)
              SizedBox(
                height: _fms.by(36, 30),
                child: Row(
                  children: [
                    Container(
                      width: _fms.by(5, 3),
                      height: _fms.by(21, 17),
                      decoration: BoxDecoration(
                        color: event.tone.of(c),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 11),
                    SizedBox(
                      width: 92,
                      child: Text(
                        event.time ?? _fms.say('Seharian', 'All day'),
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: _fms.text - 2,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: _fms.by(_fms.text, _fms.text - 1),
                          fontWeight: _fms.by(_fms.semi, FontWeight.w400),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
