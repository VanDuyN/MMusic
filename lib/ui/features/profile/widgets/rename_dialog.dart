import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/features/profile/view_model/profile_view_model.dart';

/// Asks for a new name and stays open until it is saved.
class RenameDialog extends ConsumerStatefulWidget {
  const RenameDialog({super.key, required this.name});

  final String name;

  @override
  ConsumerState<RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends ConsumerState<RenameDialog> {
  /// Same limit as the backend.
  static const _maxLength = 60;

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final isSaved = await ref
        .read(profileViewModelProvider.notifier)
        .rename(_name.text);
    if (isSaved && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final change = ref.watch(profileViewModelProvider);
    return AlertDialog(
      backgroundColor: AppColors.background,
      title: Text(context.l10n.fullName),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          inputFormatters: [LengthLimitingTextInputFormatter(_maxLength)],
          validator: (value) => value == null || value.trim().isEmpty
              ? context.l10n.nameRequired
              : null,
          onFieldSubmitted: (_) => _save(),
          decoration: InputDecoration(
            errorMaxLines: 3,
            errorText: change.hasError
                ? describeError(context, change.error)
                : null,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: change.isLoading ? null : _save,
          child: Text(context.l10n.save),
        ),
      ],
    );
  }
}
