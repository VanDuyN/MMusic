import 'package:flutter/material.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/features/auth/view/login_view.dart';
import 'package:mmusic/ui/features/auth/view_model/auth_validators.dart';
import 'package:mmusic/ui/features/auth/widgets/auth_widgets.dart';
import 'package:provider/provider.dart';

/// Creates an account, logs in with it and closes itself.
class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _isBusy = false;

  @override
  void dispose() {
    for (final field in [_name, _email, _password, _confirmation]) {
      field.dispose();
    }
    super.dispose();
  }

  void _openLogin({String email = ''}) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => LoginView(initialEmail: email)),
    );
  }

  Future<void> _submit() async {
    if (_isBusy || !(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _isBusy = true);
    final auth = context.read<AuthRepository>();
    var isRegistered = false;
    try {
      await auth.register(
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
      isRegistered = true;
      await auth.login(email: _email.text, password: _password.text);
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      if (isRegistered) {
        showNotice(context, 'Đã tạo tài khoản. Vui lòng đăng nhập.');
        _openLogin(email: _email.text);
      } else {
        showNotice(
          context,
          error.kind == ApiErrorKind.conflict
              ? 'Email này đã được đăng ký.'
              : describeError(error),
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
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
        AuthSubmitButton(label: 'Đăng ký', isBusy: _isBusy, onPressed: _submit),
        AuthSwitchLink(
          question: 'Bạn đã có tài khoản?',
          action: 'Đăng nhập ngay',
          onTap: _openLogin,
        ),
      ],
    );
  }
}
