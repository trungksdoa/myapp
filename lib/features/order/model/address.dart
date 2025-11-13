// lib/features/order/model/address.dart

/// Model cho địa chỉ giao hàng
class Address {
  final String id;
  final String receiverName;
  final String addressName;
  final String phoneNumber;
  final String accountId;

  Address({
    required this.id,
    required this.receiverName,
    required this.addressName,
    required this.phoneNumber,
    required this.accountId,
  });

  /// Tạo Address từ JSON
  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as String,
      receiverName: json['receiverName'] as String,
      addressName: json['addressName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      accountId: json['accountId'] as String,
    );
  }

  /// Chuyển Address thành JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'receiverName': receiverName,
      'addressName': addressName,
      'phoneNumber': phoneNumber,
      'accountId': accountId,
    };
  }

  /// Copy with method để tạo bản sao với các field được thay đổi
  Address copyWith({
    String? id,
    String? receiverName,
    String? addressName,
    String? phoneNumber,
    String? accountId,
  }) {
    return Address(
      id: id ?? this.id,
      receiverName: receiverName ?? this.receiverName,
      addressName: addressName ?? this.addressName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      accountId: accountId ?? this.accountId,
    );
  }

  @override
  String toString() {
    return 'Address(id: $id, receiverName: $receiverName, addressName: $addressName, phoneNumber: $phoneNumber, accountId: $accountId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Address &&
        other.id == id &&
        other.receiverName == receiverName &&
        other.addressName == addressName &&
        other.phoneNumber == phoneNumber &&
        other.accountId == accountId;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        receiverName.hashCode ^
        addressName.hashCode ^
        phoneNumber.hashCode ^
        accountId.hashCode;
  }
}

/// Model cho danh sách địa chỉ (phần data trong response)
class AddressListData {
  final List<Address> items;
  final int totalItems;
  final int pageNumber;
  final int pageSize;
  final int totalPages;

  AddressListData({
    required this.items,
    required this.totalItems,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
  });

  /// Tạo AddressListData từ JSON
  factory AddressListData.fromJson(Map<String, dynamic> json) {
    return AddressListData(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((item) => Address.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      totalItems: json['totalItems'] as int? ?? 0,
      pageNumber: json['pageNumber'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 10,
      totalPages: json['totalPages'] as int? ?? 1,
    );
  }

  /// Chuyển AddressListData thành JSON
  Map<String, dynamic> toJson() {
    return {
      'items': items.map((item) => item.toJson()).toList(),
      'totalItems': totalItems,
      'pageNumber': pageNumber,
      'pageSize': pageSize,
      'totalPages': totalPages,
    };
  }

  @override
  String toString() {
    return 'AddressListData(items: ${items.length}, totalItems: $totalItems, pageNumber: $pageNumber, pageSize: $pageSize, totalPages: $totalPages)';
  }
}

/// Model cho response của API address
class AddressResponse {
  final bool success;
  final String message;
  final AddressListData? data;

  AddressResponse({required this.success, required this.message, this.data});

  /// Tạo AddressResponse từ JSON
  factory AddressResponse.fromJson(Map<String, dynamic> json) {
    return AddressResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] != null
          ? AddressListData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Chuyển AddressResponse thành JSON
  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data?.toJson()};
  }

  @override
  String toString() {
    return 'AddressResponse(success: $success, message: $message, data: $data)';
  }
}

/// Model cho request tạo địa chỉ mới
class CreateAddressRequest {
  final String receiverName;
  final String addressName;
  final String phoneNumber;
  final String accountId;

  CreateAddressRequest({
    required this.receiverName,
    required this.addressName,
    required this.phoneNumber,
    required this.accountId,
  });

  /// Chuyển thành JSON cho HTTP request
  Map<String, dynamic> toJson() {
    return {
      'receiverName': receiverName,
      'addressName': addressName,
      'phoneNumber': phoneNumber,
      'accountId': accountId,
    };
  }

  @override
  String toString() {
    return 'CreateAddressRequest(receiverName: $receiverName, addressName: $addressName, phoneNumber: $phoneNumber, accountId: $accountId)';
  }
}
