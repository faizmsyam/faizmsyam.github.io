import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu pertanyaan dengan jawaban 0 sampai 10.
class FmsNps extends StatefulWidget {
  const FmsNps({
    super.key,
    required this.question,
    required this.onSubmit,
    this.low,
    this.high,
  });

  final String question;

  /// Teks di kedua ujung.
  final String? low;
  final String? high;
  final void Function(int value, String note) onSubmit;

  @override
  State<FmsNps> createState() => _FmsNpsState();
}

class _FmsNpsState extends State<FmsNps> {
  final TextEditingController _note = TextEditingController();
  int? _value;
  int? _hover;
  bool _sent = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final int mood = _hover ?? _value ?? 5;
    final int value = _value ?? 5;
    final TextStyle soft = TextStyle(
      color: c.onSurfaceVariant,
      fontSize: fms.text - 2,
    );

    Widget number(int n) {
      final bool on = n == _value;
      return Expanded(
        child: Semantics(
          inMutuallyExclusiveGroup: true,
          checked: on,
          label: '$n',
          excludeSemantics: true,
          child: Padding(
            padding: EdgeInsets.only(left: n == 0 ? 0 : fms.by(0, 4)),
            child: Material(
              color: on ? fms.by(c.onSurface, c.primary) : Colors.transparent,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(fms.buttonRadius),
                side: fms.corporate && !on
                    ? BorderSide(color: c.outlineVariant)
                    : BorderSide.none,
              ),
              child: InkWell(
                onHover: (bool over) =>
                    setState(() => _hover = over ? n : null),
                onTap: _sent
                    ? null
                    : () => setState(() {
                        _value = n;
                        _hover = null;
                      }),
                child: SizedBox(
                  height: fms.by(48, 38),
                  child: Center(
                    child: Text(
                      '$n',
                      style: TextStyle(
                        color: on
                            ? fms.by(c.surface, c.onPrimary)
                            : c.onSurface,
                        fontSize: fms.by(fms.text, fms.text - 1),
                        fontWeight: fms.by(
                          fms.bold,
                          on ? fms.semi : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.question,
            style: TextStyle(
              color: c.onSurface,
              fontSize: fms.text + fms.by(3, 0),
              height: 1.35,
              fontWeight: fms.by(fms.heavy, fms.semi),
            ),
          ),
          SizedBox(height: fms.by(14, 12)),
          // The face slides to the number and feels what it says.
          if (!fms.corporate)
            ExcludeSemantics(
              child: AnimatedAlign(
                duration: fms.time(480),
                curve: fms.spring,
                alignment: Alignment(mood / 5 - 1, 0),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: mood.toDouble()),
                  duration: fms.time(360),
                  builder: (BuildContext context, double t, Widget? _) =>
                      Transform.rotate(
                        angle: (t - 5) * 0.035,
                        child: CustomPaint(
                          size: const Size.square(56),
                          painter: _MoodPainter(t / 10, c.primary, c.onPrimary),
                        ),
                      ),
                ),
              ),
            ),
          SizedBox(height: fms.by(10, 0)),
          DecoratedBox(
            decoration: BoxDecoration(
              color: fms.by(c.surfaceContainerHighest, Colors.transparent),
              borderRadius: BorderRadius.circular(fms.buttonRadius),
            ),
            child: Row(children: [for (int n = 0; n <= 10; n++) number(n)]),
          ),
          const SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.low ?? '', style: soft),
              Text(widget.high ?? '', style: soft),
            ],
          ),
          AnimatedSize(
            duration: fms.time(300),
            alignment: Alignment.topCenter,
            child: _value == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: _sent
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: c.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(
                                fms.buttonRadius,
                              ),
                            ),
                            child: Text(
                              fms.say(
                                'Terima kasih. Jawabanmu sudah masuk.',
                                'Thank you. Your answer is in.',
                              ),
                              style: TextStyle(
                                color: c.onSurface,
                                fontSize: fms.text,
                                fontWeight: fms.bold,
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 14,
                            children: [
                              FmsFieldBox(
                                label: value < 7
                                    ? fms.say(
                                        'Apa yang paling mengganggu?',
                                        'What bothered you most?',
                                      )
                                    : value < 9
                                    ? fms.say(
                                        'Apa yang perlu diperbaiki?',
                                        'What could be better?',
                                      )
                                    : fms.say(
                                        'Apa yang paling kamu suka?',
                                        'What did you like most?',
                                      ),
                                child: FmsPlainInput(
                                  controller: _note,
                                  lines: 2,
                                ),
                              ),
                              FilledButton(
                                onPressed: () {
                                  setState(() => _sent = true);
                                  widget.onSubmit(value, _note.text.trim());
                                },
                                child: Text(fms.say('Kirim', 'Send')),
                              ),
                            ],
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Wajah yang berubah dari cemberut ke tersenyum mengikuti [mood] 0 sampai 1.
class _MoodPainter extends CustomPainter {
  const _MoodPainter(this.mood, this.face, this.ink);

  final double mood;
  final Color face;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 60);
    canvas.drawCircle(const Offset(30, 30), 28, Paint()..color = face);
    final Paint dot = Paint()..color = ink;
    canvas
      ..drawCircle(const Offset(21, 25), 3.6, dot)
      ..drawCircle(const Offset(39, 25), 3.6, dot);
    final double end = 44 - mood * 7;
    canvas.drawPath(
      Path()
        ..moveTo(20 - mood * 3, end)
        ..quadraticBezierTo(30, 32 + mood * 23, 40 + mood * 3, end),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_MoodPainter old) => old.mood != mood || old.face != face;
}
