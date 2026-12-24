import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Stacked toasts with an optional undo action. Call [FmsToast.show].
class FmsToast {
  const FmsToast._({
    required this.id,
    required this.message,
    required this.danger,
    required this.life,
    this.actionLabel,
    this.onAction,
  });

  final int id;
  final String message;
  final bool danger;
  final Duration life;
  final String? actionLabel;
  final VoidCallback? onAction;

  static final ValueNotifier<List<FmsToast>> _queue =
      ValueNotifier<List<FmsToast>>(const []);
  static OverlayEntry? _entry;
  static int _next = 0;

  static void show(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    bool danger = false,
    Duration life = const Duration(seconds: 5),
  }) {
    if (_entry == null) {
      _entry = OverlayEntry(builder: (_) => const _ToastStack());
      Overlay.of(context, rootOverlay: true).insert(_entry!);
    }
    _queue.value = [
      ..._queue.value,
      FmsToast._(
        id: _next++,
        message: message,
        danger: danger,
        life: life,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    ];
  }

  static void _remove(int id) {
    _queue.value = [
      for (final FmsToast toast in _queue.value)
        if (toast.id != id) toast,
    ];
    if (_queue.value.isNotEmpty) return;
    _entry?.remove();
    _entry = null;
  }
}

class _ToastStack extends StatelessWidget {
  const _ToastStack();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 18 + MediaQuery.paddingOf(context).bottom,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: ValueListenableBuilder<List<FmsToast>>(
            valueListenable: FmsToast._queue,
            builder: (BuildContext context, List<FmsToast> all, _) => Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                for (final (int i, FmsToast toast) in all.indexed)
                  _ToastCard(
                    key: ValueKey<int>(toast.id),
                    toast: toast,
                    depth: all.length - 1 - i,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastCard extends StatefulWidget {
  const _ToastCard({super.key, required this.toast, required this.depth});

  final FmsToast toast;

  /// Zero for the newest toast, one for the toast behind it, and so on.
  final int depth;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);

  static const Color _success = Color(0xFF16794A);

  late final AnimationController _life =
      AnimationController(vsync: this, duration: widget.toast.life)
        ..addStatusListener((AnimationStatus status) {
          if (status == AnimationStatus.completed) _close();
        });
  bool _entered = false;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _life.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _entered = true);
    });
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  void _close() {
    if (_leaving) return;
    setState(() => _leaving = true);
    Timer(_fms.time(220), () => FmsToast._remove(widget.toast.id));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsToast toast = widget.toast;
    final String? action = toast.actionLabel;
    final Color mark = toast.danger ? c.error : _success;

    return AnimatedSlide(
      offset: Offset(0, _entered ? widget.depth * -0.22 : 1.6),
      duration: _fms.duration,
      curve: _fms.spring,
      child: AnimatedScale(
        scale: 1 - widget.depth.clamp(0, 3) * 0.06,
        duration: _fms.duration,
        curve: _fms.spring,
        child: AnimatedOpacity(
          opacity: _leaving || widget.depth > 2 ? 0 : 1,
          duration: _fms.time(220),
          child: Dismissible(
            key: ValueKey<int>(toast.id),
            onDismissed: (_) => FmsToast._remove(toast.id),
            child: Material(
              color: c.onSurface,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: Semantics(
                liveRegion: true,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                      child: Row(
                        children: [
                          CircleAvatar(radius: 6, backgroundColor: mark),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                toast.message,
                                style: TextStyle(
                                  color: c.surface,
                                  fontSize: _fms.text,
                                  fontWeight: _fms.semi,
                                ),
                              ),
                            ),
                          ),
                          if (action != null)
                            TextButton(
                              onPressed: () {
                                toast.onAction?.call();
                                _close();
                              },
                              // The toast is dark in light mode and light in dark
                              // mode, so the plain brand color would be unreadable.
                              style: TextButton.styleFrom(
                                foregroundColor: Color.lerp(
                                  c.surface,
                                  c.primary,
                                  0.45,
                                ),
                              ),
                              child: Text(
                                action,
                                style: TextStyle(
                                  fontSize: _fms.text,
                                  fontWeight: _fms.heavy,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // The shrinking line is the timer.
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 4,
                      child: AnimatedBuilder(
                        animation: _life,
                        builder: (BuildContext context, Widget? child) =>
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: 1 - _life.value,
                              child: child,
                            ),
                        child: ColoredBox(color: mark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
