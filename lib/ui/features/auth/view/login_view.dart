import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/features/auth/view_model/auth_form_view_model.dart';
import 'package:mmusic/ui/features/auth/view_model/auth_validators.dart';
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

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (ref.read(authFormViewModelProvider)) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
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
      showNotice(
        context,
        error.kind == ApiErrorKind.unauthorized
            ? 'Email hoặc mật khẩu không đúng.'
            : describeError(error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: 'Đăng nhập',
      formKey: _formKey,
      children: [
        AuthTextField(
          label: 'Email',
          icon: Icons.email_outlined,
          controller: _email,
          validator: validateEmail,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
        ),
        AuthTextField(
          label: 'Mật khẩu',
          icon: Icons.lock_outline,
          controller: _password,
          validator: (value) =>
              value == null || value.isEmpty ? 'Vui lòng nhập mật khẩu' : null,
          isPassword: true,
          autofillHints: const [AutofillHints.password],
          onSubmitted: _submit,
        ),
        CheckboxListTile(
          value: _remember,
          onChanged: (value) => setState(() => _remember = value ?? false),
          title: Text(
            'Ghi nhớ đăng nhập',
            style: TextStyle(
              color: AppColors.lightGray.withValues(alpha: 0.7),
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
          activeColor: AppColors.primary,
          side: const BorderSide(color: AppColors.lightGray),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          dense: true,
        ),
        AuthSubmitButton(
          label: 'Đăng nhập',
          isBusy: ref.watch(authFormViewModelProvider),
          onPressed: _submit,
        ),
        AuthSwitchLink(
          question: 'Bạn chưa có tài khoản?',
          action: 'Đăng ký ngay',
          onTap: () => context.pushReplacement(
            Routes.withReturn(Routes.register, widget.from),
          ),
        ),
      ],
    );
  }
}
