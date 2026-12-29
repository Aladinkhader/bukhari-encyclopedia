import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../core/services/download_service.dart';

class DownloadManager {
  final DownloadService _downloadService;

  DownloadManager(this._downloadService);

  Future<String> downloadFile({
    required String url,
    required String fileName,
    required Function(int, int) onProgress,
  }) async {
    if (fileName.trim().isEmpty ||
        fileName.contains('/') ||
        fileName.contains(r'\') ||
        fileName.contains('..')) {
      throw ArgumentError('اسم الملف غير صالح');
    }

    final directory = await getApplicationDocumentsDirectory();

    final downloadsDirectory = Directory(
      '${directory.path}/encyclopedia_downloads',
    );

    if (!await downloadsDirectory.exists()) {
      await downloadsDirectory.create(recursive: true);
    }

    final path = '${downloadsDirectory.path}/$fileName';

    await _downloadService.downloadFile(
      url: url,
      fileName: fileName,
      onProgress: onProgress,
    );

    return path;
  }
}
