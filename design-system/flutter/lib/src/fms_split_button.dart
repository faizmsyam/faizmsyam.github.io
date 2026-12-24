import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu pilihan di [FmsSplitButton].
@immutable
class FmsSplitOption {
  const FmsSplitOption(this.value, this.label, [this.caption]);

  final String value;
  final String label;
  final String? caption;
}

/// Tombol utama dengan variasinya di samping. Pilihan terakhir menjadi nama tombol.
class FmsSplitButton extends StatefulWidget {
  const FmsSplitButton({
    super.key,
    required this.options,
    required this.onPressed,
    this.radius,
  });

  final List<FmsSplitOption> options;

  /// Dipanggil dengan nilai yang sedang aktif.
  final ValueChanged<String> onPressed;
  final double? radius;

  @override
  State<FmsSplitButton> createState() => _FmsSplitButtonState();
}

class _FmsSplitButtonState extends State<FmsSplitButton> {
  int _at = 0;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsSplitOption now = widget.options[_at];
    return FmsPopover(
      open: _open,
      width: 280,
      onClose: () => setState(() => _open = false),
      panel: (BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (int i, FmsSplitOption option) in widget.options.indexed)
            FmsRow(
              padding: EdgeInsets.symmetric(
                horizontal: 8,
                vertical: fms.by(9, 7),
              ),
              leading: SizedBox(
                width: 20,
                child: i == _at
                    ? Icon(
                        Icons.check_rounded,
                        size: 20,
                        color: c.onPrimaryContainer,
                      )
                    : null,
              ),
              onTap: () => setState(() {
                _at = i;
                _open = false;
              }),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.label,
                    style: TextStyle(fontWeight: fms.by(fms.bold, fms.semi)),
                  ),
                  if (option.caption != null)
                    Text(
                      option.caption!,
                      style: TextStyle(
                        color: c.onSurfaceVariant,
                        fontSize: fms.text - 3,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
      child: Material(
        color: c.primary,
        borderRadius: BorderRadius.circular(widget.radius ?? fms.buttonRadius),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: fms.buttonHeight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () => widget.onPressed(now.value),
                child: Container(
                  height: double.infinity,
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(horizontal: fms.buttonPad),
                  child: AnimatedSize(
                    duration: fms.time(320),
                    curve: fms.by(fms.spring, Curves.easeOut),
                    child: AnimatedSwitcher(
                      duration: fms.time(320),
                      layoutBuilder: (Widget? now, List<Widget> old) =>
                          now ?? const SizedBox.shrink(),
                      transitionBuilder: (Widget child, Animation<double> a) =>
                          SlideTransition(
                            position: Tween<Offset>(
                              begin: Offset(0, fms.by(1, 0.2)),
                              end: Offset.zero,
                            ).animate(a),
                            child: FadeTransition(opacity: a, child: child),
                          ),
                      child: Text(
                        now.label,
                        key: ValueKey<int>(_at),
                        style: TextStyle(
                          color: c.onPrimary,
                          fontSize: fms.text,
                          fontWeight: fms.by(fms.bold, fms.semi),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                width: fms.line,
                color: c.onPrimary.withValues(alpha: 0.22),
              ),
              Semantics(
                button: true,
                expanded: _open,
                label: fms.say('Pilihan lain', 'More options'),
                child: InkWell(
                  onTap: () => setState(() => _open = !_open),
                  child: SizedBox(
                    width: fms.buttonHeight,
                    height: double.infinity,
                    child: AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: fms.duration,
                      curve: fms.spring,
                      child: Icon(
                        Icons.expand_more_rounded,
                        size: fms.by(24, 19),
                        color: c.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
