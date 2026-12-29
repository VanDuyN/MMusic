import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/features/auth/view_model/auth_form_view_model.dart';
import 'package:mmusic/ui/features/auth/view_model/auth_validators.dart';
import 'package:mmusic/ui/features/auth/widgets/auth_widgets.dart';

/// Creates an account, logs in with it and closes itself, or goes on to [from].
class RegisterView extends ConsumerStatefulWidget {
  const RegisterView({super.key, this.from});

  /// The screen the user was sent away from to log in.
  final String? from;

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
        leaveAuth(context, widget.from);
      } else {
        showNotice(context, 'Đã tạo tài khoản. Vui lòng đăng nhập.');
        _openLogin(email: _email.text);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      showNotice(
        context,
        error.kind == ApiErrorKind.conflict
            ? 'Email này đã được đăng ký.'
            : describeError(error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: 'Đăng ký',
      formKey: _formKey,
      children: [
        AuthTextField(
          label: 'Họ và tên',
          icon: Icons.person_outline,
          controller: _name,
          validator: (value) => validateRequired(value, 'họ và tên'),
          autofillHints: const [AutofillHints.name],
        ),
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
          validator: validateNewPassword,
          isPassword: true,
          autofillHints: const [AutofillHints.newPassword],
        ),
        AuthTextField(
          label: 'Xác nhận mật khẩu',
          icon: Icons.key_outlined,
          controller: _confirmation,
          validator: (value) => validateConfirmation(value, _password.text),
          isPassword: true,
          onSubmitted: _submit,
        ),
        AuthSubmitButton(
          label: 'Đăng ký',
          isBusy: ref.watch(authFormViewModelProvider),
          onPressed: _submit,
        ),
        AuthSwitchLink(
          question: 'Bạn đã có tài khoản?',
          action: 'Đăng nhập ngay',
          onTap: _openLogin,
        ),
      ],
    );
  }
}
