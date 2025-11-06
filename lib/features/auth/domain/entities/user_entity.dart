class UserEntity {
  final String id;
  final String email;
  final String name;
  final String role; // 'landlord' or 'tenant'
  final String? phone;
  final String? profileImageUrl;
  final List<String> propertyIds;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.phone,
    this.profileImageUrl,
    this.propertyIds = const [],
    required this.createdAt,
    this.lastLoginAt,
  });

  bool get isLandlord => role == 'landlord';
  bool get isTenant => role == 'tenant';

  UserEntity copyWith({
    String? id,
    String? email,
    String? name,
    String? role,
    String? phone,
    String? profileImageUrl,
    List<String>? propertyIds,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      propertyIds: propertyIds ?? this.propertyIds,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role,
      'phone': phone,
      'profileImageUrl': profileImageUrl,
      'propertyIds': propertyIds,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
    };
  }

  factory UserEntity.fromMap(Map<String, dynamic> map) {
    return UserEntity(
      id: map['id'] as String,
      email: map['email'] as String,
      name: map['name'] as String,
      role: map['role'] as String,
      phone: map['phone'] as String?,
      profileImageUrl: map['profileImageUrl'] as String?,
      propertyIds: List<String>.from(map['propertyIds'] ?? []),
      createdAt: DateTime.parse(map['createdAt'] as String),
      lastLoginAt: map['lastLoginAt'] != null
          ? DateTime.parse(map['lastLoginAt'] as String)
          : null,
    );
  }
}
