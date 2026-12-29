import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/features/auth/view_model/auth_form_view_model.dart';
import 'package:mmusic/ui/features/auth/widgets/auth_validators.dart';
import 'package:mmusic/ui/features/auth/widgets/auth_widgets.dart';

/// For a logged-in user, who has to know the current password.
class ChangePasswordView extends ConsumerStatefulWidget {
  const ChangePasswordView({super.key});

  @override
  ConsumerState<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends ConsumerState<ChangePasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    for (final field in [_current, _next, _confirmation]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (ref.read(authFormViewModelProvider)) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    try {
      await ref
          .read(authFormViewModelProvider.notifier)
          .changePassword(current: _current.text, next: _next.text);
      if (!mounted) return;
      showNotice(context, context.l10n.passwordChanged);
      context.pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      showNotice(
        context,
        AuthFormViewModel.isWrongPassword(error)
            ? context.l10n.wrongCurrentPassword
            : describeError(context, error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: context.l10n.changePassword,
      formKey: _formKey,
      children: [
        AuthTextField(
          label: context.l10n.currentPassword,
          icon: Icons.lock_outline,
          controller: _current,
          validator: (value) => validatePassword(context.l10n, value),
          isPassword: true,
          autofillHints: const [AutofillHints.password],
        ),
        AuthTextField(
          label: context.l10n.newPassword,
          icon: Icons.key_outlined,
          controller: _next,
          validator: (value) => validateNewPassword(context.l10n, value),
          isPassword: true,
          autofillHints: const [AutofillHints.newPassword],
        ),
        AuthTextField(
          label: context.l10n.confirmPassword,
          icon: Icons.key_outlined,
          controller: _confirmation,
          validator: (value) =>
              validateConfirmation(context.l10n, value, _next.text),
          isPassword: true,
          onSubmitted: _submit,
        ),
        AuthSubmitButton(
          label: context.l10n.changePassword,
          isBusy: ref.watch(authFormViewModelProvider),
          onPressed: _submit,
        ),
      ],
    );
  }
}
