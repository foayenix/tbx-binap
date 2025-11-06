import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../config/app_config.dart';

class ImageHelpers {
  static final ImagePicker _picker = ImagePicker();

  // Pick image from gallery
  static Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image == null) return null;

      final file = File(image.path);

      // Check file size
      final fileSize = await file.length();
      if (fileSize > AppConfig.maxImageSizeBytes) {
        throw Exception(
          'Image size exceeds ${AppConfig.maxImageSizeBytes ~/ (1024 * 1024)}MB limit',
        );
      }

      return file;
    } catch (e) {
      if (kDebugMode) {
        print('Error picking image from gallery: $e');
      }
      rethrow;
    }
  }

  // Pick image from camera
  static Future<File?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image == null) return null;

      final file = File(image.path);

      // Check file size
      final fileSize = await file.length();
      if (fileSize > AppConfig.maxImageSizeBytes) {
        throw Exception(
          'Image size exceeds ${AppConfig.maxImageSizeBytes ~/ (1024 * 1024)}MB limit',
        );
      }

      return file;
    } catch (e) {
      if (kDebugMode) {
        print('Error picking image from camera: $e');
      }
      rethrow;
    }
  }

  // Pick multiple images
  static Future<List<File>> pickMultipleImages({int maxImages = 5}) async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (images.isEmpty) return [];

      // Limit number of images
      final selectedImages = images.take(maxImages).toList();

      // Convert to File objects and validate size
      final List<File> files = [];
      for (final image in selectedImages) {
        final file = File(image.path);
        final fileSize = await file.length();

        if (fileSize <= AppConfig.maxImageSizeBytes) {
          files.add(file);
        } else {
          if (kDebugMode) {
            print('Skipping image ${image.name} - exceeds size limit');
          }
        }
      }

      return files;
    } catch (e) {
      if (kDebugMode) {
        print('Error picking multiple images: $e');
      }
      rethrow;
    }
  }

  // Get file size in readable format
  static String getReadableFileSize(int bytes) {
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = 0;
    double size = bytes.toDouble();

    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }

    return '${size.toStringAsFixed(2)} ${suffixes[i]}';
  }

  // Validate image file
  static bool isValidImage(File file) {
    final validExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp'];
    final fileName = file.path.toLowerCase();
    return validExtensions.any((ext) => fileName.endsWith(ext));
  }

  // Get image dimensions (requires image package)
  // Note: Uncomment and add image package dependency if needed
  /*
  static Future<Size?> getImageDimensions(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return null;
      return Size(image.width.toDouble(), image.height.toDouble());
    } catch (e) {
      if (kDebugMode) {
        print('Error getting image dimensions: $e');
      }
      return null;
    }
  }
  */

  // Compress image (basic implementation using image_picker quality)
  // For more advanced compression, consider using flutter_image_compress package
  static Future<File?> compressImage(File file, {int quality = 85}) async {
    try {
      // This is a placeholder - image_picker already compresses during selection
      // For additional compression, use flutter_image_compress package
      return file;
    } catch (e) {
      if (kDebugMode) {
        print('Error compressing image: $e');
      }
      return null;
    }
  }
}
