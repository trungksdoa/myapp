// lib/features/order/model/order.dart

class OrderItem {
  final String productDetailId;
  final String productName;
  final double price;
  final int quantity;

  OrderItem({
    required this.productName,
    required this.price,
    required this.productDetailId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {
      'productDetailId': productDetailId,
      'quantity': quantity,
      'price': price,
    };
  }
}

class OrderCreateRequest {
  final String customerId;
  final String shopId;
  final String shipAddressId;
  final double totalAmount;
  final String paymentMethod;
  final String note;
  final int status;
  final String bankId;
  final String bankTransactionId;
  final bool isPaid;
  final List<OrderItem> items;

  OrderCreateRequest({
    required this.customerId,
    required this.shopId,
    required this.shipAddressId,
    required this.totalAmount,
    required this.paymentMethod,
    required this.note,
    required this.status,
    required this.bankId,
    required this.bankTransactionId,
    required this.isPaid,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'shopId': shopId,
      'shipAddressId': shipAddressId,
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'note': note,
      'status': status,
      'bankId': bankId,
      'bankTransactionId': bankTransactionId,
      'isPaid': isPaid,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

// Helper parsing functions to make JSON factories more robust
String _asString(dynamic v) {
  if (v == null) return '';
  if (v is String) return v;
  return v.toString();
}

double _asDouble(dynamic v) {
  if (v == null) return 0.0;
  if (v is num) return v.toDouble();
  return double.tryParse(_asString(v)) ?? 0.0;
}

int _asInt(dynamic v) {
  if (v == null) return 0;
  if (v is int) return v;
  return int.tryParse(_asString(v)) ?? 0;
}

bool _asBool(dynamic v) {
  if (v == null) return false;
  if (v is bool) return v;
  final s = _asString(v).toLowerCase();
  return s == 'true' || s == '1';
}

DateTime _parseDate(dynamic v) {
  if (v == null) return DateTime.fromMillisecondsSinceEpoch(0);
  if (v is DateTime) return v;
  final s = _asString(v);
  try {
    return DateTime.parse(s);
  } catch (_) {
    try {
      return DateTime.parse(
        '$s'
        'Z',
      );
    } catch (_) {
      return DateTime.fromMillisecondsSinceEpoch(0);
    }
  }
}

class Order {
  final String customerId;
  final String shopId;
  final String shipAddressId;
  final double totalAmount;
  final String paymentMethod;
  final String note;
  final int status;
  final String bankId;
  final String bankTransactionId;
  final bool isPaid;
  final String id;
  final String? createdBy;
  final String? updatedBy;
  final String? deletedBy;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deleteAt;

  Order({
    required this.customerId,
    required this.shopId,
    required this.shipAddressId,
    required this.totalAmount,
    required this.paymentMethod,
    required this.note,
    required this.status,
    required this.bankId,
    required this.bankTransactionId,
    required this.isPaid,
    required this.id,
    this.createdBy,
    this.updatedBy,
    this.deletedBy,
    required this.createdAt,
    this.updatedAt,
    this.deleteAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    String _asString(dynamic v) {
      if (v == null) return '';
      if (v is String) return v;
      return v.toString();
    }

    double _asDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      final parsed = double.tryParse(_asString(v));
      return parsed ?? 0.0;
    }

    int _asInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      final parsed = int.tryParse(_asString(v));
      return parsed ?? 0;
    }

    bool _asBool(dynamic v) {
      if (v == null) return false;
      if (v is bool) return v;
      final s = _asString(v).toLowerCase();
      if (s == 'true' || s == '1') return true;
      return false;
    }

    DateTime _parseDate(dynamic v) {
      if (v == null) return DateTime.fromMillisecondsSinceEpoch(0);
      if (v is DateTime) return v;
      try {
        // Some APIs omit timezone; try parse then add Z if necessary
        final s = _asString(v);
        return DateTime.parse(s);
      } catch (_) {
        try {
          return DateTime.parse('${_asString(v)}Z');
        } catch (_) {
          return DateTime.fromMillisecondsSinceEpoch(0);
        }
      }
    }

    return Order(
      customerId: _asString(json['customerId']),
      shopId: _asString(json['shopId']),
      shipAddressId: _asString(json['shipAddressId']),
      totalAmount: _asDouble(json['totalAmount']),
      paymentMethod: _asString(json['paymentMethod']),
      note: _asString(json['note']),
      status: _asInt(json['status']),
      bankId: _asString(json['bankId']),
      bankTransactionId: _asString(json['bankTransactionId']),
      isPaid: _asBool(json['isPaid']),
      id: _asString(json['id']),
      createdBy: json['createdBy'] != null
          ? _asString(json['createdBy'])
          : null,
      updatedBy: json['updatedBy'] != null
          ? _asString(json['updatedBy'])
          : null,
      deletedBy: json['deletedBy'] != null
          ? _asString(json['deletedBy'])
          : null,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: json['updatedAt'] != null
          ? _parseDate(json['updatedAt'])
          : null,
      deleteAt: json['deleteAt'] != null ? _parseDate(json['deleteAt']) : null,
    );
  }
}

class OrderResponse {
  final bool success;
  final String message;
  final Order? order;
  final PaymentQr? paymentQr;
  final Map<String, dynamic>? data;

  OrderResponse({
    required this.success,
    required this.message,
    this.order,
    this.paymentQr,
    this.data,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return OrderResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      order: data != null && data['order'] != null
          ? Order.fromJson(Map<String, dynamic>.from(data['order']))
          : null,
      paymentQr: data != null && data['paymentQr'] != null
          ? PaymentQr.fromJson(Map<String, dynamic>.from(data['paymentQr']))
          : null,
      data: data is Map<String, dynamic>
          ? Map<String, dynamic>.from(data)
          : null,
    );
  }
}

class PaymentQr {
  final String qrCode;
  final String qrImageUrl;
  final String vietQRCode;
  final String bankName;
  final String bankCode;
  final String accountNumber;
  final String accountName;
  final double amount;
  final String description;
  final String orderId;
  final String template;
  final bool download;
  final DateTime createdAt;
  final DateTime expiresAt;

  PaymentQr({
    required this.qrCode,
    required this.qrImageUrl,
    required this.vietQRCode,
    required this.bankName,
    required this.bankCode,
    required this.accountNumber,
    required this.accountName,
    required this.amount,
    required this.description,
    required this.orderId,
    required this.template,
    required this.download,
    required this.createdAt,
    required this.expiresAt,
  });

  factory PaymentQr.fromJson(Map<String, dynamic> json) {
    return PaymentQr(
      qrCode: _asString(json['qrCode']),
      qrImageUrl: _asString(json['qrImageUrl']),
      vietQRCode: _asString(json['vietQRCode']),
      bankName: _asString(json['bankName']),
      bankCode: _asString(json['bankCode']),
      accountNumber: _asString(json['accountNumber']),
      accountName: _asString(json['accountName']),
      amount: _asDouble(json['amount']),
      description: _asString(json['description']),
      orderId: _asString(json['orderId']),
      template: _asString(json['template']),
      download: _asBool(json['download']),
      createdAt: _parseDate(json['createdAt']),
      expiresAt: _parseDate(json['expiresAt']),
    );
  }
}

class OrderListResponse {
  final bool success;
  final String message;
  final OrderListData data;

  OrderListResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory OrderListResponse.fromJson(Map<String, dynamic> json) {
    return OrderListResponse(
      success: json['success'] as bool,
      message: _asString(json['message']),
      data: OrderListData.fromJson(
        Map<String, dynamic>.from(json['data'] ?? {}),
      ),
    );
  }
}

class OrderListData {
  final List<Order> items;
  final int totalItems;
  final int pageNumber;
  final int pageSize;
  final int totalPages;

  OrderListData({
    required this.items,
    required this.totalItems,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
  });

  factory OrderListData.fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['items'] as List<dynamic>? ?? <dynamic>[];
    return OrderListData(
      items: itemsRaw.map((e) {
        if (e is Map<String, dynamic>) return Order.fromJson(e);
        if (e is Map) return Order.fromJson(Map<String, dynamic>.from(e));
        return Order.fromJson({});
      }).toList(),
      totalItems: _asInt(json['totalItems']),
      pageNumber: _asInt(json['pageNumber']),
      pageSize: _asInt(json['pageSize']),
      totalPages: _asInt(json['totalPages']),
    );
  }
}
