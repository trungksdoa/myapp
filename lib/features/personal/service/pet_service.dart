// lib/features/personal/service/pet_service.dart

import 'package:myapp/core/network/dio_client.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/core/utils/logger_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../interface/pet_interface.dart';
import 'package:myapp/shared/model/pet.dart';
import 'package:dio/dio.dart';

class PetService implements IPetService {
  static final PetService _instance = PetService._internal();
  factory PetService() => _instance;
  PetService._internal();

  late final DioClient _dioClient;
  static String get _baseUrl =>
      dotenv.env['PET_BASE_URL'] ?? 'https://pet.devnest.io.vn';
  bool _isInitialized = false;

  final AuthService _authService = AuthService();
  final logger = LoggerService.instance;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _authService.initialize();
      _dioClient = DioClient();
      _isInitialized = true;
    } catch (e) {
      logger.d('[PetService] Initialize failed: $e');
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
  Future<PetResponse> getUserPets({required String accountId}) async {
    await _ensureInitialized();

    try {
      final queryParams = <String, dynamic>{'accountId': accountId};

      final response = await _dioClient.get(
        '/api/pets/personal',
        queryParameters: queryParams,
        customBaseUrl: _baseUrl,
      );

      logger.d('[PetService] Raw response: ${response.data}');

      final dynamic payload = response.data;
      List<dynamic>? list;

      if (payload is List) {
        list = payload;
      } else if (payload is Map && payload['data'] is List) {
        list = payload['data'] as List<dynamic>;
      }

      if (list == null) {
        logger.d('[PetService] Unexpected response shape for getUserPets');
        return PetResponse(
          success: false,
          message: 'Unexpected response format',
        );
      }

      final pets = list
          .map((json) => Pet.fromJson(json as Map<String, dynamic>))
          .toList();

      return PetResponse(
        success: true,
        data: pets,
        message: 'Lấy danh sách thú cưng thành công',
      );
    } catch (e) {
      logger.d('[PetService] Get user pets failed: $e');
      return PetResponse(success: false, message: 'Lỗi: $e');
    }
  }

  @override
  Future<PetResponse> createPet({
    required String accountId,
    required String name,
    required String petType,
    String? imgUrls,
    String? birthday,
    String? size,
    String? gender,
  }) async {
    await _ensureInitialized();

    try {
      // Tạo form data
      final formData = FormData.fromMap({
        'name': name,
        'accountId': accountId,
        'petType': petType,
        if (imgUrls != null && imgUrls.isNotEmpty) 'imgUrls': imgUrls,
        if (birthday != null && birthday.isNotEmpty) 'birthday': birthday,
        if (size != null && size.isNotEmpty) 'size': size,
        if (gender != null && gender.isNotEmpty) 'gender': gender,
      });

      logger.d('[PetService] Creating pet with data: ${formData.fields}');

      final response = await _dioClient.post(
        '/api/pets',
        data: formData,
        customBaseUrl: _baseUrl,
      );

      logger.d('[PetService] Create pet response: ${response.data}');

      // Kiểm tra response success
      if (response.statusCode == 200 || response.statusCode == 201) {
        return PetResponse(success: true, message: 'Tạo thú cưng thành công');
      } else {
        return PetResponse(success: false, message: 'Tạo thú cưng thất bại');
      }
    } catch (e) {
      logger.d('[PetService] Create pet failed: $e');
      return PetResponse(success: false, message: 'Lỗi tạo thú cưng: $e');
    }
  }

  @override
  Future<PetResponse> updatePet({
    required String petId,
    required String accountId,
    required String name,
    required String petType,
    String? imgUrls,
    String? birthday,
    String? size,
    String? gender,
  }) async {
    await _ensureInitialized();

    try {
      // Tạo form data cho update
      final formData = FormData.fromMap({
        'name': name,
        'accountId': accountId,
        'petType': petType,
        if (imgUrls != null && imgUrls.isNotEmpty) 'imgUrls': imgUrls,
        if (birthday != null && birthday.isNotEmpty) 'birthday': birthday,
        if (size != null && size.isNotEmpty) 'size': size,
        if (gender != null && gender.isNotEmpty) 'gender': gender,
      });

      logger.d(
        '[PetService] Updating pet $petId with data: ${formData.fields}',
      );

      final response = await _dioClient.put(
        '/api/pets/$petId',
        data: formData,
        customBaseUrl: _baseUrl,
      );

      logger.d('[PetService] Update pet response: ${response.data}');

      // Kiểm tra response success
      if (response.statusCode == 200 || response.statusCode == 201) {
        return PetResponse(
          success: true,
          message: 'Cập nhật thú cưng thành công',
        );
      } else {
        return PetResponse(
          success: false,
          message: 'Cập nhật thú cưng thất bại',
        );
      }
    } catch (e) {
      logger.d('[PetService] Update pet failed: $e');
      return PetResponse(success: false, message: 'Lỗi cập nhật thú cưng: $e');
    }
  }
}
