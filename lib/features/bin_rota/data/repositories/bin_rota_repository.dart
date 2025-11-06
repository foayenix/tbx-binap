import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/services/storage_service.dart';
import '../models/bin_rota_model.dart';
import '../models/bin_assignment_model.dart';
import '../../domain/entities/bin_rota_entity.dart';
import '../../domain/entities/bin_assignment_entity.dart';

class BinRotaRepository {
  final FirebaseFirestore _firestore;
  final StorageService _storageService;

  BinRotaRepository({
    FirebaseFirestore? firestore,
    StorageService? storageService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storageService = storageService ?? StorageService();

  // Create bin rota and generate initial assignments
  Future<BinRotaEntity> createBinRota({
    required String propertyId,
    required List<String> participantIds,
    required int binDay, // 1-7 (Monday-Sunday)
    required DateTime startDate,
  }) async {
    try {
      final rotaRef = _firestore
          .collection('Properties')
          .doc(propertyId)
          .collection('BinRota')
          .doc('current');

      final rota = BinRotaModel(
        id: 'current',
        propertyId: propertyId,
        participantIds: participantIds,
        binDay: binDay,
        startDate: startDate,
        isActive: true,
        createdAt: DateTime.now(),
      );

      await rotaRef.set(rota.toFirestore());

      // Generate assignments for the next 12 weeks
      await _generateAssignments(rota, weeksToGenerate: 12);

      return rota;
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }

  // Generate assignments for future weeks
  Future<void> _generateAssignments(
    BinRotaEntity rota, {
    int weeksToGenerate = 12,
  }) async {
    try {
      final batch = _firestore.batch();
      final assignmentsRef = _firestore
          .collection('Properties')
          .doc(rota.propertyId)
          .collection('BinAssignments');

      for (int week = 0; week < weeksToGenerate; week++) {
        final assignedUserId = rota.getParticipantForWeek(week);
        final assignedDate = _getDateForWeek(rota.startDate, rota.binDay, week);

        final assignment = BinAssignmentModel(
          id: assignedDate.millisecondsSinceEpoch.toString(),
          rotaId: rota.id,
          propertyId: rota.propertyId,
          assignedUserId: assignedUserId,
          assignedDate: assignedDate,
          isCompleted: false,
        );

        final docRef = assignmentsRef.doc(assignment.id);
        batch.set(docRef, assignment.toFirestore());
      }

      await batch.commit();
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }

  // Calculate the date for a specific week
  DateTime _getDateForWeek(DateTime startDate, int binDay, int weekNumber) {
    // Start from the first occurrence of binDay after or on startDate
    final daysUntilBinDay = (binDay - startDate.weekday + 7) % 7;
    final firstBinDate = startDate.add(Duration(days: daysUntilBinDay));

    // Add weeks
    return firstBinDate.add(Duration(days: weekNumber * 7));
  }

  // Get bin rota for a property
  Future<BinRotaEntity?> getBinRota(String propertyId) async {
    try {
      final doc = await _firestore
          .collection('Properties')
          .doc(propertyId)
          .collection('BinRota')
          .doc('current')
          .get();

      if (!doc.exists) return null;

      return BinRotaModel.fromFirestore(doc);
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }

  // Get bin rota stream
  Stream<BinRotaEntity?> getBinRotaStream(String propertyId) {
    return _firestore
        .collection('Properties')
        .doc(propertyId)
        .collection('BinRota')
        .doc('current')
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return BinRotaModel.fromFirestore(doc);
    });
  }

  // Get assignments for a property
  Stream<List<BinAssignmentEntity>> getAssignments(String propertyId) {
    return _firestore
        .collection('Properties')
        .doc(propertyId)
        .collection('BinAssignments')
        .orderBy('assignedDate')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BinAssignmentModel.fromFirestore(doc))
          .toList();
    });
  }

  // Get upcoming assignments (next 4 weeks)
  Stream<List<BinAssignmentEntity>> getUpcomingAssignments(String propertyId) {
    final now = DateTime.now();
    final fourWeeksLater = now.add(const Duration(days: 28));

    return _firestore
        .collection('Properties')
        .doc(propertyId)
        .collection('BinAssignments')
        .where('assignedDate', isGreaterThanOrEqualTo: Timestamp.fromDate(now))
        .where('assignedDate',
            isLessThanOrEqualTo: Timestamp.fromDate(fourWeeksLater))
        .orderBy('assignedDate')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BinAssignmentModel.fromFirestore(doc))
          .toList();
    });
  }

  // Get user's assignments
  Stream<List<BinAssignmentEntity>> getUserAssignments({
    required String propertyId,
    required String userId,
  }) {
    return _firestore
        .collection('Properties')
        .doc(propertyId)
        .collection('BinAssignments')
        .where('assignedUserId', isEqualTo: userId)
        .orderBy('assignedDate', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BinAssignmentModel.fromFirestore(doc))
          .toList();
    });
  }

  // Get next assignment for a user
  Future<BinAssignmentEntity?> getNextAssignment({
    required String propertyId,
    required String userId,
  }) async {
    try {
      final now = DateTime.now();

      final snapshot = await _firestore
          .collection('Properties')
          .doc(propertyId)
          .collection('BinAssignments')
          .where('assignedUserId', isEqualTo: userId)
          .where('assignedDate', isGreaterThanOrEqualTo: Timestamp.fromDate(now))
          .where('isCompleted', isEqualTo: false)
          .orderBy('assignedDate')
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;

      return BinAssignmentModel.fromFirestore(snapshot.docs.first);
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }

  // Mark assignment as complete
  Future<void> markComplete({
    required String propertyId,
    required String assignmentId,
    File? photoFile,
    String? notes,
  }) async {
    try {
      String? photoUrl;

      // Upload photo if provided
      if (photoFile != null) {
        photoUrl = await _storageService.uploadBinImage(
          propertyId: propertyId,
          assignmentId: assignmentId,
          imageFile: photoFile,
        );
      }

      // Update assignment
      await _firestore
          .collection('Properties')
          .doc(propertyId)
          .collection('BinAssignments')
          .doc(assignmentId)
          .update({
        'isCompleted': true,
        'completedAt': Timestamp.now(),
        if (photoUrl != null) 'completionPhotoUrl': photoUrl,
        if (notes != null) 'notes': notes,
      });
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }

  // Update bin rota
  Future<void> updateBinRota({
    required String propertyId,
    List<String>? participantIds,
    int? binDay,
    bool? isActive,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updatedAt': Timestamp.now(),
      };

      if (participantIds != null) updates['participantIds'] = participantIds;
      if (binDay != null) updates['binDay'] = binDay;
      if (isActive != null) updates['isActive'] = isActive;

      await _firestore
          .collection('Properties')
          .doc(propertyId)
          .collection('BinRota')
          .doc('current')
          .update(updates);

      // If participants changed, regenerate future assignments
      if (participantIds != null) {
        final rota = await getBinRota(propertyId);
        if (rota != null) {
          // Delete future uncompleted assignments
          final futureAssignments = await _firestore
              .collection('Properties')
              .doc(propertyId)
              .collection('BinAssignments')
              .where('assignedDate',
                  isGreaterThan: Timestamp.fromDate(DateTime.now()))
              .where('isCompleted', isEqualTo: false)
              .get();

          final batch = _firestore.batch();
          for (final doc in futureAssignments.docs) {
            batch.delete(doc.reference);
          }
          await batch.commit();

          // Generate new assignments
          await _generateAssignments(rota);
        }
      }
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }

  // Delete bin rota
  Future<void> deleteBinRota(String propertyId) async {
    try {
      final batch = _firestore.batch();

      // Delete rota
      batch.delete(
        _firestore
            .collection('Properties')
            .doc(propertyId)
            .collection('BinRota')
            .doc('current'),
      );

      // Delete all assignments
      final assignments = await _firestore
          .collection('Properties')
          .doc(propertyId)
          .collection('BinAssignments')
          .get();

      for (final doc in assignments.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }

  // Get completion stats
  Future<Map<String, int>> getCompletionStats({
    required String propertyId,
    required String userId,
  }) async {
    try {
      final assignments = await _firestore
          .collection('Properties')
          .doc(propertyId)
          .collection('BinAssignments')
          .where('assignedUserId', isEqualTo: userId)
          .get();

      int total = assignments.docs.length;
      int completed = 0;
      int overdue = 0;

      for (final doc in assignments.docs) {
        final assignment = BinAssignmentModel.fromFirestore(doc);
        if (assignment.isCompleted) {
          completed++;
        } else if (assignment.isOverdue) {
          overdue++;
        }
      }

      return {
        'total': total,
        'completed': completed,
        'overdue': overdue,
        'pending': total - completed - overdue,
      };
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }
}
