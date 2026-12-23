import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Phone number, one-time code and welcome in one screen.
/// The circle climbs with every step and floods the screen at the end.
class FmsLoginScreen extends StatefulWidget {
  const FmsLoginScreen({
    super.key,
    required this.onSendCode,
    required this.onVerify,
    required this.onDone,
    this.name = 'Rani',
    this.radius = 14,
  });

  final Future<void> Function(String phone) onSendCode;

  /// Completes with true when the code is right.
  final Future<bool> Function(String code) onVerify;
  final VoidCallback onDone;
  final String name;
  final double radius;

  @override
  State<FmsLoginScreen> createState() => _FmsLoginScreenState();
}

class _FmsLoginScreenState extends State<FmsLoginScreen> {
  static const Color _success = Color(0xFF16794A);
  static const Duration _time = Duration(milliseconds: 600);

  final TextEditingController _phone = TextEditingController();
  final TextEditingController _code = TextEditingController();
  int _step = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_phone.text.length < 9 || _busy) return;
    setState(() => _busy = true);
    await widget.onSendCode('+62${_phone.text}');
    if (!mounted) return;
    setState(() {
      _busy = false;
      _step = 1;
    });
  }

  Future<void> _verify(String code) async {
    setState(() => _error = null);
    if (code.length < 6 || _busy) return;
    _busy = true;
    final bool ok = await widget.onVerify(code);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) {
        _step = 2;
        FocusScope.of(context).unfocus();
      } else {
        _error = 'Kode salah. Periksa SMS terakhir.';
        _code.clear();
        HapticFeedback.heavyImpact();
      }
    });
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required ColorScheme c,
    String? prefix,
    String? error,
    bool code = false,
    ValueChanged<String>? onChanged,
  }) {
    final UnderlineInputBorder border = UnderlineInputBorder(
      borderRadius: BorderRadius.circular(widget.radius),
      borderSide: BorderSide.none,
    );

    return TextField(
      controller: controller,
      onChanged: onChanged,
      cursorColor: c.onSurface,
      keyboardType: TextInputType.number,
      textAlign: code ? TextAlign.center : TextAlign.start,
      autofillHints: [
        if (code) AutofillHints.oneTimeCode else AutofillHints.telephoneNumber,
      ],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(code ? 6 : 12),
      ],
      style: TextStyle(
        color: c.onSurface,
        fontSize: code ? 26 : 18,
        letterSpacing: code ? 10 : 0,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: c.onSurfaceVariant, letterSpacing: 0),
        floatingLabelStyle: TextStyle(
          color: error == null ? c.onSurfaceVariant : c.error,
          letterSpacing: 0,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixText: prefix,
        errorText: error,
        filled: true,
        fillColor: c.surfaceContainerHighest,
        border: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: c.onSurface, width: 2),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(color: c.error, width: 2),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: BorderSide(color: c.error, width: 2),
        ),
      ),
    );
  }

  Widget _panel(
    int step,
    String title,
    String text,
    List<Widget> body,
    ColorScheme c,
  ) {
    final double inset = MediaQuery.paddingOf(context).bottom;

    return AnimatedSlide(
      offset: Offset((step - _step).toDouble(), 0),
      duration: _time,
      curve: Curves.easeInOutCubic,
      child: ExcludeFocus(
        excluding: step != _step,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 364 + inset,
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(26, 30, 26, 26 + inset),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(widget.radius * 2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  text,
                  style: TextStyle(color: c.onSurfaceVariant, fontSize: 16),
                ),
                const SizedBox(height: 24),
                ...body,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _welcome(ColorScheme c) {
    return AnimatedOpacity(
      opacity: _step == 2 ? 1 : 0,
      duration: _time,
      child: IgnorePointer(
        ignoring: _step != 2,
        child: SafeArea(
          minimum: const EdgeInsets.all(26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              AnimatedScale(
                scale: _step == 2 ? 1 : 0.4,
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutBack,
                child: const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 120,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Halo, ${widget.name}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Text(
                'Kasir siap dipakai.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              const Spacer(),
              _button('Buka kasir', widget.onDone, Colors.white, _success),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(String label, VoidCallback? onTap, Color fill, Color ink) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: fill,
        foregroundColor: ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(widget.radius),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final (Offset shift, double scale) = switch (_step) {
      0 => (const Offset(0, 0.27), 1.0),
      1 => (const Offset(0.5, -0.2), 0.7),
      _ => (Offset.zero, 12.0),
    };

    return Material(
      color: c.primary,
      clipBehavior: Clip.hardEdge,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 70,
            child: Center(
              child: AnimatedSlide(
                offset: shift,
                duration: _time,
                curve: Curves.easeInOutCubic,
                child: AnimatedScale(
                  scale: scale,
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeInOutCubic,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _step == 2 ? _success : c.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          _panel(0, 'Masuk ke kasir', 'Kami kirim kode 6 digit lewat SMS.', [
            _field(controller: _phone, label: 'Nomor HP', prefix: '+62 ', c: c),
            const Spacer(),
            _button(
              _busy ? 'Mengirim' : 'Kirim kode',
              _send,
              c.primary,
              c.onPrimary,
            ),
          ], c),
          _panel(1, 'Cek SMS kamu', 'Kode dikirim ke +62 ${_phone.text}', [
            _field(
              controller: _code,
              label: 'Kode 6 digit',
              code: true,
              error: _error,
              onChanged: _verify,
              c: c,
            ),
            const Spacer(),
            _button(
              'Ganti nomor',
              () => setState(() {
                _step = 0;
                _error = null;
                _code.clear();
              }),
              c.surfaceContainerHighest,
              c.onSurface,
            ),
          ], c),
          _welcome(c),
        ],
      ),
    );
  }
}
