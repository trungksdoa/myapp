// lib/features/order/interface/address_interface.dart

import '../model/address.dart';

/// Interface cho Address Service
abstract class IAddressService {
  /// Khởi tạo service
  Future<void> initialize();

  /// Lấy danh sách địa chỉ theo accountId
  Future<AddressResponse> getAddressesByAccountId({
    required String accountId,
    int pageIndex = 1,
    int pageSize = 10,
    String sortDirection = 'asc',
  });

  /// Tạo địa chỉ mới
  Future<AddressResponse> createAddress(CreateAddressRequest request);
}
