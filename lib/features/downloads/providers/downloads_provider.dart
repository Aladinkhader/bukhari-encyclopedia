
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/downloaded_files_repository.dart';
import '../domain/models/downloaded_file.dart';

final downloadedFilesRepositoryProvider =
    Provider<DownloadedFilesRepository>((ref) {
  return DownloadedFilesRepository();
});

final downloadsProvider =
    AsyncNotifierProvider<DownloadsNotifier, List<DownloadedFile>>(
  DownloadsNotifier.new,
);

class DownloadsNotifier extends AsyncNotifier<List<DownloadedFile>> {
  @override
  Future<List<DownloadedFile>> build() async {
    return ref.read(downloadedFilesRepositoryProvider).getAll();
  }

  Future<void> refreshDownloads() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(downloadedFilesRepositoryProvider).getAll(),
    );
  }

  Future<void> addDownload(DownloadedFile file) async {
    await ref.read(downloadedFilesRepositoryProvider).save(file);
    await refreshDownloads();
  }

  Future<void> removeDownload(String id) async {
    await ref.read(downloadedFilesRepositoryProvider).delete(id);
    await refreshDownloads();
  }
}
