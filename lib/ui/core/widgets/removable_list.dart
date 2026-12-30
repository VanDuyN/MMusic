import 'package:flutter/material.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';

/// A list whose rows can be reordered, given [onReorder]. When one has been
/// removed, its place closes gradually, and only then does [empty] show.
class RemovableList<T> extends StatefulWidget {
  const RemovableList({
    super.key,
    required this.items,
    required this.keyOf,
    required this.itemBuilder,
    required this.empty,
    this.onReorder,
    this.header,
    this.physics,
    this.padding,
    this.hasDragHandles = true,
  });

  final List<T> items;

  /// Tells the rows apart.
  final Key Function(T item) keyOf;
  final Widget Function(BuildContext context, int index) itemBuilder;

  /// In place of everything, the header too, when there are no items.
  final Widget empty;
  final ReorderCallback? onReorder;
  final Widget? header;
  final ScrollPhysics? physics;
  final EdgeInsets? padding;
  final bool hasDragHandles;

  @override
  State<RemovableList<T>> createState() => _RemovableListState<T>();
}

class _RemovableListState<T> extends State<RemovableList<T>>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.collapse,
    value: 1,
  )..addStatusListener(_onStatus);
  late final _closing = Tween<double>(begin: 1, end: 0).animate(
    CurvedAnimation(parent: _controller, curve: AppMotion.collapseCurve),
  );

  /// Most of the closing can be seen: with nothing below the row, only the row
  /// itself shows it.
  late final _fading = Tween<double>(begin: 1, end: 0).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.5, 1)),
  );

  /// The row that was removed, for as long as its place is closing.
  Widget? _removed;

  /// Where it was: before the row that is there now.
  int _removedAt = 0;

  void _onStatus(AnimationStatus status) {
    if (status.isCompleted && _removed != null) {
      setState(() => _removed = null);
    }
  }

  @override
  void didUpdateWidget(RemovableList<T> old) {
    super.didUpdateWidget(old);
    final index = _onlyRemoval(old.items, widget.items);
    if (index != null && !AppMotion.isOff(context)) {
      _removed = old.itemBuilder(context, index);
      _removedAt = index;
      _controller.forward(from: 0);
    } else if (old.items.length != widget.items.length) {
      _removed = null;
    }
  }

  /// Index of the one item that [before] has and [after] does not.
  int? _onlyRemoval(List<T> before, List<T> after) {
    if (after.length != before.length - 1) return null;
    Key key(T item) => widget.keyOf(item);
    var index = 0;
    while (index < after.length && key(before[index]) == key(after[index])) {
      index++;
    }
    for (var i = index; i < after.length; i++) {
      if (key(before[i + 1]) != key(after[i])) return null;
    }
    return index;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget? _gapAt(int index) {
    final removed = _removed;
    if (removed == null || index != _removedAt) return null;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: SizeTransition(
          sizeFactor: _closing,
          child: FadeTransition(opacity: _fading, child: removed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty && _removed == null) return widget.empty;
    final onReorder = widget.onReorder;
    if (onReorder == null) {
      final count = widget.items.length;
      return ListView.builder(
        physics: widget.physics,
        padding: widget.padding,
        // The header and the footer are there as in a reorderable list.
        itemCount: count + 2,
        itemBuilder: (context, index) => switch (index) {
          0 => widget.header ?? const SizedBox.shrink(),
          _ when index <= count => _row(context, index - 1),
          _ => _gapAt(count) ?? const SizedBox.shrink(),
        },
      );
    }
    return ReorderableListView.builder(
      buildDefaultDragHandles: widget.hasDragHandles,
      physics: widget.physics,
      padding: widget.padding,
      header: widget.header,
      footer: _gapAt(widget.items.length),
      itemCount: widget.items.length,
      onReorderItem: onReorder,
      itemBuilder: _row,
    );
  }

  Widget _row(BuildContext context, int index) => Column(
    key: widget.keyOf(widget.items[index]),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ?_gapAt(index),
      KeyedSubtree(
        key: const ValueKey('row'),
        child: widget.itemBuilder(context, index),
      ),
    ],
  );
}
