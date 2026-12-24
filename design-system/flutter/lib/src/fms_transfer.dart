import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Memindahkan banyak pilihan dari satu daftar ke daftar lain.
class FmsTransfer<T> extends StatefulWidget {
  const FmsTransfer({
    super.key,
    required this.leftTitle,
    required this.rightTitle,
    required this.options,
    this.selected = const {},
    required this.onChanged,
    this.height = 240,
  });

  final String leftTitle;
  final String rightTitle;

  /// Nilai dan namanya.
  final Map<T, String> options;

  /// Nilai yang ada di daftar kanan.
  final Set<T> selected;
  final ValueChanged<Set<T>> onChanged;

  /// Tinggi setiap daftar.
  final double height;

  @override
  State<FmsTransfer<T>> createState() => _FmsTransferState<T>();
}

class _FmsTransferState<T> extends State<FmsTransfer<T>> {
  FmsTokens get _fms => FmsTokens.of(context);

  late final Set<T> _right = {...widget.selected};
  final Set<T> _ticked = {};
  final Set<T> _moved = {}; // the rows that just arrived
  final List<TextEditingController> _find = [
    TextEditingController(),
    TextEditingController(),
  ];

  @override
  void dispose() {
    for (final TextEditingController find in _find) {
      find.dispose();
    }
    super.dispose();
  }

  Iterable<T> _ready(bool right) =>
      _ticked.where((T value) => _right.contains(value) != right);

  void _move(bool toRight) {
    final List<T> values = _ready(toRight).toList();
    setState(() {
      toRight ? _right.addAll(values) : _right.removeAll(values);
      _ticked.removeAll(values);
      _moved
        ..clear()
        ..addAll(values);
    });
    widget.onChanged({..._right});
  }

  Widget _list(bool right, bool stacked) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextEditingController find = _find[right ? 1 : 0];
    final List<T> all = [
      for (final T value in widget.options.keys)
        if (_right.contains(value) == right) value,
    ];
    final int ticked = all.where(_ticked.contains).length;
    final Offset from = stacked
        ? Offset(0, right ? -0.8 : 0.8)
        : Offset(right ? -0.4 : 0.4, 0);
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_fms.boxRadius),
        border: Border.all(color: c.outlineVariant, width: _fms.line),
      ),
      padding: EdgeInsets.all(_fms.by(8, 6)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    right ? widget.rightTitle : widget.leftTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: _fms.text,
                      fontWeight: _fms.by(_fms.bold, _fms.semi),
                    ),
                  ),
                ),
                Text(
                  ticked == 0
                      ? '${all.length}'
                      : '$ticked ${_fms.say('dicentang', 'ticked')}',
                  style: TextStyle(
                    color: c.onSurfaceVariant,
                    fontSize: _fms.text - 2,
                  ),
                ),
              ],
            ),
          ),
          FmsFindField(
            controller: find,
            hint: _fms.say('Cari', 'Search'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final T value in all)
                  if (widget.options[value]!.toLowerCase().contains(
                    find.text.trim().toLowerCase(),
                  ))
                    TweenAnimationBuilder<Offset>(
                      key: ValueKey<T>(value),
                      tween: Tween<Offset>(
                        begin: _moved.contains(value) ? from : Offset.zero,
                        end: Offset.zero,
                      ),
                      duration: _fms.duration,
                      curve: Curves.easeOutCubic,
                      builder: (
                        BuildContext context,
                        Offset t,
                        Widget? child,
                      ) => FractionalTranslation(translation: t, child: child),
                      child: MergeSemantics(
                        child: Semantics(
                          checked: _ticked.contains(value),
                          child: FmsRow(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            leading: FmsTick(value: _ticked.contains(value)),
                            onTap: () => setState(
                              () => _ticked.contains(value)
                                  ? _ticked.remove(value)
                                  : _ticked.add(value),
                            ),
                            child: Text(
                              widget.options[value]!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final bool stacked = box.maxWidth < 440;
        final List<Widget> buttons = [
          for (final bool right in const [true, false])
            Padding(
              padding: const EdgeInsets.all(4),
              child: FmsIconTap(
                stacked
                    ? (right
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded)
                    : (right
                          ? Icons.arrow_forward_rounded
                          : Icons.arrow_back_rounded),
                filled: true,
                size: _fms.buttonHeight - 4,
                label:
                    '${_fms.say('Pindahkan ke', 'Move to')} ${right ? widget.rightTitle : widget.leftTitle}',
                onTap: _ready(right).isEmpty ? null : () => _move(right),
              ),
            ),
        ];
        return stacked
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _list(false, true),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: buttons,
                  ),
                  _list(true, true),
                ],
              )
            : Row(
                children: [
                  Expanded(child: _list(false, false)),
                  Column(mainAxisSize: MainAxisSize.min, children: buttons),
                  Expanded(child: _list(true, false)),
                ],
              );
      },
    );
  }
}
