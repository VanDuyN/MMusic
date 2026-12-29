import 'package:flutter/material.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/async_loader.dart';

/// Shows what [loader] has: a spinner, an error with a retry button, a text
/// when a list is empty, or the data.
class LoaderView<T extends Object> extends StatelessWidget {
  const LoaderView({
    super.key,
    required this.loader,
    required this.builder,
    this.emptyText = 'Chưa có dữ liệu',
  });

  final AsyncLoader<T> loader;
  final Widget Function(BuildContext context, T data) builder;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: loader,
      builder: (context, _) {
        final data = loader.data;
        if (data == null) {
          return loader.isLoading
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                )
              : ErrorRetry(error: loader.error, onRetry: loader.load);
        }
        if (data is Iterable && data.isEmpty) return EmptyText(emptyText);
        return builder(context, data);
      },
    );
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
            child: Text('Thử lại', style: TextStyle(color: TColor.primary)),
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

/// For pull-to-refresh. What was on screen stays there when it fails, so the
/// reason is shown as a notice.
Future<void> refreshWithNotice(
  BuildContext context,
  AsyncLoader<Object> loader,
) async {
  await loader.load();
  if (loader.error != null && loader.data != null && context.mounted) {
    showNotice(context, describeError(loader.error));
  }
}
