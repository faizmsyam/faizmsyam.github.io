import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'fms_theme.dart';

/// Sign-up form with a member card that fills in while people type.
/// The card turns over once the account exists.
class FmsRegisterScreen extends StatefulWidget {
  const FmsRegisterScreen({
    super.key,
    required this.onRegister,
    required this.onResend,
    this.onSignIn,
    this.onTerms,
    this.minPassword = 8,
  });

  /// Completes with null when the account exists, or with a message for the email field.
  final Future<String?> Function(String name, String email, String password)
  onRegister;
  final ValueChanged<String> onResend;
  final VoidCallback? onSignIn;
  final VoidCallback? onTerms;
  final int minPassword;

  @override
  State<FmsRegisterScreen> createState() => _FmsRegisterScreenState();
}

class _FmsRegisterScreenState extends State<FmsRegisterScreen>
    with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);

  static final RegExp _mail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final List<FocusNode> _nodes = List.generate(3, (_) => FocusNode());
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  /// Fields that may show their error: the ones people have left or submitted.
  final Set<int> _shown = {};
  bool _agreed = false;
  bool _busy = false;
  bool _done = false;
  String? _failed;
  String? _refused;
  int _ready = 0;
  int _wait = 0;
  Timer? _timer;

  List<String?> get _problems => [
    _name.text.trim().isEmpty ? 'Tulis nama lengkapmu.' : null,
    _refused ??
        (_mail.hasMatch(_email.text.trim())
            ? null
            : 'Alamatnya belum lengkap. Contoh: rani@contoh.id'),
    _password.text.length < widget.minPassword
        ? 'Kata sandinya masih kurang panjang.'
        : null,
    _agreed ? null : 'Centang dulu untuk lanjut.',
  ];

  @override
  void initState() {
    super.initState();
    final List<TextEditingController> texts = [_name, _email, _password];
    for (final (int i, FocusNode node) in _nodes.indexed) {
      node.addListener(() {
        if (node.hasFocus || texts[i].text.isEmpty) return;
        setState(() => _shown.add(i));
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _hop.dispose();
    for (final FocusNode node in _nodes) {
      node.dispose();
    }
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _changed([VoidCallback? change]) {
    setState(() => change?.call());
    final int ready = _problems.where((String? p) => p == null).length;
    if (ready > _ready && _fms.lively) _hop.forward(from: 0);
    _ready = ready;
  }

  /// Keeps people from asking for ten emails in a row.
  void _rest() {
    _timer?.cancel();
    setState(() => _wait = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      setState(() => _wait--);
      if (_wait <= 0) timer.cancel();
    });
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _shown.addAll([0, 1, 2, 3]);
      _failed = null;
    });
    final int wrong = _problems.indexWhere((String? p) => p != null);
    if (wrong >= 0) {
      if (wrong < 3) _nodes[wrong].requestFocus();
      return;
    }
    setState(() => _busy = true);
    try {
      _refused = await widget.onRegister(
        _name.text.trim(),
        _email.text.trim(),
        _password.text,
      );
      _done = _refused == null;
    } on Exception {
      _failed = 'Belum berhasil mendaftar. Coba lagi.';
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (_refused != null) _nodes[1].requestFocus();
    if (!_done) return;
    TextInput.finishAutofillContext();
    FocusScope.of(context).unfocus();
    _rest();
  }

  String? _error(int i) => _shown.contains(i) ? _problems[i] : null;

  Widget _button(String label, VoidCallback? onTap, Color fill, Color ink) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        minimumSize: Size.fromHeight(_fms.buttonHeight + _fms.by(6, 0)),
        backgroundColor: fill,
        foregroundColor: ink,
        disabledBackgroundColor: ink.withValues(alpha: 0.12),
        disabledForegroundColor: ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_fms.buttonRadius),
        ),
        textStyle: TextStyle(fontSize: _fms.text, fontWeight: _fms.bold),
      ),
      child: Text(label),
    );
  }

  Widget _title(String text, Color color) => Semantics(
    header: true,
    child: Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: _fms.font(28),
        fontWeight: _fms.heavy,
        letterSpacing: -0.6,
        height: 1.15,
      ),
    ),
  );

  Widget _form(ColorScheme c) {
    final double gap = _fms.by(10, 14);
    final bool long = _password.text.length >= widget.minPassword;
    final Color hint = long ? FmsTone.ok.of(c) : c.onSurfaceVariant;
    return AutofillGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title('Buat akun', c.onSurface),
          const SizedBox(height: 16),
          FmsEntry(
            label: 'Nama lengkap',
            controller: _name,
            focusNode: _nodes[0],
            error: _error(0),
            autofill: AutofillHints.name,
            keyboardType: TextInputType.name,
            onChanged: (_) => _changed(),
          ),
          SizedBox(height: gap),
          FmsEntry(
            label: 'Email',
            controller: _email,
            focusNode: _nodes[1],
            error: _error(1),
            autofill: AutofillHints.email,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) => _changed(() => _refused = null),
          ),
          SizedBox(height: gap),
          FmsEntry(
            label: 'Kata sandi',
            controller: _password,
            focusNode: _nodes[2],
            error: _error(2),
            secret: true,
            autofill: AutofillHints.newPassword,
            onChanged: (_) => _changed(),
            onSubmitted: _submit,
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Minimal ${widget.minPassword} karakter',
                  style: TextStyle(color: hint, fontSize: _fms.text - 2),
                ),
              ),
              // One notch per character until the password is long enough.
              for (int i = 0; i < widget.minPassword; i++)
                AnimatedContainer(
                  duration: _fms.time(150),
                  width: 9,
                  height: _fms.by(6, 4),
                  margin: const EdgeInsets.only(left: 3),
                  color: i >= _password.text.length
                      ? c.outlineVariant
                      : long
                      ? hint
                      : c.onPrimaryContainer,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  checked: _agreed,
                  child: InkWell(
                    onTap: () => _changed(() => _agreed = !_agreed),
                    borderRadius: BorderRadius.circular(_fms.smallRadius),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          FmsTick(value: _agreed),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Saya setuju dengan syarat layanan',
                              style: TextStyle(
                                color: c.onSurface,
                                fontSize: _fms.text,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.onTerms != null)
                FmsTextTap('Baca', onTap: widget.onTerms),
            ],
          ),
          if (_error(3) ?? _failed case final String note)
            Semantics(
              liveRegion: true,
              child: Text(
                note,
                style: TextStyle(
                  color: c.error,
                  fontSize: _fms.text - 2,
                  fontWeight: _fms.by(_fms.semi, FontWeight.w400),
                ),
              ),
            ),
          SizedBox(height: _fms.by(8, 12)),
          _button(
            _busy ? 'Mendaftarkan' : 'Daftar',
            _submit,
            c.primary,
            c.onPrimary,
          ),
          if (widget.onSignIn != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Sudah punya akun?',
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: _fms.text - 1,
                    ),
                  ),
                  FmsTextTap('Masuk', onTap: widget.onSignIn),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _sent(ColorScheme c) {
    final Color ink = _fms.by(c.onPrimary, c.onSurface);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: _fms.by(
        CrossAxisAlignment.center,
        CrossAxisAlignment.start,
      ),
      children: [
        Semantics(liveRegion: true, child: _title('Cek emailmu', ink)),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            text: 'Tautan aktivasi sudah dikirim ke ',
            children: [
              TextSpan(
                text: _email.text.trim(),
                style: TextStyle(fontWeight: _fms.bold),
              ),
            ],
          ),
          textAlign: _fms.by(TextAlign.center, TextAlign.start),
          style: TextStyle(color: ink, fontSize: _fms.text, height: 1.5),
        ),
        const SizedBox(height: 20),
        _button(
          _wait > 0 ? 'Kirim ulang dalam $_wait detik' : 'Kirim ulang',
          _wait > 0
              ? null
              : () {
                  widget.onResend(_email.text.trim());
                  _rest();
                },
          _fms.by(c.onPrimary, c.primary),
          _wait > 0 ? ink : _fms.by(c.primary, c.onPrimary),
        ),
        const SizedBox(height: 4),
        Center(
          child: FmsTextTap(
            'Ganti email',
            color: ink,
            onTap: () {
              _timer?.cancel();
              setState(() => _done = false);
              // The form accepts focus only after this frame.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _nodes[1].requestFocus();
              });
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final EdgeInsets safe = MediaQuery.paddingOf(context);

    if (_fms.corporate) {
      return Material(
        color: c.surfaceContainerHighest,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20) + safe,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: c.surface,
                border: Border.all(color: c.outlineVariant, width: _fms.line),
                borderRadius: BorderRadius.circular(_fms.boxRadius),
              ),
              child: _done ? _sent(c) : _form(c),
            ),
          ),
        ),
      );
    }

    return Material(
      color: c.primary,
      clipBehavior: Clip.hardEdge,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedPositioned(
            duration: _fms.time(800),
            curve: Curves.easeInOutCubic,
            left: 0,
            right: 0,
            top: (_done ? 144 : 28) + safe.top,
            child: Center(
              child: AnimatedBuilder(
                animation: _hop,
                builder: (BuildContext context, Widget? child) =>
                    Transform.translate(
                      offset: Offset(0, -12 * math.sin(_hop.value * math.pi)),
                      child: child,
                    ),
                child: _RegisterCard(
                  name: _name.text.trim(),
                  email: _email.text.trim(),
                  ready: [for (final String? p in _problems) p == null],
                  turned: _done,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: IgnorePointer(
              ignoring: !_done,
              child: ExcludeSemantics(
                excluding: !_done,
                child: ExcludeFocus(
                  excluding: !_done,
                  child: AnimatedOpacity(
                    opacity: _done ? 1 : 0,
                    duration: _fms.time(500),
                    curve: const Interval(0.5, 1),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(26, 0, 26, 26 + safe.bottom),
                      child: _sent(c),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: ExcludeFocus(
              excluding: _done,
              child: ExcludeSemantics(
                excluding: _done,
                child: AnimatedSlide(
                  offset: Offset(0, _done ? 1.02 : 0),
                  duration: _fms.time(600),
                  curve: Curves.easeInOutCubic,
                  child: Material(
                    color: c.surface,
                    clipBehavior: Clip.antiAlias,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(_fms.radius * 2),
                    ),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        26,
                        24,
                        26,
                        12 + safe.bottom,
                      ),
                      child: _form(c),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The member card. Decoration only: everything on it is also in the form.
class _RegisterCard extends StatelessWidget {
  const _RegisterCard({
    required this.name,
    required this.email,
    required this.ready,
    required this.turned,
  });

  final String name;
  final String email;
  final List<bool> ready;
  final bool turned;

  static String _initials(String name) {
    final List<String> parts = name.split(RegExp(r'\s+'))
      ..removeWhere((String part) => part.isEmpty);
    if (parts.isEmpty) return '';
    return [
      parts.first,
      if (parts.length > 1) parts.last,
    ].map((String part) => part.characters.first).join().toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final Color faint = Color.lerp(c.onPrimary, c.primary, 0.3)!;
    final String initials = _initials(name);

    Widget line(String text, double share, double size, FontWeight weight) =>
        SizedBox(
          height: 22,
          child: text.isEmpty
              ? FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: share,
                  child: Center(
                    child: Container(
                      height: 9,
                      decoration: BoxDecoration(
                        color: faint,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                )
              : Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: c.primary,
                    fontSize: size,
                    fontWeight: weight,
                    height: 1.35,
                  ),
                ),
        );

    final Widget front = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.primary,
                shape: BoxShape.circle,
              ),
              child: initials.isEmpty
                  ? Icon(Icons.add_rounded, color: c.onPrimary)
                  : Text(
                      initials,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        color: c.onPrimary,
                        fontSize: 16,
                        fontWeight: fms.heavy,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  line(name, 0.74, 16, fms.heavy),
                  line(email, 1, 13, FontWeight.w400),
                ],
              ),
            ),
          ],
        ),
        Row(
          children: [
            for (final (int i, bool on) in ready.indexed)
              Expanded(
                child: Container(
                  height: 7,
                  margin: EdgeInsets.only(left: i == 0 ? 0 : 5),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: faint,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: AnimatedFractionallySizedBox(
                    duration: fms.time(400),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.centerLeft,
                    widthFactor: on ? 1 : 0,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );

    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: turned ? 1 : 0),
        duration: fms.time(800),
        curve: Curves.easeInOutCubic,
        builder: (BuildContext context, double t, Widget? child) {
          final bool back = t > 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0011)
              ..rotateZ(-0.07 * (1 - t))
              ..rotateY(math.pi * (back ? t - 1 : t)),
            child: Transform.scale(
              scale: 1 + 0.18 * t,
              child: Container(
                width: 232,
                height: 122,
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: c.onPrimary,
                  borderRadius: BorderRadius.circular(fms.radius * 1.2),
                ),
                child: back
                    ? Icon(Icons.check_rounded, size: 84, color: c.primary)
                    : child,
              ),
            ),
          );
        },
        child: front,
      ),
    );
  }
}
