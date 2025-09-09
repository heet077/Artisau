import 'package:image/image.dart' as img;
import 'dart:io';

Future<File> convertToJpeg(File file) async {
  final image = img.decodeImage(await file.readAsBytes());
  final jpeg = img.encodeJpg(image!);

  final converted = File('${file.parent.path}/converted.jpg');
  return await converted.writeAsBytes(jpeg);
}
