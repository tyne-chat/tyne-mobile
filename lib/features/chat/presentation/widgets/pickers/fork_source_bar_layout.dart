// Fork: the attachment panel's source bar wraps its buttons onto balanced rows when they
// do not fit the panel, instead of shrinking them (tyne-chat/tyne#1216).
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button_size.dart';

/// Takes the place of upstream's `FittedBox(fit: BoxFit.scaleDown, ...)` around the
/// source bar. A FittedBox lets the bar be as wide as it likes and then shrinks it to
/// the panel, so the bar could never wrap. This box centres the bar as FittedBox did
/// and passes the panel's width down, so [ForkBalancedWrap] can wrap. [fit] is
/// FittedBox's argument, kept so that upstream's call keeps its lines; nothing is
/// scaled.
class ForkSourceBarBox extends StatelessWidget {
  const ForkSourceBarBox({required this.fit, required this.child, super.key});

  final BoxFit fit;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(child: child);
}

/// The source bar's corners: half the height of one row of its buttons. One row is
/// the pill upstream draws; two rows are a card with rounded corners rather than a
/// stadium whose ends cut into the outer buttons.
BorderRadius forkSourceBarRadius(FluxerLayoutTheme layout) =>
    BorderRadius.circular(layout.s1 + FluxerButtonSize.small.height / 2);

/// Lays its children out as a [Row] when they fit its width, and otherwise in as few
/// rows as fit, split as evenly as fits (three and two rather than four and one, which
/// would leave one button alone on its line). Rows are centred, and the children keep
/// their order.
class ForkBalancedWrap extends MultiChildRenderObjectWidget {
  const ForkBalancedWrap({
    required this.mainAxisSize,
    required super.children,
    super.key,
  });

  /// As [Row.mainAxisSize]: [MainAxisSize.min] makes the wrap as wide as its widest
  /// row, [MainAxisSize.max] as wide as its constraints allow.
  final MainAxisSize mainAxisSize;

  @override
  RenderBox createRenderObject(BuildContext context) =>
      _RenderBalancedWrap(mainAxisSize);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderBalancedWrap).mainAxisSize = mainAxisSize;
  }
}

/// How many children go in each row, for children of [widths] in a wrap at most
/// [maxWidth] wide: one row when they all fit, else the fewest rows that fit. Among
/// the splits into that many rows, the most even by count wins, then the one with
/// its longer rows first, then the one with the narrowest widest row. When no split
/// fits (a child alone is too wide), one child per row.
@visibleForTesting
List<int> forkBalancedRows(List<double> widths, double maxWidth) {
  final int count = widths.length;
  for (int rows = 1; rows <= count; rows += 1) {
    List<int>? best;
    double bestWidest = double.infinity;
    for (final List<int> split in _splits(count, rows)) {
      final double widest = _widestRow(widths, split);
      if (widest > maxWidth + precisionErrorTolerance) {
        continue;
      }
      if (best == null || _better(split, widest, best, bestWidest)) {
        best = split;
        bestWidest = widest;
      }
    }
    if (best != null) {
      return best;
    }
  }
  return List<int>.filled(count, 1);
}

/// Every way of putting [count] children in order into [rows] non-empty rows.
Iterable<List<int>> _splits(int count, int rows) sync* {
  if (rows == 1) {
    yield <int>[count];
    return;
  }
  for (int first = 1; first <= count - rows + 1; first += 1) {
    for (final List<int> rest in _splits(count - first, rows - 1)) {
      yield <int>[first, ...rest];
    }
  }
}

double _widestRow(List<double> widths, List<int> split) {
  double widest = 0;
  int index = 0;
  for (final int inRow in split) {
    double row = 0;
    for (int i = 0; i < inRow; i += 1) {
      row += widths[index + i];
    }
    widest = math.max(widest, row);
    index += inRow;
  }
  return widest;
}

bool _better(
  List<int> split,
  double widest,
  List<int> best,
  double bestWidest,
) {
  int spread(List<int> s) => s.reduce(math.max) - s.reduce(math.min);
  if (spread(split) != spread(best)) {
    return spread(split) < spread(best);
  }
  for (int i = 0; i < split.length; i += 1) {
    if (split[i] != best[i]) {
      return split[i] > best[i];
    }
  }
  return widest < bestWidest;
}

class _BalancedWrapParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderBalancedWrap extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BalancedWrapParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BalancedWrapParentData> {
  _RenderBalancedWrap(this._mainAxisSize);

  MainAxisSize _mainAxisSize;

  MainAxisSize get mainAxisSize => _mainAxisSize;

  set mainAxisSize(MainAxisSize value) {
    if (value == _mainAxisSize) {
      return;
    }
    _mainAxisSize = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BalancedWrapParentData) {
      child.parentData = _BalancedWrapParentData();
    }
  }

  List<RenderBox> get _children => <RenderBox>[
    for (
      RenderBox? child = firstChild;
      child != null;
      child = childAfter(child)
    )
      child,
  ];

  /// A child is never wider than the wrap: its label shortens instead.
  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: constraints.maxWidth,
        maxHeight: constraints.maxHeight,
      );

  /// The wrap's size for children of [sizes]; fills [offsets] with their positions
  /// when given.
  Size _arrange(
    List<Size> sizes,
    BoxConstraints constraints, {
    List<Offset>? offsets,
  }) {
    final List<int> rows = forkBalancedRows(<double>[
      for (final Size size in sizes) size.width,
    ], constraints.maxWidth);
    final List<double> rowWidths = <double>[];
    final List<double> rowHeights = <double>[];
    int index = 0;
    for (final int inRow in rows) {
      double width = 0;
      double height = 0;
      for (int i = index; i < index + inRow; i += 1) {
        width += sizes[i].width;
        height = math.max(height, sizes[i].height);
      }
      rowWidths.add(width);
      rowHeights.add(height);
      index += inRow;
    }
    double width = rowWidths.fold(0, math.max);
    if (_mainAxisSize == MainAxisSize.max && constraints.hasBoundedWidth) {
      width = constraints.maxWidth;
    }
    final Size size = constraints.constrain(
      Size(width, rowHeights.fold(0, (double sum, double h) => sum + h)),
    );
    if (offsets != null) {
      double y = 0;
      index = 0;
      for (int row = 0; row < rows.length; row += 1) {
        double x = (size.width - rowWidths[row]) / 2;
        for (int i = index; i < index + rows[row]; i += 1) {
          offsets.add(Offset(x, y + (rowHeights[row] - sizes[i].height) / 2));
          x += sizes[i].width;
        }
        y += rowHeights[row];
        index += rows[row];
      }
    }
    return size;
  }

  @override
  void performLayout() {
    final List<RenderBox> children = _children;
    final BoxConstraints childConstraints = _childConstraints(constraints);
    for (final RenderBox child in children) {
      child.layout(childConstraints, parentUsesSize: true);
    }
    final List<Offset> offsets = <Offset>[];
    size = _arrange(
      <Size>[for (final RenderBox child in children) child.size],
      constraints,
      offsets: offsets,
    );
    for (int i = 0; i < children.length; i += 1) {
      (children[i].parentData! as _BalancedWrapParentData).offset = offsets[i];
    }
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final BoxConstraints childConstraints = _childConstraints(constraints);
    return _arrange(<Size>[
      for (final RenderBox child in _children)
        child.getDryLayout(childConstraints),
    ], constraints);
  }

  @override
  double computeMinIntrinsicWidth(double height) => _children.fold(
    0,
    (double widest, RenderBox child) =>
        math.max(widest, child.getMinIntrinsicWidth(double.infinity)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => _children.fold(
    0,
    (double sum, RenderBox child) =>
        sum + child.getMaxIntrinsicWidth(double.infinity),
  );

  double _intrinsicHeight(double width) {
    final List<RenderBox> children = _children;
    final List<Size> sizes = <Size>[
      for (final RenderBox child in children)
        Size(
          math.min(child.getMaxIntrinsicWidth(double.infinity), width),
          child.getMaxIntrinsicHeight(width),
        ),
    ];
    return _arrange(sizes, BoxConstraints(maxWidth: width)).height;
  }

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<MainAxisSize>('mainAxisSize', _mainAxisSize));
  }
}
