// lib/features/personal/interface/pet_interface.dart

import 'package:myapp/shared/model/pet.dart';

/// Response wrapper cho Pet API
class PetResponse {
  final bool success;
  final List<Pet>? data;
  final String? message;

  PetResponse({required this.success, this.data, this.message});
}

/// Interface cho Pet Service
abstract class IPetService {
  Future<void> initialize();

  /// Lấy danh sách pets của user
  Future<PetResponse> getUserPets({required String accountId});

  /// Tạo pet mới
  Future<PetResponse> createPet({
    required String accountId,
    required String name,
    required String petType,
    String? imgUrls,
    String? birthday,
    String? size,
    String? gender,
  });

  /// Cập nhật thông tin pet
  Future<PetResponse> updatePet({
    required String petId,
    required String accountId,
    required String name,
    required String petType,
    String? imgUrls,
    String? birthday,
    String? size,
    String? gender,
  });
}
