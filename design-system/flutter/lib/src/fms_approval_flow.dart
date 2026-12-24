import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

enum FmsFlowState { upcoming, current, approved, rejected }

/// Satu langkah di [FmsApprovalFlow].
@immutable
class FmsFlowStep {
  const FmsFlowStep({
    required this.title,
    required this.person,
    this.note = '',
    this.state = FmsFlowState.upcoming,
    this.mine = false,
  });

  /// Jabatan atau nama tahapnya.
  final String title;
  final String person;

  /// Waktu keputusan atau keterangan menunggu.
  final String note;
  final FmsFlowState state;

  /// Giliran pembaca. Tombolnya hanya muncul di langkah ini.
  final bool mine;
}

/// Siapa sudah menyetujui, siapa ditunggu, dan siapa berikutnya.
class FmsApprovalFlow extends StatefulWidget {
  const FmsApprovalFlow({super.key, required this.steps, this.onDecide});

  final List<FmsFlowStep> steps;

  /// Nomor langkah, disetujui atau tidak, dan alasannya kalau ditolak.
  final void Function(int step, bool approved, String reason)? onDecide;

  @override
  State<FmsApprovalFlow> createState() => _FmsApprovalFlowState();
}

class _FmsApprovalFlowState extends State<FmsApprovalFlow> {
  final TextEditingController _reason = TextEditingController();
  late List<FmsFlowState> _states = _read();
  final Map<int, String> _notes = {};
  final Map<int, String> _reasons = {};
  bool _asking = false;

  List<FmsFlowState> _read() => [
    for (final FmsFlowStep s in widget.steps) s.state,
  ];

  @override
  void didUpdateWidget(FmsApprovalFlow old) {
    super.didUpdateWidget(old);
    if (old.steps == widget.steps) return;
    _states = _read();
    _notes.clear();
    _reasons.clear();
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _decide(int i, bool approved) async {
    final FmsTokens fms = FmsTokens.of(context);
    final String reason = approved ? '' : _reason.text.trim();
    if (!approved && reason.isEmpty) return;
    final TimeOfDay now = TimeOfDay.now();
    String two(int n) => n.toString().padLeft(2, '0');
    final String time = fms.say(
      'Hari ini, ${two(now.hour)}.${two(now.minute)}',
      'Today, ${two(now.hour)}:${two(now.minute)}',
    );
    setState(() {
      _asking = false;
      _states[i] = approved ? FmsFlowState.approved : FmsFlowState.rejected;
      _notes[i] = time;
      if (!approved) {
        _reasons[i] = reason;
        for (int n = i + 1; n < _states.length; n++) {
          _notes[n] = fms.say('Tidak dilanjutkan', 'Not needed');
        }
      }
    });
    widget.onDecide?.call(i, approved, reason);
    if (!approved || i + 1 >= _states.length) return;
    await Future<void>.delayed(fms.time(480)); // once the pipe has filled
    if (!mounted) return;
    setState(() {
      _states[i + 1] = FmsFlowState.current;
      _notes[i + 1] = fms.say('Menunggu keputusan', 'Waiting for a decision');
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      final bool wide = box.maxWidth >= widget.steps.length * 158;
      final List<Widget> steps = [
        for (int i = 0; i < widget.steps.length; i++) _step(context, i, wide),
      ];
      return wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final Widget s in steps) Expanded(child: s)],
            )
          : Column(mainAxisSize: MainAxisSize.min, children: steps);
    },
  );

  Widget _step(BuildContext context, int i, bool wide) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsFlowStep step = widget.steps[i];
    final FmsFlowState state = _states[i];
    final Color ok = FmsTone.ok.of(c);
    final double dot = fms.by(34, 26);
    final double pipe = fms.by(6, 2);
    final bool last = i == widget.steps.length - 1;
    final bool stopped =
        state == FmsFlowState.upcoming &&
        _states.contains(FmsFlowState.rejected);

    final Widget mark = AnimatedContainer(
      duration: fms.time(260),
      width: dot,
      height: dot,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (state) {
          FmsFlowState.approved => ok,
          FmsFlowState.rejected => c.error,
          FmsFlowState.current => c.primary,
          FmsFlowState.upcoming => c.surfaceContainerHighest,
        },
        border: state == FmsFlowState.upcoming
            ? Border.all(color: c.outlineVariant, width: fms.line)
            : null,
        boxShadow: state == FmsFlowState.current
            ? [
                BoxShadow(
                  color: fms.by(
                    c.primary.withValues(alpha: 0.3),
                    c.primaryContainer,
                  ),
                  spreadRadius: fms.by(4, 3),
                ),
              ]
            : null,
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: fms.time(420),
          switchInCurve: fms.spring,
          transitionBuilder: (Widget child, Animation<double> a) =>
              ScaleTransition(scale: a, child: child),
          child: switch (state) {
            FmsFlowState.approved || FmsFlowState.rejected => Icon(
              state == FmsFlowState.approved
                  ? Icons.check_rounded
                  : Icons.close_rounded,
              key: ValueKey<FmsFlowState>(state),
              size: fms.by(21, 16),
              color: c.surface,
            ),
            _ => Text(
              '${i + 1}',
              style: TextStyle(
                color: state == FmsFlowState.current
                    ? c.onPrimary
                    : c.onSurfaceVariant,
                fontSize: fms.by(fms.text, fms.text - 2),
                height: 1,
                fontWeight: fms.bold,
              ),
            ),
          },
        ),
      ),
    );

    // The pipe to the next step fills up when this one is settled.
    final Widget line = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: state == FmsFlowState.approved ? 1 : 0),
      duration: fms.time(550),
      curve: Curves.easeInOut,
      builder: (BuildContext context, double t, Widget? _) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          gradient: LinearGradient(
            begin: wide ? Alignment.centerLeft : Alignment.topCenter,
            end: wide ? Alignment.centerRight : Alignment.bottomCenter,
            colors: [ok, ok, c.outlineVariant, c.outlineVariant],
            stops: [0, t, t, 1],
          ),
        ),
        child: SizedBox(
          width: wide ? double.infinity : pipe,
          height: wide ? pipe : double.infinity,
        ),
      ),
    );

    final Color tone = switch (state) {
      FmsFlowState.approved => ok,
      FmsFlowState.rejected => c.error,
      _ => c.onSurfaceVariant,
    };
    final Widget words = Opacity(
      opacity: stopped ? 0.55 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            step.title,
            style: TextStyle(
              color: c.onSurface,
              fontSize: fms.by(fms.text, fms.text - 1),
              fontWeight: fms.bold,
              height: 1.5,
            ),
          ),
          Text(
            step.person,
            style: TextStyle(
              color: c.onSurface,
              fontSize: fms.text - 1,
              height: 1.5,
            ),
          ),
          Text(
            _notes[i] ?? step.note,
            style: TextStyle(color: tone, fontSize: fms.text - 2, height: 1.5),
          ),
          if (_reasons[i] != null)
            Text(
              _reasons[i]!,
              style: TextStyle(color: c.onSurface, fontSize: fms.text - 1),
            ),
          if (step.mine && state == FmsFlowState.current)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _buttons(context, i),
            ),
        ],
      ),
    );

    return Semantics(
      container: true,
      selected: state == FmsFlowState.current,
      child: wide
          ? Padding(
              padding: EdgeInsets.only(right: last ? 0 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      mark,
                      if (!last) Expanded(child: line),
                    ],
                  ),
                  words,
                ],
              ),
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  Column(
                    children: [
                      mark,
                      if (!last)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: line,
                          ),
                        ),
                    ],
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: fms.by(4, 1),
                        bottom: last ? 0 : 18,
                      ),
                      child: words,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  /// Saying no needs a reason.
  Widget _buttons(BuildContext context, int i) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    Widget button(String label, Color? fill, VoidCallback onTap) =>
        FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            minimumSize: Size(0, fms.buttonHeight - 6),
            padding: EdgeInsets.symmetric(horizontal: fms.buttonPad - 6),
            backgroundColor:
                fill ?? fms.by(c.surfaceContainerHighest, c.surface),
            foregroundColor: fill == null ? c.onSurface : c.surface,
            side: fill == null && fms.corporate
                ? BorderSide(color: c.outlineVariant)
                : null,
          ),
          child: Text(label),
        );

    if (!_asking) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          button(
            fms.say('Setujui', 'Approve'),
            fms.by(FmsTone.ok.of(c), c.primary),
            () => _decide(i, true),
          ),
          button(
            fms.say('Tolak', 'Reject'),
            null,
            () => setState(() => _asking = true),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        FmsFieldBox(
          active: true,
          child: FmsPlainInput(
            controller: _reason,
            autofocus: true,
            hint: fms.say('Kenapa ditolak?', 'Why is it rejected?'),
            onSubmitted: () => _decide(i, false),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            button(
              fms.say('Tolak', 'Reject'),
              c.error,
              () => _decide(i, false),
            ),
            button(
              fms.say('Batal', 'Cancel'),
              null,
              () => setState(() => _asking = false),
            ),
          ],
        ),
      ],
    );
  }
}
