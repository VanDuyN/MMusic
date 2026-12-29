import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';

/// Shows what [value] has: a spinner, an error with a retry button, a text
/// when a list is empty, or the data.
class LoaderView<T extends Object> extends StatelessWidget {
  const LoaderView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
    this.emptyText = 'Chưa có dữ liệu',
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T data) builder;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    // Data that is already there stays while it is loaded again, and also when
    // that fails.
    final data = value.value;
    if (data == null) {
      return value.isLoading
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            )
          : ErrorRetry(error: value.error, onRetry: onRetry);
    }
    if (data is Iterable && data.isEmpty) return EmptyText(emptyText);
    return builder(context, data);
  }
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
          Text(describeError(error), textAlign: TextAlign.center),
          TextButton(
            onPressed: onRetry,
            child: const Text(
              'Thử lại',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyText extends StatelessWidget {
  const EmptyText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(child: Text(text, textAlign: TextAlign.center)),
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
    if (context.mounted) showNotice(context, describeError(error));
  }
}
