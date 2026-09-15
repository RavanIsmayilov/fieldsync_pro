import 'dart:io';

import 'package:fieldsync_pro/core/utilities/id_generator.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class EvidenceFileService {
  const EvidenceFileService();

  static const int maxFileSizeBytes = 15 * 1024 * 1024;
  static const Set<String> allowedExtensions = {'.jpg', '.jpeg', '.png', '.heic', '.pdf', '.doc', '.docx'};

  Future<Directory> _evidenceDirectory() async {
    final Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final Directory evidenceDirectory = Directory(p.join(documentsDirectory.path, 'evidence'));
    if (!await evidenceDirectory.exists()) {
      await evidenceDirectory.create(recursive: true);
    }
    return evidenceDirectory;
  }

  bool isValidExtension(String path) => allowedExtensions.contains(p.extension(path).toLowerCase());

  Future<String?> persistImage(String sourcePath) async {
    final Directory directory = await _evidenceDirectory();
    final String destinationPath = p.join(directory.path, '${IdGenerator.generate()}.jpg');

    final XFile? compressed = await FlutterImageCompress.compressAndGetFile(
      sourcePath,
      destinationPath,
      quality: 82,
      minWidth: 1600,
      minHeight: 1600,
    );

    if (compressed != null) {
      return compressed.path;
    }

    final File original = File(sourcePath);
    final File copy = await original.copy(destinationPath);
    return copy.path;
  }

  Future<String> persistFile(String sourcePath) async {
    final Directory directory = await _evidenceDirectory();
    final String destinationPath = p.join(directory.path, '${IdGenerator.generate()}${p.extension(sourcePath)}');
    final File copy = await File(sourcePath).copy(destinationPath);
    return copy.path;
  }

  Future<int> fileSize(String path) async {
    final File file = File(path);
    if (!await file.exists()) {
      return 0;
    }
    return file.length();
  }

  Future<void> deleteFile(String path) async {
    final File file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
