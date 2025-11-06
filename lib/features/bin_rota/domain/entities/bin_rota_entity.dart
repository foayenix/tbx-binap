class BinRotaEntity {
  final String id;
  final String propertyId;
  final List<String> participantIds; // User IDs in rotation order
  final int binDay; // Day of week (1=Monday, 7=Sunday)
  final DateTime startDate;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const BinRotaEntity({
    required this.id,
    required this.propertyId,
    required this.participantIds,
    required this.binDay,
    required this.startDate,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  int get participantCount => participantIds.length;

  // Get the participant for a specific week
  String getParticipantForWeek(int weekNumber) {
    if (participantIds.isEmpty) return '';
    final index = weekNumber % participantIds.length;
    return participantIds[index];
  }

  // Calculate which week number we're in since start
  int getCurrentWeekNumber() {
    final now = DateTime.now();
    final daysSinceStart = now.difference(startDate).inDays;
    return daysSinceStart ~/ 7;
  }

  // Get current week's assigned user
  String getCurrentAssignedUser() {
    return getParticipantForWeek(getCurrentWeekNumber());
  }

  BinRotaEntity copyWith({
    String? id,
    String? propertyId,
    List<String>? participantIds,
    int? binDay,
    DateTime? startDate,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BinRotaEntity(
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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'propertyId': propertyId,
      'participantIds': participantIds,
      'binDay': binDay,
      'startDate': startDate.toIso8601String(),
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory BinRotaEntity.fromMap(Map<String, dynamic> map) {
    return BinRotaEntity(
      id: map['id'] as String,
      propertyId: map['propertyId'] as String,
      participantIds: List<String>.from(map['participantIds'] ?? []),
      binDay: map['binDay'] as int,
      startDate: DateTime.parse(map['startDate'] as String),
      isActive: map['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
    );
  }
}
