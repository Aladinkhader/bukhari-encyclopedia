
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../domain/models/downloaded_file.dart';

class DownloadedFilesRepository {
  static const String _fileName = 'downloaded_files.json';

  Future<File> get _storageFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  Future<List<DownloadedFile>> getAll() async {
    final file = await _storageFile;

    if (!await file.exists()) {
      return [];
    }

    try {
      final content = await file.readAsString();
      final decoded = jsonDecode(content) as List;

      return decoded
          .map(
            (item) => DownloadedFile.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> save(DownloadedFile downloadedFile) async {
    final files = await getAll();

    files.removeWhere((item) => item.id == downloadedFile.id);
    files.add(downloadedFile);

    final file = await _storageFile;

    await file.writeAsString(
      jsonEncode(files.map((item) => item.toJson()).toList()),
      flush: true,
    );
  }

  Future<void> delete(String id) async {
    final files = await getAll();
    final target = files.where((item) => item.id == id).firstOrNull;

    files.removeWhere((item) => item.id == id);

    final storage = await _storageFile;
    await storage.writeAsString(
      jsonEncode(files.map((item) => item.toJson()).toList()),
      flush: true,
    );

    if (target != null) {
      final downloaded = File(target.path);
      if (await downloaded.exists()) {
        await downloaded.delete();
      }
    }
  }
}
