import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Tombol ikon yang bertanya dulu, tepat di tempatnya, sebelum menjalankan
/// [onConfirm].
class FmsConfirmButton extends StatefulWidget {
  const FmsConfirmButton({
    super.key,
    required this.icon,
    required this.label,
    required this.ask,
    this.yes,
    this.no,
    required this.onConfirm,
  });

  final IconData icon;

  /// Nama tombol untuk pembaca layar.
  final String label;
  final String ask;
  final String? yes;
  final String? no;
  final VoidCallback onConfirm;

  @override
  State<FmsConfirmButton> createState() => _FmsConfirmButtonState();
}

class _FmsConfirmButtonState extends State<FmsConfirmButton> {
  bool _open = false;

  void _set(bool open) => setState(() => _open = open);

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;

    Widget choice(String text, VoidCallback onTap, {bool main = false}) =>
        FilledButton(
          onPressed: onTap,
          autofocus: !main,
          style: FilledButton.styleFrom(
            minimumSize: Size(0, fms.buttonHeight - fms.by(10, 8)),
            padding: EdgeInsets.symmetric(horizontal: fms.by(15, 12)),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            backgroundColor: main ? c.error : Colors.transparent,
            foregroundColor: main ? c.onError : c.onSurface,
            textStyle: TextStyle(
              fontSize: fms.by(fms.text, fms.text - 1),
              fontWeight: fms.bold,
            ),
            side: main
                ? null
                : BorderSide(color: c.outlineVariant, width: fms.line),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(fms.buttonRadius),
            ),
          ),
          child: Text(text),
        );

    return FmsPopover(
      open: _open,
      onClose: () => _set(false),
      arrow: true,
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      panel: (BuildContext context) => Semantics(
        namesRoute: true,
        scopesRoute: true,
        explicitChildNodes: true,
        label: widget.ask,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: fms.gap - 2,
          children: [
            Text(
              widget.ask,
              style: TextStyle(
                color: c.onSurface,
                fontSize: fms.by(fms.text, fms.text - 1),
                fontWeight: fms.by(fms.semi, FontWeight.w400),
              ),
            ),
            const SizedBox(width: 2),
            choice(widget.no ?? fms.say('Batal', 'Cancel'), () => _set(false)),
            choice(widget.yes ?? fms.say('Ya', 'Yes'), () {
              _set(false);
              widget.onConfirm();
            }, main: true),
          ],
        ),
      ),
      child: FmsIconTap(
        widget.icon,
        label: widget.label,
        onTap: () => _set(!_open),
        color: _open ? c.error : c.onSurfaceVariant,
      ),
    );
  }
}
