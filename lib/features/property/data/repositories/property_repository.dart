import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/property_model.dart';
import '../../domain/entities/property_entity.dart';

class PropertyRepository {
  final FirebaseFirestore _firestore;
  final Uuid _uuid;

  PropertyRepository({
    FirebaseFirestore? firestore,
    Uuid? uuid,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _uuid = uuid ?? const Uuid();

  // Generate unique 6-character invite code
  String _generateInviteCode() {
    final uuid = _uuid.v4();
    // Take first 6 characters and make uppercase
    return uuid.substring(0, 6).toUpperCase();
  }

  // Check if invite code is unique
  Future<bool> _isInviteCodeUnique(String code) async {
    final result = await _firestore
        .collection('Properties')
        .where('inviteCode', isEqualTo: code)
        .limit(1)
        .get();

    return result.docs.isEmpty;
  }

  // Generate unique invite code
  Future<String> _getUniqueInviteCode() async {
    String code;
    bool isUnique = false;
    int attempts = 0;
    const maxAttempts = 10;

    do {
      code = _generateInviteCode();
      isUnique = await _isInviteCodeUnique(code);
      attempts++;

      if (attempts >= maxAttempts) {
        throw const ServerException('Failed to generate unique invite code');
      }
    } while (!isUnique);

    return code;
  }

  // Create property
  Future<PropertyEntity> createProperty({
    required String name,
    required String address,
    required String postcode,
    required int bedrooms,
    required String landlordId,
    required String landlordName,
    String? houseRules,
  }) async {
    try {
      final inviteCode = await _getUniqueInviteCode();
      final docRef = _firestore.collection('Properties').doc();

      final property = PropertyModel(
        id: docRef.id,
        name: name,
        address: address,
        postcode: postcode,
        bedrooms: bedrooms,
        landlordId: landlordId,
        landlordName: landlordName,
        tenantIds: [],
        inviteCode: inviteCode,
        createdAt: DateTime.now(),
        houseRules: houseRules,
      );

      await docRef.set(property.toFirestore());

      // Update user's propertyIds
      await _firestore.collection('Users').doc(landlordId).update({
        'propertyIds': FieldValue.arrayUnion([docRef.id]),
      });

      return property;
    } catch (e) {
      if (e is AppException) rethrow;
      throw FirestoreException(e.toString());
    }
  }

  // Join property with invite code
  Future<PropertyEntity> joinProperty({
    required String inviteCode,
    required String userId,
  }) async {
    try {
      // Find property by invite code
      final querySnapshot = await _firestore
          .collection('Properties')
          .where('inviteCode', isEqualTo: inviteCode.toUpperCase())
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw const NotFoundException('Invalid invite code');
      }

      final propertyDoc = querySnapshot.docs.first;
      final property = PropertyModel.fromFirestore(propertyDoc);

      // Check if property is full
      if (property.isFull) {
        throw const ConflictException('Property is full');
      }

      // Check if user is already a member
      if (property.tenantIds.contains(userId)) {
        throw const ConflictException('You are already a member of this property');
      }

      // Add tenant to property
      await propertyDoc.reference.update({
        'tenantIds': FieldValue.arrayUnion([userId]),
        'updatedAt': Timestamp.now(),
      });

      // Update user's propertyIds
      await _firestore.collection('Users').doc(userId).update({
        'propertyIds': FieldValue.arrayUnion([property.id]),
      });

      // Get updated property
      final updatedDoc = await propertyDoc.reference.get();
      return PropertyModel.fromFirestore(updatedDoc);
    } catch (e) {
      if (e is AppException) rethrow;
      throw FirestoreException(e.toString());
    }
  }

  // Get property by ID
  Future<PropertyEntity> getProperty(String propertyId) async {
    try {
      final doc = await _firestore.collection('Properties').doc(propertyId).get();

      if (!doc.exists) {
        throw const NotFoundException('Property not found');
      }

      return PropertyModel.fromFirestore(doc);
    } catch (e) {
      if (e is AppException) rethrow;
      throw FirestoreException(e.toString());
    }
  }

  // Get property stream
  Stream<PropertyEntity> getPropertyStream(String propertyId) {
    return _firestore
        .collection('Properties')
        .doc(propertyId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) {
        throw const NotFoundException('Property not found');
      }
      return PropertyModel.fromFirestore(doc);
    });
  }

  // Get user's properties
  Stream<List<PropertyEntity>> getUserProperties(String userId) {
    return _firestore
        .collection('Properties')
        .where('landlordId', isEqualTo: userId)
        .snapshots()
        .asyncMap((snapshot) async {
      final properties = snapshot.docs
          .map((doc) => PropertyModel.fromFirestore(doc))
          .toList();

      // Also get properties where user is a tenant
      final tenantProperties = await _firestore
          .collection('Properties')
          .where('tenantIds', arrayContains: userId)
          .get();

      properties.addAll(
        tenantProperties.docs
            .map((doc) => PropertyModel.fromFirestore(doc))
            .toList(),
      );

      return properties;
    });
  }

  // Update property
  Future<void> updateProperty({
    required String propertyId,
    String? name,
    String? address,
    String? postcode,
    int? bedrooms,
    String? houseRules,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updatedAt': Timestamp.now(),
      };

      if (name != null) updates['name'] = name;
      if (address != null) updates['address'] = address;
      if (postcode != null) updates['postcode'] = postcode;
      if (bedrooms != null) updates['bedrooms'] = bedrooms;
      if (houseRules != null) updates['houseRules'] = houseRules;

      await _firestore.collection('Properties').doc(propertyId).update(updates);
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }

  // Remove tenant from property
  Future<void> removeTenant({
    required String propertyId,
    required String tenantId,
  }) async {
    try {
      // Remove tenant from property
      await _firestore.collection('Properties').doc(propertyId).update({
        'tenantIds': FieldValue.arrayRemove([tenantId]),
        'updatedAt': Timestamp.now(),
      });

      // Remove property from user's propertyIds
      await _firestore.collection('Users').doc(tenantId).update({
        'propertyIds': FieldValue.arrayRemove([propertyId]),
      });
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }

  // Delete property (landlord only)
  Future<void> deleteProperty(String propertyId) async {
    try {
      final property = await getProperty(propertyId);

      // Remove property from all users' propertyIds
      final batch = _firestore.batch();

      // Remove from landlord
      batch.update(
        _firestore.collection('Users').doc(property.landlordId),
        {
          'propertyIds': FieldValue.arrayRemove([propertyId]),
        },
      );

      // Remove from all tenants
      for (final tenantId in property.tenantIds) {
        batch.update(
          _firestore.collection('Users').doc(tenantId),
          {
            'propertyIds': FieldValue.arrayRemove([propertyId]),
          },
        );
      }

      // Delete the property
      batch.delete(_firestore.collection('Properties').doc(propertyId));

      await batch.commit();
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }

  // Regenerate invite code
  Future<String> regenerateInviteCode(String propertyId) async {
    try {
      final newCode = await _getUniqueInviteCode();

      await _firestore.collection('Properties').doc(propertyId).update({
        'inviteCode': newCode,
        'updatedAt': Timestamp.now(),
      });

      return newCode;
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }
}
