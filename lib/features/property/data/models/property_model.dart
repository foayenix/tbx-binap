import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/property_entity.dart';

class PropertyModel extends PropertyEntity {
  const PropertyModel({
    required super.id,
    required super.name,
    required super.address,
    required super.postcode,
    required super.bedrooms,
    required super.landlordId,
    required super.landlordName,
    super.tenantIds,
    required super.inviteCode,
    required super.createdAt,
    super.updatedAt,
    super.binRotaConfig,
    super.houseRules,
  });

  factory PropertyModel.fromEntity(PropertyEntity entity) {
    return PropertyModel(
      id: entity.id,
      name: entity.name,
      address: entity.address,
      postcode: entity.postcode,
      bedrooms: entity.bedrooms,
      landlordId: entity.landlordId,
      landlordName: entity.landlordName,
      tenantIds: entity.tenantIds,
      inviteCode: entity.inviteCode,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      binRotaConfig: entity.binRotaConfig,
      houseRules: entity.houseRules,
    );
  }

  factory PropertyModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PropertyModel(
      id: doc.id,
      name: data['name'] as String,
      address: data['address'] as String,
      postcode: data['postcode'] as String,
      bedrooms: data['bedrooms'] as int,
      landlordId: data['landlordId'] as String,
      landlordName: data['landlordName'] as String,
      tenantIds: List<String>.from(data['tenantIds'] ?? []),
      inviteCode: data['inviteCode'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      binRotaConfig: data['binRotaConfig'] as Map<String, dynamic>?,
      houseRules: data['houseRules'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'address': address,
      'postcode': postcode,
      'bedrooms': bedrooms,
      'landlordId': landlordId,
      'landlordName': landlordName,
      'tenantIds': tenantIds,
      'inviteCode': inviteCode,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'binRotaConfig': binRotaConfig,
      'houseRules': houseRules,
    };
  }

  @override
  PropertyModel copyWith({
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
    return PropertyModel(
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
}
