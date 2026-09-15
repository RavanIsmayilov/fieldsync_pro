import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StorageInfo {
  const StorageInfo({required this.databaseBytes, required this.evidenceBytes});

  final int databaseBytes;
  final int evidenceBytes;

  int get totalBytes => databaseBytes + evidenceBytes;

  String get formattedTotal => _format(totalBytes);

  static String _format(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

final FutureProvider<StorageInfo> storageInfoProvider = FutureProvider<StorageInfo>((ref) async {
  final Directory documentsDirectory = await getApplicationDocumentsDirectory();

  final File databaseFile = File(p.join(documentsDirectory.path, 'fieldsync_pro.sqlite'));
  final int databaseBytes = await databaseFile.exists() ? await databaseFile.length() : 0;

  final Directory evidenceDirectory = Directory(p.join(documentsDirectory.path, 'evidence'));
  int evidenceBytes = 0;
  if (await evidenceDirectory.exists()) {
    await for (final entity in evidenceDirectory.list()) {
      if (entity is File) {
        evidenceBytes += await entity.length();
      }
    }
  }

  return StorageInfo(databaseBytes: databaseBytes, evidenceBytes: evidenceBytes);
});
