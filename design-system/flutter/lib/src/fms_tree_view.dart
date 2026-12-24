import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Map kalau punya [children], selain itu berkas.
@immutable
class FmsBranch {
  const FmsBranch(this.label, {this.children, this.open = false});

  final String label;
  final List<FmsBranch>? children;

  /// Terbuka sejak awal.
  final bool open;
}

/// Map dan berkas bertingkat.
class FmsTreeView extends StatefulWidget {
  const FmsTreeView({
    super.key,
    required this.nodes,
    this.selected,
    required this.onSelected,
  });

  final List<FmsBranch> nodes;

  /// Nama berkas yang sedang dibuka.
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  State<FmsTreeView> createState() => _FmsTreeViewState();
}

class _FmsTreeViewState extends State<FmsTreeView> {
  FmsTokens get _fms => FmsTokens.of(context);

  final Set<FmsBranch> _open = {};
  late String? _selected = widget.selected;

  @override
  void initState() {
    super.initState();
    void visit(FmsBranch node) {
      if (node.open) _open.add(node);
      node.children?.forEach(visit);
    }

    widget.nodes.forEach(visit);
  }

  @override
  void didUpdateWidget(FmsTreeView old) {
    super.didUpdateWidget(old);
    if (widget.selected != old.selected) _selected = widget.selected;
  }

  void _tap(FmsBranch node) {
    setState(() {
      if (node.children == null) {
        _selected = node.label;
      } else if (!_open.remove(node)) {
        _open.add(node);
      }
    });
    if (node.children == null) widget.onSelected(node.label);
  }

  KeyEventResult _key(FmsBranch node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    final FocusNode focus = FocusManager.instance.primaryFocus!;
    if (key == LogicalKeyboardKey.arrowDown) {
      focus.nextFocus();
    } else if (key == LogicalKeyboardKey.arrowUp) {
      focus.previousFocus();
    } else if (key == LogicalKeyboardKey.arrowRight &&
        node.children != null &&
        !_open.contains(node)) {
      _tap(node);
    } else if (key == LogicalKeyboardKey.arrowLeft && _open.contains(node)) {
      _tap(node);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _row(FmsBranch node, int deep) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool folder = node.children != null;
    final bool open = _open.contains(node);
    final bool on = !folder && node.label == _selected;
    final Color ink = on ? c.onPrimaryContainer : c.onSurface;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: folder ? open : null,
          selected: on,
          child: Focus(
            canRequestFocus: false,
            onKeyEvent: (FocusNode _, KeyEvent event) => _key(node, event),
            child: Material(
              color: on ? c.primaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(_fms.buttonRadius),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _tap(node),
                child: SizedBox(
                  height: _fms.buttonHeight - _fms.by(12, 10),
                  child: Row(
                    children: [
                      for (int i = 0; i < deep; i++)
                        Container(
                          width: _fms.line,
                          margin: EdgeInsets.only(
                            left: 18,
                            right: 4 - _fms.line,
                          ),
                          color: c.outlineVariant,
                        ),
                      const SizedBox(width: 8),
                      AnimatedSwitcher(
                        duration: _fms.duration,
                        switchInCurve: _fms.spring,
                        switchOutCurve: const Threshold(0.99),
                        transitionBuilder:
                            (Widget child, Animation<double> a) =>
                                ScaleTransition(
                                  scale: Tween<double>(
                                    begin: _fms.by(0.6, 0.95),
                                    end: 1,
                                  ).animate(a),
                                  child: child,
                                ),
                        child: Icon(
                          !folder
                              ? Icons.insert_drive_file_outlined
                              : open
                              ? Icons.folder_open_outlined
                              : Icons.folder_outlined,
                          key: ValueKey<bool>(open),
                          size: _fms.by(20, 17),
                          color: ink,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          node.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ink,
                            fontSize: _fms.by(_fms.text, _fms.text - 1),
                            fontWeight: on
                                ? _fms.by(_fms.bold, _fms.semi)
                                : _fms.by(_fms.semi, FontWeight.w400),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: _fms.time(300),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open
              ? Column(
                  children: [
                    for (final FmsBranch child in node.children!)
                      _row(child, deep + 1),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [for (final FmsBranch node in widget.nodes) _row(node, 0)],
  );
}
