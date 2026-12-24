import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu cabang di [FmsTreeSelect]. Tanpa [children] berarti pilihan akhir.
@immutable
class FmsTreeNode {
  const FmsTreeNode(this.value, this.label, [this.children = const []]);

  final String value;
  final String label;
  final List<FmsTreeNode> children;

  /// Semua pilihan akhir di bawah cabang ini.
  Iterable<String> get leaves => children.isEmpty
      ? [value]
      : children.expand((FmsTreeNode child) => child.leaves);
}

/// Pilihan bercabang dengan checkbox. Mencentang induk memilih seluruh cabangnya.
class FmsTreeSelect extends StatefulWidget {
  const FmsTreeSelect({
    super.key,
    this.label,
    this.hint,
    required this.nodes,
    this.selected = const {},
    required this.onChanged,
    this.radius,
  });

  final String? label;
  final String? hint;
  final List<FmsTreeNode> nodes;

  /// Nilai pilihan akhir yang dicentang.
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final double? radius;

  @override
  State<FmsTreeSelect> createState() => _FmsTreeSelectState();
}

class _FmsTreeSelectState extends State<FmsTreeSelect> {
  FmsTokens get _fms => FmsTokens.of(context);

  late Set<String> _selected = {...widget.selected};
  final Set<String> _opened = {};
  bool _open = false;

  @override
  void initState() {
    super.initState();
    // A branch that is only partly chosen starts open.
    for (final FmsTreeNode node in widget.nodes) {
      if (_state(node) == null) _opened.add(node.value);
    }
  }

  @override
  void didUpdateWidget(FmsTreeSelect old) {
    super.didUpdateWidget(old);
    if (!setEquals(widget.selected, old.selected)) {
      _selected = {...widget.selected};
    }
  }

  bool? _state(FmsTreeNode node) {
    final int on = node.leaves.where(_selected.contains).length;
    return on == 0
        ? false
        : on == node.leaves.length
        ? true
        : null;
  }

  void _tick(FmsTreeNode node) {
    setState(
      () => _state(node) == true
          ? _selected.removeAll(node.leaves)
          : _selected.addAll(node.leaves),
    );
    widget.onChanged({..._selected});
  }

  /// A full branch is named once instead of listing everything inside it.
  List<String> _names(List<FmsTreeNode> nodes) => [
    for (final FmsTreeNode node in nodes)
      if (_state(node) == true)
        node.label
      else if (node.children.isNotEmpty)
        ..._names(node.children),
  ];

  Widget _row(FmsTreeNode node, int depth) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool branch = node.children.isNotEmpty;
    final bool opened = _opened.contains(node.value);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            SizedBox(width: depth * 18),
            if (branch)
              AnimatedRotation(
                turns: opened ? 0.25 : 0,
                duration: _fms.time(220),
                child: FmsIconTap(
                  Icons.chevron_right_rounded,
                  size: 30,
                  iconSize: 20,
                  label:
                      '${opened ? _fms.say('Tutup', 'Collapse') : _fms.say('Bentangkan', 'Expand')} ${node.label}',
                  onTap: () => setState(
                    () => opened
                        ? _opened.remove(node.value)
                        : _opened.add(node.value),
                  ),
                ),
              )
            else
              const SizedBox(width: 30),
            Expanded(
              child: Semantics(
                checked: _state(node) ?? false,
                mixed: _state(node) == null ? true : null,
                child: FmsRow(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  leading: FmsTick(value: _state(node)),
                  onTap: () => _tick(node),
                  child: Text(
                    node.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
            if (branch)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '${node.leaves.where(_selected.contains).length}/${node.leaves.length}',
                  style: TextStyle(
                    color: c.onSurfaceVariant,
                    fontSize: _fms.text - 3,
                  ),
                ),
              ),
          ],
        ),
        AnimatedSize(
          duration: _fms.time(260),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: branch && opened
              ? Column(
                  children: [
                    for (final FmsTreeNode child in node.children)
                      _row(child, depth + 1),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<String> names = _names(widget.nodes);
    return FmsFieldBox(
      label: widget.label,
      active: _open,
      radius: widget.radius,
      onTap: () => setState(() => _open = !_open),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        onClose: () => setState(() => _open = false),
        panel: (BuildContext context) => ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 300),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final FmsTreeNode node in widget.nodes) _row(node, 0),
              ],
            ),
          ),
        ),
        child: box,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              names.isEmpty
                  ? widget.hint ?? _fms.say('Pilih', 'Choose')
                  : names.join(', '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FmsPlainInput.styleOf(context)
                  .copyWith(color: names.isEmpty ? c.onSurfaceVariant : null),
            ),
          ),
          if (_selected.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(
              '${_selected.length}',
              style: TextStyle(
                color: c.onSurfaceVariant,
                fontSize: _fms.text - 2,
              ),
            ),
          ],
          const SizedBox(width: 4),
          Icon(
            Icons.expand_more_rounded,
            size: _fms.by(24, 20),
            color: c.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
