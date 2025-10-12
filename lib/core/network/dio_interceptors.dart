import 'package:dio/dio.dart';
import '../storage/token_storage_service.dart';

/// Auth interceptor for adding token to requests and handling 401
class AuthInterceptor extends Interceptor {
  final TokenStorageService _tokenStorage = TokenStorageService();
  final Dio _dio;
  final Function()? onAuthFailure;

  AuthInterceptor(this._dio, {this.onAuthFailure});

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    await _attachTokenToRequest(options);
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Try to refresh token
      final refreshed = await _refreshAccessToken();

      if (refreshed) {
        // Retry the original request
        final newOptions = err.requestOptions;
        await _attachTokenToRequest(newOptions);

        try {
          final response = await _dio.fetch(newOptions);
          return handler.resolve(response);
        } catch (e) {
          // Refresh succeeded but retry failed
        }
      }

      // Refresh failed - handle auth failure
      await _handleAuthFailure();
      onAuthFailure?.call();
    }

    handler.next(err);
  }

  Future<void> _attachTokenToRequest(RequestOptions options) async {
    final accessToken = await _tokenStorage.getAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
  }

  Future<bool> _refreshAccessToken() async {
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _dio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(
          headers: {'Authorization': null}, // Don't send old token
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map;

        // Store new tokens
        await _tokenStorage.saveTokens(
          accessToken: data['accessToken'] as String,
          refreshToken: data['refreshToken'] as String?,
          expiresIn: data['expiresIn'] as int?,
        );

        return true;
      }
    } catch (_) {}

    return false;
  }

  Future<void> _handleAuthFailure() async {
    await _tokenStorage.clearTokens();
  }
}

/// Logging interceptor for debugging
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print('[DIO Request] ${options.method} ${options.uri}');
    print('[DIO Request Headers] ${options.headers}');
    print('[DIO Request Body] ${options.data}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print(
      '[DIO Response] ${response.statusCode} ${response.requestOptions.uri}',
    );
    print('[DIO Response Body] ${response.data}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print('[DIO Error] ${err.type} ${err.message}');
    print('[DIO Error Response] ${err.response?.data}');
    handler.next(err);
  }
}
