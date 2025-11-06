import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';
import '../../domain/entities/user_entity.dart';

class AuthRepository {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRepository({
    firebase_auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  // Get current user
  Stream<firebase_auth.User?> get authStateChanges =>
      _firebaseAuth.authStateChanges();

  firebase_auth.User? get currentUser => _firebaseAuth.currentUser;

  // Sign up with email and password
  Future<UserEntity> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
    String? phone,
  }) async {
    try {
      // Create Firebase Auth user
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw const AuthException('Failed to create user account');
      }

      // Update display name
      await credential.user!.updateDisplayName(name);

      // Create user document in Firestore
      final user = UserModel(
        id: credential.user!.uid,
        email: email,
        name: name,
        role: role,
        phone: phone,
        propertyIds: [],
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );

      await _firestore
          .collection('Users')
          .doc(credential.user!.uid)
          .set(user.toFirestore());

      // Send email verification
      await credential.user!.sendEmailVerification();

      return user;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException.fromCode(e.code);
    } catch (e) {
      throw AuthException(e.toString());
    }
  }

  // Sign in with email and password
  Future<UserEntity> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw const AuthException('Failed to sign in');
      }

      // Update last login time
      await _firestore.collection('Users').doc(credential.user!.uid).update({
        'lastLoginAt': Timestamp.now(),
      });

      // Fetch user data
      final userDoc =
          await _firestore.collection('Users').doc(credential.user!.uid).get();

      if (!userDoc.exists) {
        throw const NotFoundException('User data not found');
      }

      return UserModel.fromFirestore(userDoc);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException.fromCode(e.code);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(e.toString());
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw AuthException(e.toString());
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException.fromCode(e.code);
    } catch (e) {
      throw AuthException(e.toString());
    }
  }

  // Get user data from Firestore
  Future<UserEntity> getUserData(String userId) async {
    try {
      final doc = await _firestore.collection('Users').doc(userId).get();

      if (!doc.exists) {
        throw const NotFoundException('User not found');
      }

      return UserModel.fromFirestore(doc);
    } catch (e) {
      if (e is NotFoundException) rethrow;
      throw FirestoreException(e.toString());
    }
  }

  // Get user data stream
  Stream<UserEntity?> getUserDataStream(String userId) {
    return _firestore.collection('Users').doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String userId,
    String? name,
    String? phone,
    String? profileImageUrl,
  }) async {
    try {
      final updates = <String, dynamic>{};

      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;
      if (profileImageUrl != null) updates['profileImageUrl'] = profileImageUrl;

      if (updates.isEmpty) return;

      await _firestore.collection('Users').doc(userId).update(updates);

      // Update Firebase Auth display name if name changed
      if (name != null && currentUser != null) {
        await currentUser!.updateDisplayName(name);
      }
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }

  // Delete user account
  Future<void> deleteAccount() async {
    try {
      if (currentUser == null) {
        throw const AuthException('No user signed in');
      }

      final userId = currentUser!.uid;

      // Delete user document from Firestore
      await _firestore.collection('Users').doc(userId).delete();

      // Delete Firebase Auth user
      await currentUser!.delete();
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException.fromCode(e.code);
    } catch (e) {
      throw AuthException(e.toString());
    }
  }

  // Send email verification
  Future<void> sendEmailVerification() async {
    try {
      if (currentUser == null) {
        throw const AuthException('No user signed in');
      }

      await currentUser!.sendEmailVerification();
    } catch (e) {
      throw AuthException(e.toString());
    }
  }

  // Check if email is verified
  bool get isEmailVerified => currentUser?.emailVerified ?? false;

  // Reload user to get updated email verification status
  Future<void> reloadUser() async {
    try {
      await currentUser?.reload();
    } catch (e) {
      throw AuthException(e.toString());
    }
  }
}
