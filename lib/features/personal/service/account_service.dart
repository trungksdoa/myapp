import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:myapp/core/network/dio_client.dart';
import 'package:myapp/shared/model/account.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AccountService {
  static final AccountService _instance = AccountService._internal();
  factory AccountService() => _instance;
  AccountService._internal();

  late final DioClient _dioService;

  static String get customBaseUrl =>
      dotenv.env['ACCOUNT_BASE_URL'] ?? 'https://auth.devnest.io.vn/';

  bool _isInitialized = false;

  // ✅ Proper async initialization
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _dioService = DioClient();
      await _dioService.initialize(customBaseUrl);
      _isInitialized = true;
    } catch (e) {
      print('[AccountService] Initialize failed: $e');
      _isInitialized = true;
    }
  }

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  Future<Account?> getAccountById(String id) async {
    await _ensureInitialized();

    try {
      final response = await _dioService.get(
        '/api/admin/accounts/$id',
        customBaseUrl: customBaseUrl,
      );
      final data = response.data as Map<String, dynamic>;
      return Account.fromJson(data);
    } catch (e) {
      print('[AccountService] Get account by id failed: $e');
      return null;
    }
  }

  Future<void> updateProfile(
    String id,
    Map<String, dynamic> profileData,
  ) async {
    await _ensureInitialized();

    try {
      await _dioService.put(
        '/api/admin/accounts/$id',
        data: profileData,
        customBaseUrl: customBaseUrl,
      );
    } catch (e) {
      print('[AccountService] Update profile failed: $e');
      if (e is Exception) rethrow;
      throw Exception('Cập nhật thông tin thất bại: ${e.toString()}');
    }
  }
}
