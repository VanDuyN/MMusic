import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/utils/messages.dart';

/// Asks for a name and stays open until [onSave] has saved it. Closes with
/// true then, and with null when the user gives up.
class NameDialog extends StatefulWidget {
  const NameDialog({
    super.key,
    required this.title,
    required this.label,
    required this.emptyMessage,
    required this.maxLength,
    required this.onSave,
    this.initialName = '',
    this.textCapitalization = TextCapitalization.sentences,
    this.conflictMessage,
  });

  final String title;

  /// Names the field.
  final String label;
  final String initialName;

  /// Shown when the name is left blank.
  final String emptyMessage;

  /// The limit of the backend.
  final int maxLength;
  final TextCapitalization textCapitalization;

  /// What a conflict means here, instead of the general message.
  final String? conflictMessage;

  /// Gets the name without spaces around it. An [ApiException] is shown in the
  /// dialog.
  final Future<void> Function(String name) onSave;

  @override
  State<NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<NameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initialName);
  bool _isSaving = false;
  ApiException? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await widget.onSave(_name.text.trim());
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _describeError() {
    final error = _error;
    if (error == null) return null;
    return error.kind == ApiErrorKind.conflict && widget.conflictMessage != null
        ? widget.conflictMessage
        : describeError(context, error);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _name,
          autofocus: true,
          textCapitalization: widget.textCapitalization,
          textInputAction: TextInputAction.done,
          inputFormatters: [LengthLimitingTextInputFormatter(widget.maxLength)],
          validator: (value) => value == null || value.trim().isEmpty
              ? widget.emptyMessage
              : null,
          onFieldSubmitted: (_) => _save(),
          decoration: InputDecoration(
            labelText: widget.label,
            errorMaxLines: 3,
            errorText: _describeError(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: _isSaving ? null : _save,
          child: Text(context.l10n.save),
        ),
      ],
    );
  }
}
