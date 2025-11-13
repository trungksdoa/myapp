class Blog {
  final int id;
  final String description;
  final String? imgUrls;
  final List<PetPost>? petPosts;
  final String? accountId;
  final String? accountName;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? groupId;

  Blog({
    required this.id,
    required this.description,
    this.imgUrls,
    this.petPosts,
    this.accountId,
    this.accountName,
    this.createdAt,
    this.updatedAt,
    this.groupId,
  });

  factory Blog.fromJson(Map<String, dynamic> json) {
    return Blog(
      id: json['id'] as int,
      description: json['description'] as String? ?? '',
      imgUrls: json['imgUrls'] as String? ?? '',
      petPosts: (json['petPosts'] as List<dynamic>?)
          ?.map((pet) => PetPost.fromJson(pet as Map<String, dynamic>))
          .toList(),
      accountId: json['accountId'] as String?,
      accountName: json['accountName'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse("${json['createdAt']}Z")
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse("${json['updatedAt']}Z")
          : null,
      groupId: json['groupId'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'imgUrls': imgUrls,
      'petPosts': petPosts?.map((pet) => pet.toJson()).toList(),
      'accountId': accountId,
      'accountName': accountName,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'groupId': groupId,
    };
  }

  Blog copyWith({
    int? id,
    String? description,
    String? imgUrls,
    List<PetPost>? petPosts,
    String? accountId,
    String? accountName,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? groupId,
  }) {
    return Blog(
      id: id ?? this.id,
      description: description ?? this.description,
      imgUrls: imgUrls ?? this.imgUrls,
      petPosts: petPosts ?? this.petPosts,
      accountId: accountId ?? this.accountId,
      accountName: accountName ?? this.accountName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      groupId: groupId ?? this.groupId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Blog &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          description == other.description &&
          imgUrls == other.imgUrls &&
          petPosts == other.petPosts &&
          accountId == other.accountId &&
          accountName == other.accountName &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          groupId == other.groupId;

  @override
  int get hashCode =>
      id.hashCode ^
      description.hashCode ^
      imgUrls.hashCode ^
      petPosts.hashCode ^
      accountId.hashCode ^
      accountName.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode ^
      groupId.hashCode;

  @override
  String toString() {
    return 'Blog(id: $id, description: $description, imgUrls: $imgUrls, petPosts: $petPosts, accountId: $accountId, accountName: $accountName, createdAt: $createdAt, updatedAt: $updatedAt, groupId: $groupId)';
  }
}

class PetPost {
  final int id;
  final int postId;
  final int petId;
  final String petName;
  final int displayOrder;
  final bool isPrimary;

  PetPost({
    required this.id,
    required this.postId,
    required this.petId,
    required this.petName,
    required this.displayOrder,
    required this.isPrimary,
  });

  factory PetPost.fromJson(Map<String, dynamic> json) {
    return PetPost(
      id: json['id'] as int,
      postId: json['postId'] as int,
      petId: json['petId'] as int,
      petName: json['petName'] as String,
      displayOrder: json['displayOrder'] as int,
      isPrimary: json['isPrimary'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'petId': petId,
      'petName': petName,
      'displayOrder': displayOrder,
      'isPrimary': isPrimary,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PetPost &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          postId == other.postId &&
          petId == other.petId &&
          petName == other.petName &&
          displayOrder == other.displayOrder &&
          isPrimary == other.isPrimary;

  @override
  int get hashCode =>
      id.hashCode ^
      postId.hashCode ^
      petId.hashCode ^
      petName.hashCode ^
      displayOrder.hashCode ^
      isPrimary.hashCode;

  @override
  String toString() {
    return 'PetPost(id: $id, postId: $postId, petId: $petId, petName: $petName, displayOrder: $displayOrder, isPrimary: $isPrimary)';
  }
}
