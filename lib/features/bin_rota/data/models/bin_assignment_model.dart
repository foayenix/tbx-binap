import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/bin_assignment_entity.dart';

class BinAssignmentModel extends BinAssignmentEntity {
  const BinAssignmentModel({
    required super.id,
    required super.rotaId,
    required super.propertyId,
    required super.assignedUserId,
    required super.assignedDate,
    super.isCompleted,
    super.completedAt,
    super.completionPhotoUrl,
    super.notes,
  });

  factory BinAssignmentModel.fromEntity(BinAssignmentEntity entity) {
    return BinAssignmentModel(
      id: entity.id,
      rotaId: entity.rotaId,
      propertyId: entity.propertyId,
      assignedUserId: entity.assignedUserId,
      assignedDate: entity.assignedDate,
      isCompleted: entity.isCompleted,
      completedAt: entity.completedAt,
      completionPhotoUrl: entity.completionPhotoUrl,
      notes: entity.notes,
    );
  }

  factory BinAssignmentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BinAssignmentModel(
      id: doc.id,
      rotaId: data['rotaId'] as String,
      propertyId: data['propertyId'] as String,
      assignedUserId: data['assignedUserId'] as String,
      assignedDate: (data['assignedDate'] as Timestamp).toDate(),
      isCompleted: data['isCompleted'] as bool? ?? false,
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      completionPhotoUrl: data['completionPhotoUrl'] as String?,
      notes: data['notes'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'rotaId': rotaId,
      'propertyId': propertyId,
      'assignedUserId': assignedUserId,
      'assignedDate': Timestamp.fromDate(assignedDate),
      'isCompleted': isCompleted,
      'completedAt':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'completionPhotoUrl': completionPhotoUrl,
      'notes': notes,
    };
  }

  @override
  BinAssignmentModel copyWith({
    String? id,
    String? rotaId,
    String? propertyId,
    String? assignedUserId,
    DateTime? assignedDate,
    bool? isCompleted,
    DateTime? completedAt,
    String? completionPhotoUrl,
    String? notes,
  }) {
    return BinAssignmentModel(
      id: id ?? this.id,
      rotaId: rotaId ?? this.rotaId,
      propertyId: propertyId ?? this.propertyId,
      assignedUserId: assignedUserId ?? this.assignedUserId,
      assignedDate: assignedDate ?? this.assignedDate,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      completionPhotoUrl: completionPhotoUrl ?? this.completionPhotoUrl,
      notes: notes ?? this.notes,
    );
  }
}
