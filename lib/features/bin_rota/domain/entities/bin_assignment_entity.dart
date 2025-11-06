class BinAssignmentEntity {
  final String id;
  final String rotaId;
  final String propertyId;
  final String assignedUserId;
  final DateTime assignedDate; // The date they need to take out bins
  final bool isCompleted;
  final DateTime? completedAt;
  final String? completionPhotoUrl;
  final String? notes;

  const BinAssignmentEntity({
    required this.id,
    required this.rotaId,
    required this.propertyId,
    required this.assignedUserId,
    required this.assignedDate,
    this.isCompleted = false,
    this.completedAt,
    this.completionPhotoUrl,
    this.notes,
  });

  bool get isOverdue {
    if (isCompleted) return false;
    return DateTime.now().isAfter(
      assignedDate.add(const Duration(days: 1)),
    );
  }

  bool get isDueToday {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDate = DateTime(
      assignedDate.year,
      assignedDate.month,
      assignedDate.day,
    );
    return today == dueDate;
  }

  bool get isDueTomorrow {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day).add(
      const Duration(days: 1),
    );
    final dueDate = DateTime(
      assignedDate.year,
      assignedDate.month,
      assignedDate.day,
    );
    return tomorrow == dueDate;
  }

  BinAssignmentEntity copyWith({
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
    return BinAssignmentEntity(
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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'rotaId': rotaId,
      'propertyId': propertyId,
      'assignedUserId': assignedUserId,
      'assignedDate': assignedDate.toIso8601String(),
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'completionPhotoUrl': completionPhotoUrl,
      'notes': notes,
    };
  }

  factory BinAssignmentEntity.fromMap(Map<String, dynamic> map) {
    return BinAssignmentEntity(
      id: map['id'] as String,
      rotaId: map['rotaId'] as String,
      propertyId: map['propertyId'] as String,
      assignedUserId: map['assignedUserId'] as String,
      assignedDate: DateTime.parse(map['assignedDate'] as String),
      isCompleted: map['isCompleted'] as bool? ?? false,
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'] as String)
          : null,
      completionPhotoUrl: map['completionPhotoUrl'] as String?,
      notes: map['notes'] as String?,
    );
  }
}
