
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class DownloadService {
  final Dio _dio;

  DownloadService({Dio? dio}) : _dio = dio ?? Dio();

  Future<String> downloadFile({
    required String url,
    required String fileName,
    void Function(int received, int total)? onProgress,
  }) async {
    final directory = await getApplicationDocumentsDirectory();

    final contentDirectory = Directory(
      '${directory.path}/bukhari_content',
    );

    if (!await contentDirectory.exists()) {
      await contentDirectory.create(recursive: true);
    }

    final filePath = '${contentDirectory.path}/$fileName';

    await _dio.download(
      url,
      filePath,
      onReceiveProgress: onProgress,
    );

    return filePath;
  }

  Future<void> deleteFile(String filePath) async {
    final file = File(filePath);

    if (await file.exists()) {
      await file.delete();
    }
  }
}
