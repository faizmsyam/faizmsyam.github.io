import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu perintah di command palette.
@immutable
class FmsCommand {
  const FmsCommand(
    this.label, {
    required this.onRun,
    this.group = '',
    this.words = '',
    this.shortcut,
    this.icon,
  });

  final String label;
  final VoidCallback onRun;
  final String group;

  /// Kata lain yang juga ditemukan saat mencari.
  final String words;
  final String? shortcut;
  final IconData? icon;
}

/// Membuka kotak pencarian perintah di atas halaman.
Future<void> showFmsCommandPalette(
  BuildContext context,
  List<FmsCommand> commands,
) async {
  final FmsTokens fms = FmsTokens.of(context);
  final FmsCommand? picked = await showGeneralDialog<FmsCommand>(
    context: context,
    barrierDismissible: true,
    barrierLabel: fms.say('Tutup', 'Close'),
    barrierColor: Colors.black.withValues(alpha: 0.5),
    transitionDuration: fms.time(320),
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> a,
          Animation<double> _,
          Widget child,
        ) => Opacity(
          opacity: (a.value * 2).clamp(0, 1),
          child: Transform.translate(
            offset: Offset(
              0,
              fms.by(-26, 0) * (1 - fms.spring.transform(a.value)),
            ),
            child: child,
          ),
        ),
    pageBuilder: (
      BuildContext context,
      Animation<double> enter,
      Animation<double> exit,
    ) => _CommandPalette(commands),
  );
  picked?.onRun();
}

/// Tombol berbentuk kolom pencarian. Ctrl K atau Cmd K juga membukanya.
class FmsCommandButton extends StatefulWidget {
  const FmsCommandButton({
    super.key,
    required this.label,
    required this.commands,
    this.radius,
  });

  final String label;
  final List<FmsCommand> commands;
  final double? radius;

  @override
  State<FmsCommandButton> createState() => _FmsCommandButtonState();
}

class _FmsCommandButtonState extends State<FmsCommandButton> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_key);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    super.dispose();
  }

  bool _key(KeyEvent event) {
    final HardwareKeyboard keys = HardwareKeyboard.instance;
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.keyK ||
        !(keys.isControlPressed || keys.isMetaPressed)) {
      return false;
    }
    _shown ? Navigator.maybePop(context) : _open();
    return true;
  }

  Future<void> _open() async {
    _shown = true;
    await showFmsCommandPalette(context, widget.commands);
    _shown = false;
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool apple = switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
    return FmsFieldBox(
      radius: widget.radius,
      onTap: _open,
      child: Row(
        children: [
          Expanded(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: c.onSurfaceVariant, fontSize: fms.text),
            ),
          ),
          _Keys(apple ? '\u2318 K' : 'Ctrl K'),
        ],
      ),
    );
  }
}

class _Keys extends StatelessWidget {
  const _Keys(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(fms.smallRadius),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: c.onSurfaceVariant,
          fontSize: fms.text - 3,
          fontWeight: fms.semi,
        ),
      ),
    );
  }
}

class _CommandPalette extends StatefulWidget {
  const _CommandPalette(this.commands);

  final List<FmsCommand> commands;

  @override
  State<_CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<_CommandPalette> {
  final TextEditingController _text = TextEditingController();
  final GlobalKey _activeKey = GlobalKey();
  int _at = 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Letters may be skipped: "lpb" finds Laporan bulanan. Null means no match.
  static int? _score(String text, String query) {
    final String hay = text.toLowerCase();
    final int whole = hay.indexOf(query);
    if (whole >= 0) return whole;
    int at = -1;
    int first = 0;
    for (final String letter in query.replaceAll(' ', '').split('')) {
      at = hay.indexOf(letter, at + 1);
      if (at < 0) return null;
      if (first == 0) first = at;
    }
    return 100 + at - first;
  }

  List<FmsCommand> get _found {
    final String query = _text.text.trim().toLowerCase();
    if (query.isEmpty) return widget.commands;
    final Map<FmsCommand, int> hits = {};
    for (final FmsCommand command in widget.commands) {
      final int? score =
          _score(command.label, query) ??
          (command.words.toLowerCase().contains(query) ? 60 : null);
      if (score != null) hits[command] = score;
    }
    return hits.keys.toList()
      ..sort((FmsCommand a, FmsCommand b) => hits[a]!.compareTo(hits[b]!));
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final List<FmsCommand> found = _found;
    if (event is KeyUpEvent || found.isEmpty) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter) {
      Navigator.pop(context, found[_at]);
      return KeyEventResult.handled;
    }
    final int step = key == LogicalKeyboardKey.arrowDown
        ? 1
        : key == LogicalKeyboardKey.arrowUp
        ? -1
        : 0;
    if (step == 0) return KeyEventResult.ignored;
    setState(() => _at = (_at + step) % found.length);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? row = _activeKey.currentContext;
      if (row != null) Scrollable.ensureVisible(row, alignment: 0.5);
    });
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<FmsCommand> found = _found;
    final String query = _text.text.trim();
    return SafeArea(
      child: Align(
        alignment: const Alignment(0, -0.75),
        child: Container(
          margin: const EdgeInsets.all(12),
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 440),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(fms.boxRadius),
            border: Border.all(color: c.outlineVariant, width: fms.line),
            boxShadow: fms.lift(),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: fms.fieldHeight + 6,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: c.outlineVariant,
                        width: fms.line,
                      ),
                    ),
                  ),
                  child: Row(
                    spacing: 12,
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: fms.by(23, 19),
                        color: c.onSurfaceVariant,
                      ),
                      Expanded(
                        child: Focus(
                          onKeyEvent: _key,
                          canRequestFocus: false,
                          skipTraversal: true,
                          child: FmsPlainInput(
                            controller: _text,
                            autofocus: true,
                            label: fms.say('Cari perintah', 'Find a command'),
                            hint: fms.say(
                              'Ketik yang dicari',
                              'Type what you need',
                            ),
                            onChanged: (_) => setState(() => _at = 0),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
                    children: [
                      for (final (int i, FmsCommand command)
                          in found.indexed) ...[
                        if (command.group.isNotEmpty &&
                            (i == 0 || found[i - 1].group != command.group))
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 10, 10, 5),
                            child: Text(
                              command.group,
                              style: TextStyle(
                                color: c.onSurfaceVariant,
                                fontSize: fms.text - 3,
                                fontWeight: fms.by(fms.bold, fms.semi),
                              ),
                            ),
                          ),
                        DecoratedBox(
                          key: i == _at ? _activeKey : null,
                          decoration: BoxDecoration(
                            color: i == _at ? c.surfaceContainerHighest : null,
                            borderRadius: BorderRadius.circular(
                              fms.buttonRadius,
                            ),
                          ),
                          child: FmsRow(
                            onTap: () => Navigator.pop(context, command),
                            leading: command.icon == null
                                ? null
                                : Icon(
                                    command.icon,
                                    size: fms.by(21, 18),
                                    color: c.onSurfaceVariant,
                                  ),
                            trailing: command.shortcut == null
                                ? null
                                : _Keys(command.shortcut!),
                            child: FmsMatch(command.label, query),
                          ),
                        ),
                      ],
                      if (found.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(26),
                          child: Text(
                            fms.say(
                              'Tidak ada yang cocok dengan "$query".',
                              'Nothing matches "$query".',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: c.onSurfaceVariant),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
