import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu langkah di [FmsWizard].
@immutable
class FmsWizardStep {
  const FmsWizardStep({
    required this.title,
    required this.child,
    this.canContinue,
  });

  final String title;
  final Widget child;

  /// Diperiksa sebelum lanjut, misalnya `() => form.currentState!.validate()`.
  final bool Function()? canContinue;
}

/// Form panjang yang dipecah per langkah.
class FmsWizard extends StatefulWidget {
  const FmsWizard({
    super.key,
    required this.steps,
    required this.onDone,
    required this.doneLabel,
  });

  final List<FmsWizardStep> steps;

  /// Dipanggil dari tombol di langkah terakhir.
  final VoidCallback onDone;
  final String doneLabel;

  @override
  State<FmsWizard> createState() => _FmsWizardState();
}

class _FmsWizardState extends State<FmsWizard> {
  FmsTokens get _fms => FmsTokens.of(context);

  int _at = 0;
  int _reached = 0; // how far the trail may jump
  int _dir = 1;

  void _go(int to) => setState(() {
    _dir = to < _at ? -1 : 1;
    _at = to;
    if (to > _reached) _reached = to;
  });

  void _next() {
    if (!(widget.steps[_at].canContinue?.call() ?? true)) return;
    _at < widget.steps.length - 1 ? _go(_at + 1) : widget.onDone();
  }

  Widget _trail(int i) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final double done = i < _at
        ? 1
        : i == _at
        ? 0.5
        : 0;
    return Expanded(
      child: Semantics(
        button: true,
        enabled: i <= _reached,
        selected: i == _at,
        child: InkWell(
          onTap: i <= _reached && i != _at ? () => _go(i) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: done, end: done),
                duration: _fms.time(500),
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double t, Widget? child) =>
                    LinearProgressIndicator(
                      value: t,
                      minHeight: _fms.by(5, 2),
                      color: c.primary,
                      backgroundColor: c.outlineVariant,
                    ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 4),
                child: Text(
                  widget.steps[i].title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: i == _at ? c.onSurface : c.onSurfaceVariant,
                    fontSize: _fms.text - 2,
                    fontWeight: i == _at ? _fms.bold : _fms.semi,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(String text, VoidCallback onTap, {required bool main}) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      child: Material(
        color: main ? c.primary : Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_fms.buttonRadius),
          side: main
              ? BorderSide.none
              : BorderSide(color: c.outlineVariant, width: _fms.line),
        ),
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: _fms.buttonHeight,
            padding: EdgeInsets.symmetric(horizontal: _fms.buttonPad),
            child: Center(
              widthFactor: 1,
              child: Text(
                text,
                style: TextStyle(
                  color: main ? c.onPrimary : c.onSurface,
                  fontSize: _fms.text,
                  fontWeight: _fms.by(_fms.bold, _fms.semi),
                ),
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
    final bool last = _at == widget.steps.length - 1;
    final Widget next = _button(
      last ? widget.doneLabel : _fms.say('Lanjut', 'Continue'),
      _next,
      main: true,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 8,
          children: [for (int i = 0; i < widget.steps.length; i++) _trail(i)],
        ),
        SizedBox(height: _fms.by(16, 14)),
        ClipRect(
          child: AnimatedSize(
            duration: _fms.time(320),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: _fms.time(320),
              layoutBuilder: (Widget? now, List<Widget> old) =>
                  now ?? const SizedBox.shrink(),
              transitionBuilder: (Widget child, Animation<double> a) =>
                  FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: Offset(_fms.by(0.2, 0.05) * _dir, 0),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: a,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                      child: child,
                    ),
                  ),
              child: Column(
                key: ValueKey<int>(_at),
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      widget.steps[_at].title,
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: _fms.font(22),
                        fontWeight: _fms.by(_fms.heavy, _fms.semi),
                      ),
                    ),
                  ),
                  SizedBox(height: _fms.by(14, 10)),
                  widget.steps[_at].child,
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: _fms.by(16, 14)),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 8,
          children: [
            if (_at > 0)
              _button(
                _fms.say('Kembali', 'Back'),
                () => _go(_at - 1),
                main: false,
              ),
            if (_fms.corporate) next else Expanded(child: next),
          ],
        ),
      ],
    );
  }
}
