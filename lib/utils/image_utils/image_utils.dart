import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class ImageUtils {
  /// Opens a native crop UI and returns the cropped file, or null if cancelled
  static Future<File?> cropImage(File originalFile) async {
    try {
      final CroppedFile? cropped = await ImageCropper().cropImage(
        sourcePath: originalFile.path,
        compressFormat: ImageCompressFormat.jpg,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: Colors.black,
            toolbarWidgetColor: Colors.white,
            statusBarColor: Colors.black,
            // Keep UCrop toolbar clearly separated from status bar
            backgroundColor: Colors.black,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            // Keep aspect ratio presets visible at the bottom
            hideBottomControls: false,
            showCropGrid: true,
          ),
          IOSUiSettings(
            title: 'Crop Image',
            aspectRatioLockEnabled: false,
          ),
        ],
      );

      if (cropped == null) return null;
      return File(cropped.path);
    } catch (e) {
      throw Exception('Failed to crop image: $e');
    }
  }

  /// Compresses and converts the image to JPEG format
  static Future<File> compressAndConvertToJpeg(File originalFile, {int quality = 80}) async {
    try {
      final bytes = await originalFile.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) throw Exception('Unsupported image format');

      // Compress and encode as JPEG
      final compressedBytes = img.encodeJpg(image, quality: quality);

      // Get temp directory to store the converted file
      final tempDir = await getTemporaryDirectory();
      final targetPath = join(tempDir.path, '${DateTime.now().millisecondsSinceEpoch}.jpg');

      final compressedFile = File(targetPath)..writeAsBytesSync(compressedBytes);
      return compressedFile;
    } catch (e) {
      throw Exception("Failed to compress image: $e");
    }
  }
}
