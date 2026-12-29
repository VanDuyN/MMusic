/// Same rules as the backend, so that most mistakes are caught before a
/// request is sent.
const minPasswordLength = 8;

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String? validateRequired(String? value, String label) =>
    value == null || value.trim().isEmpty ? 'Vui lòng nhập $label' : null;

String? validateEmail(String? value) {
  final missing = validateRequired(value, 'email');
  if (missing != null) return missing;
  return _emailPattern.hasMatch(value!.trim()) ? null : 'Email không hợp lệ';
}

String? validateNewPassword(String? value) {
  if (value == null || value.isEmpty) return 'Vui lòng nhập mật khẩu';
  return value.length < minPasswordLength
      ? 'Mật khẩu cần ít nhất $minPasswordLength ký tự'
      : null;
}

String? validateConfirmation(String? value, String password) {
  if (value == null || value.isEmpty) return 'Vui lòng xác nhận mật khẩu';
  return value == password ? null : 'Mật khẩu xác nhận không khớp';
}
