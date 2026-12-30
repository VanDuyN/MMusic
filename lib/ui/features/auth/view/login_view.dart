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

/// Closes itself after a successful login, or goes on to [from].
class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key, this.from, this.initialEmail = ''});

  /// The screen the user was sent away from to log in.
  final String? from;
  final String initialEmail;

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();
  bool _remember = true;
  String? _problem;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _clearProblem(String _) {
    if (_problem != null) setState(() => _problem = null);
  }

  Future<void> _submit() async {
    if (ref.read(authFormViewModelProvider)) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _problem = null);
    try {
      await ref
          .read(authFormViewModelProvider.notifier)
          .login(
            email: _email.text,
            password: _password.text,
            remember: _remember,
          );
      if (mounted) leaveAuth(context, widget.from);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(
        () => _problem = error.kind == ApiErrorKind.unauthorized
            ? context.l10n.wrongCredentials
            : describeError(context, error),
      );
    }
  }

  /// Going back from there leads here again.
  Future<void> _openRegister() async {
    final answer = await context.push<Object>(
      Routes.withReturn(Routes.register, widget.from),
      extra: true,
    );
    if (!mounted) return;
    if (answer == true) return leaveAuth(context, widget.from);
    if (answer is String && answer.isNotEmpty) _email.text = answer;
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: context.l10n.logIn,
      formKey: _formKey,
      children: [
        AuthTextField(
          label: context.l10n.email,
          icon: Icons.email_outlined,
          controller: _email,
          validator: (value) => validateEmail(context.l10n, value),
          onChanged: _clearProblem,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
        ),
        AuthTextField(
          label: context.l10n.password,
          icon: Icons.lock_outline,
          controller: _password,
          validator: (value) => value == null || value.isEmpty
              ? context.l10n.passwordRequired
              : null,
          onChanged: _clearProblem,
          isPassword: true,
          autofillHints: const [AutofillHints.password],
          onSubmitted: _submit,
        ),
        CheckboxListTile(
          value: _remember,
          onChanged: (value) => setState(() => _remember = value ?? false),
          title: Text(
            context.l10n.rememberMe,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          activeColor: AppColors.primaryStrong,
          side: const BorderSide(color: AppColors.lightGray),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          dense: true,
        ),
        if (_problem case final problem?) AuthError(problem),
        AuthSubmitButton(
          label: context.l10n.logIn,
          isBusy: ref.watch(authFormViewModelProvider),
          onPressed: _submit,
        ),
        AuthSwitchLink(
          question: context.l10n.noAccountQuestion,
          action: context.l10n.registerNow,
          onTap: _openRegister,
        ),
      ],
    );
  }
}
