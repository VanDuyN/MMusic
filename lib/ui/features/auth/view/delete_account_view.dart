import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/features/auth/view_model/auth_form_view_model.dart';
import 'package:mmusic/ui/features/auth/widgets/auth_validators.dart';
import 'package:mmusic/ui/features/auth/widgets/auth_widgets.dart';

/// Says what is lost and asks for the password; that is the confirmation.
class DeleteAccountView extends ConsumerStatefulWidget {
  const DeleteAccountView({super.key});

  @override
  ConsumerState<DeleteAccountView> createState() => _DeleteAccountViewState();
}

class _DeleteAccountViewState extends ConsumerState<DeleteAccountView> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (ref.read(authFormViewModelProvider)) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    // Taken now: the end of the session can close this screen before the call
    // returns.
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final deleted = context.l10n.accountDeleted;
    try {
      await ref
          .read(authFormViewModelProvider.notifier)
          .deleteAccount(password: _password.text);
      router.go(Routes.home);
      showNoticeOn(messenger, deleted);
    } on ApiException catch (error) {
      if (!mounted) return;
      showNotice(
        context,
        AuthFormViewModel.isWrongPassword(error)
            ? context.l10n.wrongPassword
            : describeError(context, error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: context.l10n.deleteAccount,
      formKey: _formKey,
      children: [
        Text(
          context.l10n.deleteAccountWarning,
          style: const TextStyle(color: AppColors.lightGray, fontSize: 16),
        ),
        const SizedBox(height: 20),
        AuthTextField(
          label: context.l10n.password,
          icon: Icons.lock_outline,
          controller: _password,
          validator: (value) => validatePassword(context.l10n, value),
          isPassword: true,
          autofillHints: const [AutofillHints.password],
          onSubmitted: _submit,
        ),
        AuthSubmitButton(
          label: context.l10n.deleteAccount,
          isBusy: ref.watch(authFormViewModelProvider),
          onPressed: _submit,
        ),
      ],
    );
  }
}
