class Account {
  final String accountId;
  final String fullName;
  final String email;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? nationality;
  final String? avatar;
  final String? permanentAddress;
  final String? homeTown;
  final String? issuedDate;
  final String? issuedBy;
  final String? imgUrl;
  final bool? status;

  const Account({
    required this.accountId,
    required this.fullName,
    required this.email,
    this.dateOfBirth,
    this.gender,
    this.nationality,
    this.avatar,
    this.permanentAddress,
    this.homeTown,
    this.issuedDate,
    this.issuedBy,
    this.imgUrl,
    this.status,
  });

  static Account fromJson(data) {
    return Account(
      accountId: data['accountId'] as String,
      fullName: data['fullName'] as String,
      email: data['email'] as String,
      dateOfBirth: data['dateOfBirth'] != null
          ? DateTime.parse(data['dateOfBirth'] as String)
          : DateTime.now(),
      gender: data['gender'] as String?,
      nationality: data['nationality'] as String?,
      avatar: data['avatar'] as String?,
      permanentAddress: data['permanentAddress'] as String?,
      homeTown: data['homeTown'] as String?,
      issuedDate: data['issuedDate'] as String?,
      issuedBy: data['issuedBy'] as String?,
      imgUrl: data['imgUrl'] as String?,
      status: data['status'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountId': accountId,
      'fullName': fullName,
      'email': email,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'gender': gender,
      'nationality': nationality,
      'avatar': avatar,
      'permanentAddress': permanentAddress,
      'homeTown': homeTown,
      'issuedDate': issuedDate,
      'issuedBy': issuedBy,
      'imgUrl': imgUrl,
      'status': status,
    };
  }
}
