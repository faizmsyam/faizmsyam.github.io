import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Kartu dengan tinggi berbeda yang tersusun rapat.
///
/// Setiap kartu masuk ke kolom terpendek, jadi urutannya tetap terbaca dari
/// kiri. Tinggi kartu boleh berubah kapan saja, misalnya dengan AnimatedSize.
class FmsMasonry extends StatelessWidget {
  const FmsMasonry({
    super.key,
    required this.children,
    this.min = 210,
    this.gap,
  });

  final List<Widget> children;

  /// Lebar terkecil satu kolom.
  final double min;
  final double? gap;

  @override
  Widget build(BuildContext context) => _FmsBricks(
    min: min,
    gap: gap ?? FmsTokens.of(context).gap,
    children: children,
  );
}

class _FmsBricks extends MultiChildRenderObjectWidget {
  const _FmsBricks({
    required this.min,
    required this.gap,
    required super.children,
  });

  final double min;
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBricks(min, gap);

  @override
  void updateRenderObject(BuildContext context, _RenderBricks box) => box
    ..min = min
    ..gap = gap;
}

class _BrickData extends ContainerBoxParentData<RenderBox> {}

class _RenderBricks extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BrickData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BrickData> {
  _RenderBricks(this._min, this._gap);

  double _min;
  set min(double value) {
    if (value == _min) return;
    _min = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BrickData) child.parentData = _BrickData();
  }

  /// Puts every card in the shortest column and returns the total height.
  double _lay(double width, Size Function(RenderBox, BoxConstraints) measure) {
    final int count = ((width + _gap) / (_min + _gap)).floor().clamp(1, 99);
    final double wide = (width - _gap * (count - 1)) / count;
    final List<double> ends = List<double>.filled(count, 0);
    final BoxConstraints box = BoxConstraints.tightFor(width: wide);
    for (RenderBox? child = firstChild; child != null;) {
      final double low = ends.reduce((double a, double b) => a < b ? a : b);
      // Near equal columns count as equal, so the next card goes left first.
      final int at = ends.indexWhere((double end) => end <= low + 12);
      final Size size = measure(child, box);
      final _BrickData data = child.parentData! as _BrickData;
      data.offset = Offset(at * (wide + _gap), ends[at]);
      ends[at] += size.height + _gap;
      child = data.nextSibling;
    }
    final double end = ends.reduce((double a, double b) => a > b ? a : b);
    return end == 0 ? 0 : end - _gap;
  }

  @override
  void performLayout() {
    final double height = _lay(constraints.maxWidth, (
      RenderBox child,
      BoxConstraints box,
    ) {
      child.layout(box, parentUsesSize: true);
      return child.size;
    });
    size = constraints.constrain(Size(constraints.maxWidth, height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.maxWidth,
      _lay(
        constraints.maxWidth,
        (RenderBox child, BoxConstraints box) => child.getDryLayout(box),
      ),
    ),
  );

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
