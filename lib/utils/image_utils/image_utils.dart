import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class ImageUtils {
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
