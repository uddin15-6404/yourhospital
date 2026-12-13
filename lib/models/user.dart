class User {
  final int id;
  final String name;
  final String username;
  final String status;
  final String? password;
  final List<String> roles;
  final List<int> roleIDs;
  final String? statusMessage;
  final String? lastSeen;
  final bool isOnline;
  final String? createdAt;
  final String? profilePic;

  User({
    required this.id,
    required this.name,
    required this.username,
    required this.status,
    this.profilePic,
    this.password,
    required this.roles,
    required this.roleIDs,
    this.statusMessage,
    this.lastSeen,
    this.isOnline = false,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      username: json['username'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
      profilePic: json['profile_pic'] as String?,
      roles: (json['roles'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      roleIDs: (json['role_ids'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList() ?? [],
      statusMessage: json['status_message'] as String?,
      lastSeen: json['last_seen'] as String?,
      isOnline: json['is_online'] as bool? ?? false,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final map = {
      'id': id,
      'name': name,
      'username': username,
      'status': status,
      'role_ids': roleIDs,
      'status_message': statusMessage,
      'last_seen': lastSeen,
      'is_online': isOnline,
    };
    if (profilePic != null && profilePic!.isNotEmpty) {
      map['profile_pic'] = profilePic!;
    }
    if (password != null && password!.isNotEmpty) {
      map['password'] = password!;
    }
    return map;
  }
}

class Role {
  final int id;
  final String name;
  final String slug;
  final List<String> permissions;
  final List<int> permissionIDs;

  Role({
    required this.id,
    required this.name,
    required this.slug,
    this.permissions = const [],
    this.permissionIDs = const [],
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      permissions: (json['permissions'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      permissionIDs: (json['permission_ids'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'permission_ids': permissionIDs,
    };
  }
}

class Permission {
  final int id;
  final String name;
  final String slug;

  Permission({required this.id, required this.name, required this.slug});

  factory Permission.fromJson(Map<String, dynamic> json) {
    return Permission(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
    );
  }
}
