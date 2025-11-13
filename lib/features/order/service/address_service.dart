// lib/features/order/service/address_service.dart

import 'package:myapp/core/network/dio_client.dart';
import 'package:myapp/features/auth/service/auth_service.dart';
import 'package:myapp/core/utils/logger_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../interface/address_interface.dart';
import '../model/address.dart';

class AddressService implements IAddressService {
  static final AddressService _instance = AddressService._internal();
  factory AddressService() => _instance;
  AddressService._internal();

  late final DioClient _dioClient;
  static String get _baseUrl =>
      dotenv.env['ADDRESS_BASE_URL'] ?? 'https://address.devnest.io.vn';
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
      logger.d('[AddressService] Initialize failed: $e');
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
  Future<AddressResponse> getAddressesByAccountId({
    required String accountId,
    int pageIndex = 1,
    int pageSize = 10,
    String sortDirection = 'asc',
  }) async {
    await _ensureInitialized();

    try {
      final queryParams = {
        'pageIndex': pageIndex.toString(),
        'pageSize': pageSize.toString(),
        'sortDirection': sortDirection,
        'accountId': accountId,
      };

      logger.d('[AddressService] Getting addresses for account: $accountId');

      final response = await _dioClient.get(
        '/api/address',
        queryParameters: queryParams,
        customBaseUrl: _baseUrl,
      );

      logger.d('[AddressService] Response received: ${response.statusCode}');

      if (response.statusCode == 200 && response.data != null) {
        final addressResponse = AddressResponse.fromJson(response.data);
        logger.d(
          '[AddressService] Successfully parsed ${addressResponse.data?.items.length ?? 0} addresses',
        );
        return addressResponse;
      } else {
        logger.e(
          '[AddressService] Failed to get addresses: ${response.statusCode}',
        );
        return AddressResponse(
          success: false,
          message: 'Failed to get addresses',
          data: null,
        );
      }
    } catch (e) {
      logger.e('[AddressService] Error getting addresses: $e');
      return AddressResponse(success: false, message: 'Error: $e', data: null);
    }
  }

  @override
  Future<AddressResponse> createAddress(CreateAddressRequest request) async {
    await _ensureInitialized();

    try {
      logger.d(
        '[AddressService] Creating address for account: ${request.accountId}',
      );

      final response = await _dioClient.post(
        '/api/address',
        data: request.toJson(),
        customBaseUrl: _baseUrl,
      );

      logger.d(
        '[AddressService] Create address response: ${response.statusCode}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // API có thể trả về success response hoặc data trực tiếp
        if (response.data != null && response.data['success'] == true) {
          return AddressResponse.fromJson(response.data);
        } else {
          // Nếu API trả về data trực tiếp, wrap vào AddressResponse
          return AddressResponse(
            success: true,
            message: 'Address created successfully',
            data: null, // Có thể null vì đây là create, không trả về list
          );
        }
      } else {
        logger.e(
          '[AddressService] Failed to create address: ${response.statusCode}',
        );
        return AddressResponse(
          success: false,
          message: response.data?['message'] ?? 'Failed to create address',
          data: null,
        );
      }
    } catch (e) {
      logger.e('[AddressService] Error creating address: $e');
      return AddressResponse(success: false, message: 'Error: $e', data: null);
    }
  }
}
