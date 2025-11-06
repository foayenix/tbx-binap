class PropertyEntity {
  final String id;
  final String name;
  final String address;
  final String postcode;
  final int bedrooms;
  final String landlordId;
  final String landlordName;
  final List<String> tenantIds;
  final String inviteCode;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? binRotaConfig;
  final String? houseRules;

  const PropertyEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.postcode,
    required this.bedrooms,
    required this.landlordId,
    required this.landlordName,
    this.tenantIds = const [],
    required this.inviteCode,
    required this.createdAt,
    this.updatedAt,
    this.binRotaConfig,
    this.houseRules,
  });

  int get totalTenants => tenantIds.length;
  int get availableRooms => bedrooms - tenantIds.length;
  bool get isFull => tenantIds.length >= bedrooms;

  PropertyEntity copyWith({
    String? id,
    String? name,
    String? address,
    String? postcode,
    int? bedrooms,
    String? landlordId,
    String? landlordName,
    List<String>? tenantIds,
    String? inviteCode,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? binRotaConfig,
    String? houseRules,
  }) {
    return PropertyEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      postcode: postcode ?? this.postcode,
      bedrooms: bedrooms ?? this.bedrooms,
      landlordId: landlordId ?? this.landlordId,
      landlordName: landlordName ?? this.landlordName,
      tenantIds: tenantIds ?? this.tenantIds,
      inviteCode: inviteCode ?? this.inviteCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      binRotaConfig: binRotaConfig ?? this.binRotaConfig,
      houseRules: houseRules ?? this.houseRules,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'postcode': postcode,
      'bedrooms': bedrooms,
      'landlordId': landlordId,
      'landlordName': landlordName,
      'tenantIds': tenantIds,
      'inviteCode': inviteCode,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'binRotaConfig': binRotaConfig,
      'houseRules': houseRules,
    };
  }

  factory PropertyEntity.fromMap(Map<String, dynamic> map) {
    return PropertyEntity(
      id: map['id'] as String,
      name: map['name'] as String,
      address: map['address'] as String,
      postcode: map['postcode'] as String,
      bedrooms: map['bedrooms'] as int,
      landlordId: map['landlordId'] as String,
      landlordName: map['landlordName'] as String,
      tenantIds: List<String>.from(map['tenantIds'] ?? []),
      inviteCode: map['inviteCode'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
      binRotaConfig: map['binRotaConfig'] as Map<String, dynamic>?,
      houseRules: map['houseRules'] as String?,
    );
  }
}
