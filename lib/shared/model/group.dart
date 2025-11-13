class Group {
  final int id;
  final String name;
  final int memberCount;
  final String? imgUrl;
  final String? createdById;
  final int postCount;

  Group({
    required this.id,
    required this.name,
    required this.memberCount,
    this.imgUrl,
    this.createdById,
    this.postCount = 0,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    final jsonData = json['data'] ?? json;
    return Group(
      id: jsonData['id'] as int,
      name: jsonData['name'] as String,
      memberCount: jsonData['memberCount'] as int? ?? 0,
      imgUrl: jsonData['imgUrl'] as String?,
      createdById: jsonData['createdById'] as String?,
      postCount: jsonData['postCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'memberCount': memberCount,
      'imgUrl': imgUrl,
      'createdById': createdById,
      'postCount': postCount,
    };
  }

  Group copyWith({
    int? id,
    String? name,
    int? memberCount,
    String? imgUrl,
    String? createdById,
    int? postCount,
  }) {
    return Group(
      id: id ?? this.id,
      name: name ?? this.name,
      memberCount: memberCount ?? this.memberCount,
      imgUrl: imgUrl ?? this.imgUrl,
      createdById: createdById ?? this.createdById,
      postCount: postCount ?? this.postCount,
    );
  }
}

class GroupMember {
  int? id;
  String? accountId;
  String? accountFullName;
  int? groupId;

  GroupMember({this.id, this.accountId, this.accountFullName, this.groupId});

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      id: json['id'] as int?,
      accountId: json['accountId'] as String?,
      groupId: json['groupId'] as int?,
      accountFullName: json['accountFullName'] as String?,
    );
  }
}
