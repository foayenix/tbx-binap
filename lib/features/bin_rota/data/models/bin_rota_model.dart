import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/bin_rota_entity.dart';

class BinRotaModel extends BinRotaEntity {
  const BinRotaModel({
    required super.id,
    required super.propertyId,
    required super.participantIds,
    required super.binDay,
    required super.startDate,
    super.isActive,
    required super.createdAt,
    super.updatedAt,
  });

  factory BinRotaModel.fromEntity(BinRotaEntity entity) {
    return BinRotaModel(
      id: entity.id,
      propertyId: entity.propertyId,
      participantIds: entity.participantIds,
      binDay: entity.binDay,
      startDate: entity.startDate,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory BinRotaModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BinRotaModel(
      id: doc.id,
      propertyId: data['propertyId'] as String,
      participantIds: List<String>.from(data['participantIds'] ?? []),
      binDay: data['binDay'] as int,
      startDate: (data['startDate'] as Timestamp).toDate(),
      isActive: data['isActive'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'propertyId': propertyId,
      'participantIds': participantIds,
      'binDay': binDay,
      'startDate': Timestamp.fromDate(startDate),
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  @override
  BinRotaModel copyWith({
    String? id,
    String? propertyId,
    List<String>? participantIds,
    int? binDay,
    DateTime? startDate,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BinRotaModel(
      id: id ?? this.id,
      propertyId: propertyId ?? this.propertyId,
      participantIds: participantIds ?? this.participantIds,
      binDay: binDay ?? this.binDay,
      startDate: startDate ?? this.startDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
