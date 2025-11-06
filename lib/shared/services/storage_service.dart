import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import '../../core/errors/exceptions.dart';

class StorageService {
  final FirebaseStorage _storage;

  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  // Upload profile image
  Future<String> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('profile_images/$userId/$fileName');

      // Upload file
      final uploadTask = ref.putFile(imageFile);

      // Monitor progress (optional)
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        if (kDebugMode) {
          print('Upload progress: ${(progress * 100).toStringAsFixed(2)}%');
        }
      });

      // Wait for upload to complete
      final snapshot = await uploadTask;

      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } on FirebaseException catch (e) {
      throw StorageException.fromCode(e.code);
    } catch (e) {
      throw StorageException(e.toString());
    }
  }

  // Upload issue image
  Future<String> uploadIssueImage({
    required String propertyId,
    required String issueId,
    required File imageFile,
  }) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref =
          _storage.ref().child('issue_images/$propertyId/$issueId/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } on FirebaseException catch (e) {
      throw StorageException.fromCode(e.code);
    } catch (e) {
      throw StorageException(e.toString());
    }
  }

  // Upload task/bin completion image
  Future<String> uploadTaskImage({
    required String propertyId,
    required String taskId,
    required File imageFile,
  }) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref =
          _storage.ref().child('task_images/$propertyId/$taskId/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } on FirebaseException catch (e) {
      throw StorageException.fromCode(e.code);
    } catch (e) {
      throw StorageException(e.toString());
    }
  }

  // Upload bin completion image
  Future<String> uploadBinImage({
    required String propertyId,
    required String assignmentId,
    required File imageFile,
  }) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage
          .ref()
          .child('bin_images/$propertyId/$assignmentId/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } on FirebaseException catch (e) {
      throw StorageException.fromCode(e.code);
    } catch (e) {
      throw StorageException(e.toString());
    }
  }

  // Upload message image
  Future<String> uploadMessageImage({
    required String propertyId,
    required File imageFile,
  }) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('message_images/$propertyId/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } on FirebaseException catch (e) {
      throw StorageException.fromCode(e.code);
    } catch (e) {
      throw StorageException(e.toString());
    }
  }

  // Delete file by URL
  Future<void> deleteFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } on FirebaseException catch (e) {
      throw StorageException.fromCode(e.code);
    } catch (e) {
      throw StorageException(e.toString());
    }
  }

  // Delete all files in a directory
  Future<void> deleteDirectory(String path) async {
    try {
      final ref = _storage.ref().child(path);
      final listResult = await ref.listAll();

      // Delete all files
      for (final item in listResult.items) {
        await item.delete();
      }

      // Delete subdirectories recursively
      for (final prefix in listResult.prefixes) {
        await deleteDirectory(prefix.fullPath);
      }
    } on FirebaseException catch (e) {
      throw StorageException.fromCode(e.code);
    } catch (e) {
      throw StorageException(e.toString());
    }
  }
}
