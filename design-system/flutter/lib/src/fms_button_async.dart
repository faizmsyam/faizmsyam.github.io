import 'package:material_ui/material_ui.dart';

enum _AsyncPhase { idle, busy, done, failed }

/// Runs [onPressed] and shows progress, success or failure inside the button.
class FmsAsyncButton extends StatefulWidget {
  const FmsAsyncButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.doneLabel = 'Berhasil',
    this.failedLabel = 'Gagal, coba lagi',
    this.width = 220,
    this.radius = 14,
  });

  final String label;
  final Future<void> Function() onPressed;
  final String doneLabel;
  final String failedLabel;
  final double width;
  final double radius;

  @override
  State<FmsAsyncButton> createState() => _FmsAsyncButtonState();
}

class _FmsAsyncButtonState extends State<FmsAsyncButton> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Color _success = Color(0xFF16794A);
  static const double _height = 56;

  _AsyncPhase _phase = _AsyncPhase.idle;

  Future<void> _run() async {
    if (_phase != _AsyncPhase.idle) return;
    setState(() => _phase = _AsyncPhase.busy);
    _AsyncPhase result = _AsyncPhase.done;
    try {
      await widget.onPressed();
    } catch (_) {
      result = _AsyncPhase.failed;
    }
    if (!mounted) return;
    setState(() => _phase = result);
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (mounted) setState(() => _phase = _AsyncPhase.idle);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool busy = _phase == _AsyncPhase.busy;
    final (Color fill, Color ink, String label) = switch (_phase) {
      _AsyncPhase.done => (_success, Colors.white, widget.doneLabel),
      _AsyncPhase.failed => (c.error, c.onError, widget.failedLabel),
      _ => (c.primary, c.onPrimary, widget.label),
    };

    return Semantics(
      button: true,
      liveRegion: true,
      label: busy ? 'Memproses' : label,
      excludeSemantics: true,
      onTap: _run,
      child: GestureDetector(
        onTap: _run,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 450),
          curve: _spring,
          width: busy ? _height : widget.width,
          height: _height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(
              busy ? _height / 2 : widget.radius,
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: busy
                ? SizedBox.square(
                    key: const ValueKey<String>('busy'),
                    dimension: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: ink,
                    ),
                  )
                : FittedBox(
                    key: ValueKey<_AsyncPhase>(_phase),
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_phase == _AsyncPhase.done) ...[
                          Icon(Icons.check_rounded, color: ink),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: TextStyle(
                            color: ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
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
}
