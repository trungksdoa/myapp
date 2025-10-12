import 'package:dio/dio.dart';

class DioErrorHandler {
  static Exception handle(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Kết nối mạng bị timeout');

      case DioExceptionType.badResponse:
        return _handleResponseError(e);

      case DioExceptionType.cancel:
        return Exception('Yêu cầu bị hủy');

      default:
        return Exception('Lỗi kết nối mạng');
    }
  }

  static Exception _handleResponseError(DioException e) {
    final statusCode = e.response?.statusCode;
    final message = e.response?.data?['message'] as String?;

    switch (statusCode) {
      case 400:
        return Exception(message ?? 'Yêu cầu không hợp lệ');
      case 401:
        return Exception('Phiên đăng nhập hết hạn');
      case 403:
        return Exception('Không có quyền truy cập');
      case 404:
        return Exception('Không tìm thấy dữ liệu');
      case 422:
        return Exception(message ?? 'Dữ liệu không hợp lệ');
      case 500:
        return Exception('Lỗi máy chủ');
      default:
        return Exception(message ?? 'Đã có lỗi xảy ra');
    }
  }
}
