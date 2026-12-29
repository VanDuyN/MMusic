import 'package:flutter/material.dart';
import 'package:mmusic/common/color_extension.dart';
import 'package:mmusic/data/services/api_exception.dart';

/// What to tell the user about [error]. Server messages are not shown.
String describeError(Object? error) {
  if (error is! ApiException) return 'Đã xảy ra lỗi, vui lòng thử lại.';
  return switch (error.kind) {
    ApiErrorKind.network =>
      'Không kết nối được máy chủ. Vui lòng kiểm tra mạng.',
    ApiErrorKind.timeout => 'Máy chủ phản hồi quá lâu, vui lòng thử lại.',
    ApiErrorKind.unauthorized => 'Vui lòng đăng nhập lại.',
    ApiErrorKind.notFound => 'Không tìm thấy nội dung này.',
    ApiErrorKind.conflict => 'Dữ liệu đã tồn tại.',
    ApiErrorKind.rateLimited =>
      'Bạn thao tác quá nhiều lần, vui lòng thử lại sau ít phút.',
    ApiErrorKind.rejected => 'Thông tin gửi đi không hợp lệ.',
    ApiErrorKind.server ||
    ApiErrorKind.badResponse => 'Máy chủ đang gặp sự cố, vui lòng thử lại sau.',
  };
}

void showNotice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: TColor.primaryText,
            fontSize: 16,
          ),
        ),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        backgroundColor: TColor.primary,
        margin: const EdgeInsets.all(20),
      ),
    );
}
