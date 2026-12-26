import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'fms_theme.dart';

/// Forgotten password in four steps: email, code, new password, done.
/// The lock lights up per digit, opens after the code and closes again with the new password.
class FmsResetScreen extends StatefulWidget {
  const FmsResetScreen({
    super.key,
    required this.onSendCode,
    required this.onVerify,
    required this.onSave,
    required this.onDone,
    this.onBack,
    this.minPassword = 8,
  });

  final Future<void> Function(String email) onSendCode;

  /// Completes with true when the code is right.
  final Future<bool> Function(String code) onVerify;

  /// Completes with null when the password is saved, or with a message.
  final Future<String?> Function(String password) onSave;
  final VoidCallback onDone;

  /// Back to the sign-in screen.
  final VoidCallback? onBack;
  final int minPassword;

  @override
  State<FmsResetScreen> createState() => _FmsResetScreenState();
}

class _FmsResetScreenState extends State<FmsResetScreen> {
  FmsTokens get _fms => FmsTokens.of(context);

  static final RegExp _mail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const String _failed = 'Belum berhasil. Coba lagi.';

  final TextEditingController _email = TextEditingController();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final List<FocusNode> _nodes = List.generate(3, (_) => FocusNode());
  int _step = 0;
  int _wait = 0;
  bool _busy = false;
  String? _error;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    for (final FocusNode node in _nodes) {
      node.dispose();
    }
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Keeps people from asking for ten codes in a row.
  void _rest() {
    _timer?.cancel();
    setState(() => _wait = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      setState(() => _wait--);
      if (_wait <= 0) timer.cancel();
    });
  }

  void _go(int step) {
    setState(() {
      _step = step;
      _error = null;
    });
    FocusScope.of(context).unfocus();
    if (step == 3) return;
    // The next field accepts focus only after this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nodes[step].requestFocus();
    });
  }

  void _complain(String message) {
    setState(() => _error = message);
    if (_step < 3) _nodes[_step].requestFocus();
  }

  /// Runs [job] once at a time. It returns a message when something is wrong.
  Future<void> _run(Future<String?> Function() job, VoidCallback next) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    String? message;
    try {
      message = await job();
    } on Exception {
      message = _failed;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (message != null) return _complain(message);
    next();
  }

  void _send() {
    final String email = _email.text.trim();
    if (!_mail.hasMatch(email)) {
      return _complain('Alamatnya belum lengkap. Contoh: rani@contoh.id');
    }
    _run(
      () async {
        await widget.onSendCode(email);
        return null;
      },
      () {
        _code.clear();
        _rest();
        _go(1);
      },
    );
  }

  void _verify(String code) {
    setState(() => _error = null);
    if (code.length < 6) return;
    _run(() async {
      if (await widget.onVerify(code)) return null;
      _code.clear();
      HapticFeedback.heavyImpact();
      return 'Kode salah. Periksa email terakhir.';
    }, () => _go(2));
  }

  void _save() {
    if (_password.text.length < widget.minPassword) {
      return _complain('Kata sandinya masih kurang panjang.');
    }
    _run(() => widget.onSave(_password.text), () {
      TextInput.finishAutofillContext();
      _password.clear();
      _code.clear();
      _go(3);
    });
  }

  Widget _button(
    String label,
    VoidCallback? onTap,
    Color fill,
    Color ink, {
    Color? line,
  }) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        minimumSize: Size.fromHeight(_fms.buttonHeight + _fms.by(6, 0)),
        backgroundColor: fill,
        foregroundColor: ink,
        disabledBackgroundColor: fill,
        disabledForegroundColor: ink,
        side: line == null ? null : BorderSide(color: line, width: _fms.line),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_fms.buttonRadius),
        ),
        textStyle: TextStyle(fontSize: _fms.text, fontWeight: _fms.bold),
      ),
      child: Text(label),
    );
  }

  Widget _panel(
    int step,
    String title,
    InlineSpan text,
    List<Widget> body,
    ColorScheme c,
  ) {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final bool plain = step == 3 && !_fms.corporate;
    final Color ink = plain ? c.onPrimary : c.onSurface;

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: plain
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          liveRegion: step == 3,
          child: Text(
            title,
            style: TextStyle(
              color: ink,
              fontSize: _fms.font(28),
              fontWeight: _fms.heavy,
              letterSpacing: -0.6,
              height: 1.15,
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text.rich(
          text,
          style: TextStyle(
            color: plain ? ink : c.onSurfaceVariant,
            fontSize: _fms.by(_fms.text, _fms.text - 1),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
        ...body,
      ],
    );

    return AnimatedSlide(
      offset: Offset((step - _step).toDouble(), 0),
      duration: _fms.time(550),
      curve: Curves.easeInOutCubic,
      child: ExcludeSemantics(
        excluding: step != _step,
        child: ExcludeFocus(
          excluding: step != _step,
          child: _fms.corporate
              ? Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20) + safe,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 400),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: c.surface,
                        border: Border.all(
                          color: c.outlineVariant,
                          width: _fms.line,
                        ),
                        borderRadius: BorderRadius.circular(_fms.boxRadius),
                      ),
                      child: content,
                    ),
                  ),
                )
              : Align(
                  alignment: Alignment.bottomCenter,
                  child: Material(
                    color: plain ? Colors.transparent : c.surface,
                    clipBehavior: Clip.antiAlias,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(_fms.radius * 2),
                    ),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        26,
                        28,
                        26,
                        22 + safe.bottom,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: plain ? 0 : 298),
                        child: content,
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  String? _errorAt(int step) => _step == step ? _error : null;

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextStyle strong = TextStyle(
      color: c.onSurface,
      fontWeight: _fms.by(_fms.bold, _fms.semi),
    );
    final double typed = math.min(
      1,
      _password.text.length / widget.minPassword,
    );

    return Material(
      color: _fms.by(c.primary, c.surfaceContainerHighest),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!_fms.corporate)
            AnimatedPositioned(
              duration: _fms.time(700),
              curve: Curves.easeInOutCubic,
              left: 0,
              right: 0,
              top: (_step == 3 ? 146 : 34) + MediaQuery.paddingOf(context).top,
              child: Center(
                child: AnimatedScale(
                  scale: _step == 3 ? 1.25 : 1,
                  duration: _fms.time(700),
                  curve: Curves.easeInOutCubic,
                  child: _ResetLock(
                    lit: _step == 1 ? _code.text.length : (_step == 0 ? 0 : 6),
                    raised: _step == 2,
                    open: _step == 2 ? 1 - typed : 0,
                    ticked: _step == 3,
                  ),
                ),
              ),
            ),
          AutofillGroup(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _panel(
                  0,
                  'Lupa kata sandi?',
                  const TextSpan(
                    text: 'Tulis email akunmu. Kami kirim kode untuk membuat kata sandi baru.',
                  ),
                  [
                    FmsEntry(
                      label: 'Email',
                      controller: _email,
                      focusNode: _nodes[0],
                      error: _errorAt(0),
                      autofill: AutofillHints.username,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (_) => setState(() => _error = null),
                      onSubmitted: _send,
                    ),
                    const SizedBox(height: 14),
                    _button(
                      _busy ? 'Sebentar' : 'Kirim kode',
                      _send,
                      c.primary,
                      c.onPrimary,
                    ),
                    if (widget.onBack != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Center(
                          child: FmsTextTap(
                            'Kembali ke halaman masuk',
                            onTap: widget.onBack,
                          ),
                        ),
                      ),
                  ],
                  c,
                ),
                // Never say whether an address has an account.
                _panel(
                  1,
                  'Masukkan kode',
                  TextSpan(
                    text: 'Kalau ',
                    children: [
                      TextSpan(text: _email.text.trim(), style: strong),
                      const TextSpan(
                        text: ' terdaftar, kodenya sudah kami kirim.',
                      ),
                    ],
                  ),
                  [
                    FmsEntry(
                      label: 'Kode 6 digit',
                      controller: _code,
                      focusNode: _nodes[1],
                      error: _errorAt(1),
                      autofill: AutofillHints.oneTimeCode,
                      keyboardType: TextInputType.number,
                      formatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      style: TextStyle(
                        fontSize: _fms.text + 4,
                        fontWeight: _fms.bold,
                        letterSpacing: 6,
                      ),
                      onChanged: _verify,
                    ),
                    const SizedBox(height: 14),
                    _button(
                      _wait > 0
                          ? 'Kirim ulang dalam $_wait detik'
                          : 'Kirim ulang',
                      _wait > 0
                          ? null
                          : () {
                              widget.onSendCode(_email.text.trim());
                              _rest();
                            },
                      c.surface,
                      _wait > 0 ? c.onSurfaceVariant : c.onSurface,
                      line: c.outlineVariant,
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: FmsTextTap(
                        'Ganti email',
                        color: c.onSurface,
                        onTap: () => _go(0),
                      ),
                    ),
                  ],
                  c,
                ),
                _panel(
                  2,
                  'Kata sandi baru',
                  TextSpan(
                    text:
                        'Minimal ${widget.minPassword} karakter, dan beda dari yang lama.',
                  ),
                  [
                    FmsEntry(
                      label: 'Kata sandi baru',
                      controller: _password,
                      focusNode: _nodes[2],
                      error: _errorAt(2),
                      secret: true,
                      autofill: AutofillHints.newPassword,
                      onChanged: (_) => setState(() => _error = null),
                      onSubmitted: _save,
                    ),
                    const SizedBox(height: 14),
                    _button(
                      _busy ? 'Sebentar' : 'Simpan kata sandi',
                      _save,
                      c.primary,
                      c.onPrimary,
                    ),
                  ],
                  c,
                ),
                _panel(
                  3,
                  'Kata sandi diganti',
                  const TextSpan(text: 'Masuk lagi dengan kata sandi barumu.'),
                  [
                    _button(
                      'Ke halaman masuk',
                      widget.onDone,
                      _fms.by(c.onPrimary, c.primary),
                      _fms.by(c.primary, c.onPrimary),
                    ),
                  ],
                  c,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The lock above the form. Every change glides to its new position.
class _ResetLock extends ImplicitlyAnimatedWidget {
  _ResetLock({
    required this.lit,
    required bool raised,
    required double open,
    required bool ticked,
  }) : pose = Offset(raised ? 1 : 0, open),
       tick = ticked ? 1 : 0,
       super(
         duration: const Duration(milliseconds: 500),
         curve: Curves.easeOut,
       );

  final int lit;

  /// How far the bow is lifted, and how far it is turned.
  final Offset pose;
  final double tick;

  @override
  ImplicitlyAnimatedWidgetState<_ResetLock> createState() => _ResetLockState();
}

class _ResetLockState extends AnimatedWidgetBaseState<_ResetLock> {
  Tween<Offset>? _pose;
  Tween<double>? _tick;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _pose = visitor(
      _pose,
      widget.pose,
      (dynamic value) => Tween<Offset>(begin: value as Offset),
    ) as Tween<Offset>?;
    _tick = visitor(
      _tick,
      widget.tick,
      (dynamic value) => Tween<double>(begin: value as double),
    ) as Tween<double>?;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: CustomPaint(
        size: const Size(192, 192),
        painter: _LockPainter(
          lit: widget.lit,
          pose: _pose!.evaluate(animation),
          tick: _tick!.evaluate(animation),
          body: c.onPrimary,
          light: c.primary,
        ),
      ),
    );
  }
}

class _LockPainter extends CustomPainter {
  const _LockPainter({
    required this.lit,
    required this.pose,
    required this.tick,
    required this.body,
    required this.light,
  });

  final int lit;
  final Offset pose;
  final double tick;
  final Color body;
  final Color light;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 160);
    final Paint fill = Paint()..color = body;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = body
      ..strokeWidth = 15;

    canvas
      ..save()
      ..translate(50, 80 - 15 * pose.dx)
      ..rotate(-0.454 * pose.dy)
      ..translate(-50, -80)
      ..drawPath(
        Path()
          ..moveTo(50, 84)
          ..lineTo(50, 56)
          ..arcToPoint(const Offset(110, 56), radius: const Radius.circular(30))
          ..lineTo(110, 84),
        stroke,
      )
      ..restore()
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(24, 78, 112, 76),
          const Radius.circular(22),
        ),
        fill,
      );

    final Color faint = Color.lerp(body, light, 0.26)!;
    for (int i = 0; i < 6; i++) {
      final bool on = i < lit;
      canvas.drawCircle(
        Offset(42 + 15.2 * i, 116),
        on ? 7 : 5.5,
        Paint()..color = (on ? light : faint).withValues(alpha: 1 - tick),
      );
    }

    if (tick == 0) return;
    final Path mark = Path()
      ..moveTo(62, 117)
      ..lineTo(75, 130)
      ..lineTo(99, 103);
    for (final part in mark.computeMetrics()) {
      canvas.drawPath(
        part.extractPath(0, part.length * tick),
        stroke
          ..color = light
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_LockPainter old) =>
      old.lit != lit ||
      old.pose != pose ||
      old.tick != tick ||
      old.body != body ||
      old.light != light;
}
