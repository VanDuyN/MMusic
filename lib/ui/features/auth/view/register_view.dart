import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/features/auth/view_model/auth_form_view_model.dart';
import 'package:mmusic/ui/features/auth/widgets/auth_validators.dart';
import 'package:mmusic/ui/features/auth/widgets/auth_widgets.dart';

/// Creates an account, logs in with it and closes itself, or goes on to [from].
///
/// On top of the login screen it answers `true` once logged in, or else the
/// address to log in with, if there is one.
class RegisterView extends ConsumerStatefulWidget {
  const RegisterView({super.key, this.from, this.isAboveLogin = false});

  /// The screen the user was sent away from to log in.
  final String? from;

  /// The login screen opened this one and is still below it.
  final bool isAboveLogin;

  @override
  ConsumerState<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends ConsumerState<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    for (final field in [_name, _email, _password, _confirmation]) {
      field.dispose();
    }
    super.dispose();
  }

  void _openLogin({String email = ''}) {
    if (widget.isAboveLogin) return context.pop<Object>(email);
    context.pushReplacement(
      Routes.withReturn(Routes.login, widget.from),
      extra: email,
    );
  }

  Future<void> _submit() async {
    if (ref.read(authFormViewModelProvider)) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    try {
      final isLoggedIn = await ref
          .read(authFormViewModelProvider.notifier)
          .register(
            name: _name.text,
            email: _email.text,
            password: _password.text,
          );
      if (!mounted) return;
      if (isLoggedIn) {
        if (widget.isAboveLogin && widget.from == null) {
          context.pop<Object>(true);
        } else {
          leaveAuth(context, widget.from);
        }
      } else {
        showNotice(context, context.l10n.accountCreated);
        _openLogin(email: _email.text);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      showNotice(
        context,
        error.kind == ApiErrorKind.conflict
            ? context.l10n.emailTaken
            : describeError(context, error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: context.l10n.register,
      formKey: _formKey,
      children: [
        AuthTextField(
          label: context.l10n.fullName,
          icon: Icons.person_outline,
          controller: _name,
          validator: (value) => validateName(context.l10n, value),
          autofillHints: const [AutofillHints.name],
        ),
        AuthTextField(
          label: context.l10n.email,
          icon: Icons.email_outlined,
          controller: _email,
          validator: (value) => validateEmail(context.l10n, value),
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
        ),
        AuthTextField(
          label: context.l10n.password,
          icon: Icons.lock_outline,
          controller: _password,
          validator: (value) => validateNewPassword(context.l10n, value),
          isPassword: true,
          autofillHints: const [AutofillHints.newPassword],
        ),
        AuthTextField(
          label: context.l10n.confirmPassword,
          icon: Icons.key_outlined,
          controller: _confirmation,
          validator: (value) =>
              validateConfirmation(context.l10n, value, _password.text),
          isPassword: true,
          onSubmitted: _submit,
        ),
        AuthSubmitButton(
          label: context.l10n.register,
          isBusy: ref.watch(authFormViewModelProvider),
          onPressed: _submit,
        ),
        AuthSwitchLink(
          question: context.l10n.haveAccountQuestion,
          action: context.l10n.logInNow,
          onTap: _openLogin,
        ),
      ],
    );
  }
}
