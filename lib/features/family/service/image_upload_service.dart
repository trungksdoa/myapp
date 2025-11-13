// lib/features/family/service/image_upload_service.dart

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:myapp/core/network/dio_client.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/core/utils/logger_service.dart';
import 'package:myapp/features/family/interface/image_upload_interface.dart';
import 'package:path/path.dart' as path;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ImageUploadService implements IImageUploadService {
  static final ImageUploadService _instance = ImageUploadService._internal();
  factory ImageUploadService() => _instance;
  ImageUploadService._internal();

  late final DioClient _dioClient;
  static String get _baseUrl =>
      dotenv.env['IMAGE_BASE_URL'] ?? 'https://image.devnest.io.vn/';
  bool _isInitialized = false;

  final AuthService _authService = AuthService();
  final logger = LoggerService.instance;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _authService.initialize();
      _dioClient = DioClient();
      _isInitialized = true;
    } catch (e) {
      logger.d('[ImageUploadService] Initialize failed: $e');
      _isInitialized = true;
      rethrow;
    }
  }

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  @override
  Future<List<CloudinaryAsset>> uploadImages(List<String> filePaths) async {
    await _ensureInitialized();

    try {
      // Lấy ownerId từ AuthService
      final ownerId = _authService.userId ?? '';
      if (ownerId.isEmpty) {
        logger.d('[ImageUpload] ownerId is empty, cannot upload');
        return [];
      }

      final formData = FormData();

      // Add files
      for (String filePath in filePaths) {
        final file = File(filePath);
        if (!file.existsSync()) {
          logger.d('[ImageUpload] File not found: $filePath');
          continue;
        }

        final fileName = path.basename(filePath);
        final multipartFile = await MultipartFile.fromFile(
          filePath,
          filename: fileName,
        );

        formData.files.add(MapEntry('File', multipartFile));
      }

      // Add form fields
      formData.fields.add(MapEntry('Folder', 'groups/$ownerId'));
      formData.fields.add(
        MapEntry(
          'PublicId',
          'carenest_${DateTime.now().millisecondsSinceEpoch}',
        ),
      );

      final response = await _dioClient.post(
        '/api/Images/$ownerId',
        data: formData,
        customBaseUrl: _baseUrl,
      );

      logger.d('[ImageUpload] Raw response: ${response.data}');

      // Response.data chính là Map object cần parse
      if (response.data is Map<String, dynamic>) {
        final asset = CloudinaryAsset.fromJson(response.data);

        logger.d('[ImageUpload] Parsed 1 asset');
        logger.d('[ImageUpload] Asset secureUrl: ${asset.secureUrl}');

        return [asset];
      } else {
        logger.d(
          '[ImageUpload] Unexpected response type: ${response.data.runtimeType}',
        );
        return [];
      }
    } catch (e, stackTrace) {
      logger.d('[ImageUpload] Error: $e');
      logger.d('[ImageUpload] StackTrace: $stackTrace');
      return [];
    }
  }
}
