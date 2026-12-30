import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';

/// Where to go once logged in: [from], or back to the screen below.
void leaveAuth(BuildContext context, String? from) =>
    from == null ? context.pop() : context.go(from);

/// Logo, title and form: the frame shared by the login and register screens.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 50),
                Image.asset(
                  'assets/img/logo_app.png',
                  height: 215,
                  width: 275,
                  fit: BoxFit.cover,
                ),
                const SizedBox(height: 28),
                Text(
                  title,
                  style: const TextStyle(color: AppColors.text, fontSize: 32),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 40,
                  ),
                  child: AutofillGroup(
                    child: Form(
                      key: formKey,
                      child: Column(children: children),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SafeArea(child: BackButton(color: AppColors.lightGray)),
        ],
      ),
    );
  }
}

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    required this.validator,
    this.isPassword = false,
    this.keyboardType,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final bool isPassword;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;

  final ValueChanged<String>? onChanged;

  /// Set on the last field: the keyboard then offers "done" and submits.
  final VoidCallback? onSubmitted;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late bool _isObscured = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    final onSubmitted = widget.onSubmitted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        onChanged: widget.onChanged,
        obscureText: _isObscured,
        enableSuggestions: !widget.isPassword,
        autocorrect: false,
        keyboardType: widget.keyboardType,
        autofillHints: widget.autofillHints,
        textInputAction: onSubmitted == null
            ? TextInputAction.next
            : TextInputAction.done,
        onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
        style: const TextStyle(color: AppColors.text),
        decoration: InputDecoration(
          // Filled here and not by a box around the field, so that what is
          // wrong with it reads below the colour.
          filled: true,
          fillColor: AppColors.darkGray,
          border: UnderlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          labelText: widget.label,
          labelStyle: const TextStyle(color: AppColors.textSecondary),
          floatingLabelStyle: WidgetStateTextStyle.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.focused)
                  ? AppColors.accentLight
                  : AppColors.textSecondary,
            ),
          ),
          errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
          errorMaxLines: 2,
          prefixIcon: Icon(widget.icon, color: AppColors.textSecondary),
          suffixIcon: widget.isPassword
              ? IconButton(
                  tooltip: _isObscured
                      ? context.l10n.showPassword
                      : context.l10n.hidePassword,
                  icon: Icon(
                    _isObscured ? Icons.visibility : Icons.visibility_off,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _isObscured = !_isObscured),
                )
              : null,
        ),
      ),
    );
  }
}

/// Why the form was refused. Stays until the user does something about it.
class AuthError extends StatelessWidget {
  const AuthError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppColors.error, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.isBusy,
    required this.onPressed,
  });

  final String label;
  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 5),
      child: ElevatedButton(
        onPressed: isBusy ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryStrong,
          disabledBackgroundColor: AppColors.primaryStrong,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
          elevation: 0,
          minimumSize: const Size(200, 50),
        ),
        child: isBusy
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.text,
                ),
              )
            : Text(
                label,
                style: const TextStyle(color: AppColors.text, fontSize: 16),
              ),
      ),
    );
  }
}

/// "Already have an account? Log in"
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          question,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        TextButton(
          onPressed: onTap,
          child: Text(action, style: const TextStyle(color: AppColors.primary)),
        ),
      ],
    );
  }
}
