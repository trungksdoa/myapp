import 'package:dio/dio.dart';
import 'dio_interceptors.dart';
import 'dio_error_handler.dart';
import '../storage/token_storage_service.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;
  DioClient._internal();

  late Dio _dio;
  String? _currentBaseUrl;

  final _tokenStorage = TokenStorageService();

  /// Initialize with default base URL
  Future<void> initialize(String baseUrl, {Function()? onAuthFailure}) async {
    _currentBaseUrl = baseUrl;
    _dio = Dio();
    _dio.options.baseUrl = baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 60);
    _dio.options.receiveTimeout = const Duration(seconds: 60);
    _dio.options.sendTimeout = const Duration(seconds: 60);

    // Add interceptors
    _dio.interceptors.add(AuthInterceptor(_dio, onAuthFailure: onAuthFailure));
    _dio.interceptors.add(LoggingInterceptor());
  }

  /// Create a temporary Dio instance with custom baseURL
  Dio _createDioWithBaseUrl(String baseUrl) {
    final dio = Dio();
    dio.options.baseUrl = baseUrl;
    dio.options.connectTimeout = const Duration(seconds: 30); // Reduced timeout
    dio.options.receiveTimeout = const Duration(seconds: 30);
    dio.options.sendTimeout = const Duration(seconds: 30);

    // Add interceptors directly instead of copying
    dio.interceptors.add(AuthInterceptor(dio, onAuthFailure: () {}));
    dio.interceptors.add(LoggingInterceptor());

    return dio;
  }

  // Token management methods (delegate to TokenStorageService)
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    int? expiresIn,
  }) => _tokenStorage.saveTokens(
    accessToken: accessToken,
    refreshToken: refreshToken,
    expiresIn: expiresIn,
  );

  Future<String?> getAccessToken() => _tokenStorage.getAccessToken();
  Future<String?> getRefreshToken() => _tokenStorage.getRefreshToken();
  Future<void> clearTokens() => _tokenStorage.clearTokens();
  Future<bool> hasValidToken() => _tokenStorage.hasValidToken();

  // HTTP Methods
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    String? customBaseUrl,
  }) async {
    try {
      if (customBaseUrl != null && customBaseUrl != _currentBaseUrl) {
        final tempDio = _createDioWithBaseUrl(customBaseUrl);
        return await tempDio.get(
          path,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        );
      }

      return await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw DioErrorHandler.handle(e);
    }
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    String? customBaseUrl,
  }) async {
    try {
      if (customBaseUrl != null && customBaseUrl != _currentBaseUrl) {
        final tempDio = _createDioWithBaseUrl(customBaseUrl);
        return await tempDio.post(
          path,
          data: data,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        );
      }

      return await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw DioErrorHandler.handle(e);
    }
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    String? customBaseUrl,
  }) async {
    try {
      if (customBaseUrl != null && customBaseUrl != _currentBaseUrl) {
        final tempDio = _createDioWithBaseUrl(customBaseUrl);
        return await tempDio.put(
          path,
          data: data,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        );
      }

      return await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw DioErrorHandler.handle(e);
    }
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    String? customBaseUrl,
  }) async {
    try {
      if (customBaseUrl != null && customBaseUrl != _currentBaseUrl) {
        final tempDio = _createDioWithBaseUrl(customBaseUrl);
        return await tempDio.delete(
          path,
          data: data,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        );
      }

      return await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw DioErrorHandler.handle(e);
    }
  }
}
