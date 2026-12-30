import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/widgets/motion.dart';

/// Shows what [value] has: a skeleton, an error with a retry button, a text
/// when a list is empty, or the data.
class LoaderView<T extends Object> extends StatefulWidget {
  const LoaderView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
    this.emptyText,
    this.emptyHint,
    this.buildsEmpty = false,
    this.skeleton = const Skeleton.list(),
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T data) builder;
  final String? emptyText;

  /// What the user can do about an empty list.
  final String? emptyHint;

  /// Whether [builder] is also for an empty list, instead of [emptyText].
  final bool buildsEmpty;

  /// Has the shape of what [builder] makes.
  final Widget skeleton;

  @override
  State<LoaderView<T>> createState() => _LoaderViewState<T>();
}

class _LoaderViewState<T extends Object> extends State<LoaderView<T>> {
  /// Data that was there from the start just appears.
  bool _hasWaited = false;

  @override
  Widget build(BuildContext context) {
    // Data that is already there stays while it is loaded again, and also when
    // that fails.
    final data = widget.value.value;
    if (data == null) {
      _hasWaited = true;
      return widget.value.isLoading
          ? widget.skeleton
          : ErrorRetry(error: widget.value.error, onRetry: widget.onRetry);
    }
    return FadeIn(
      enabled: _hasWaited,
      child: !widget.buildsEmpty && data is Iterable && data.isEmpty
          ? EmptyText(
              widget.emptyText ?? context.l10n.noData,
              hint: widget.emptyHint,
            )
          : widget.builder(context, data),
    );
  }
}

/// Stands in for what is loading. Does not move, and appears only when the wait
/// is long enough to notice.
class Skeleton extends StatelessWidget {
  const Skeleton({
    super.key,
    this.padding = EdgeInsets.zero,
    required this.children,
  });

  /// Where the rows of a list will be.
  const Skeleton.list({super.key})
    : padding = const EdgeInsets.all(16),
      children = const [
        _SkeletonRow(),
        _SkeletonRow(),
        _SkeletonRow(),
        _SkeletonRow(),
      ];

  final EdgeInsets padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      child: FadeIn(
        key: const ValueKey('skeleton'),
        delay: AppMotion.patience,
        // Cut off where there is no room for all of it.
        child: SingleChildScrollView(
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SkeletonBlock(width: 60, height: 60),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.7,
                  child: SkeletonBlock(height: 14),
                ),
                SizedBox(height: 8),
                FractionallySizedBox(
                  widthFactor: 0.4,
                  child: SkeletonBlock(height: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SkeletonBlock extends StatelessWidget {
  const SkeletonBlock({super.key, this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.skeleton,
      borderRadius: BorderRadius.circular(8),
    ),
  );
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(describeError(context, error), textAlign: TextAlign.center),
          TextButton(
            onPressed: onRetry,
            child: Text(
              context.l10n.retry,
              style: const TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyText extends StatelessWidget {
  const EmptyText(this.text, {super.key, this.hint});

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            if (hint case final hint?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// For pull-to-refresh. What was on screen stays there when [refresh] fails, so
/// the reason is shown as a notice.
Future<void> refreshWithNotice(
  BuildContext context,
  Future<void> Function() refresh,
) async {
  try {
    await refresh();
  } on ApiException catch (error) {
    if (context.mounted) showNotice(context, describeError(context, error));
  }
}
