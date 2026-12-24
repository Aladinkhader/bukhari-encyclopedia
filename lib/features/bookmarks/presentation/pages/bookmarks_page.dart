import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../providers/downloads_provider.dart';

class DownloadsPage extends ConsumerWidget {
  const DownloadsPage({super.key});

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes بايت';

    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} كيلوبايت';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} ميجابايت';
  }

  Future<void> _deleteFile(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف التنزيل'),
        content: Text('هل تريد حذف "$name" من التنزيلات؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'حذف',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(downloadsProvider.notifier).removeDownload(id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadsAsync = ref.watch(downloadsProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('التنزيلات'),
          actions: [
            IconButton(
              tooltip: 'تحديث',
              onPressed: () {
                ref.read(downloadsProvider.notifier).refreshDownloads();
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: downloadsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 50,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 12),
                const Text('تعذر تحميل قائمة التنزيلات'),
                TextButton(
                  onPressed: () {
                    ref
                        .read(downloadsProvider.notifier)
                        .refreshDownloads();
                  },
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
          data: (files) {
            if (files.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.cloud_download_outlined,
                          size: 65,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'لا توجد تنزيلات حتى الآن',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'ستظهر هنا الأحاديث والمحتويات التي تحفظها لاستخدامها دون إنترنت.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          height: 1.8,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final totalSize = files.fold<int>(
              0,
              (sum, file) => sum + file.size,
            );

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF073B87),
                        Color(0xFF087DB5),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.folder_special_outlined,
                        color: Colors.white,
                        size: 38,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'المحتوى المحفوظ',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${files.length} ملف • ${_formatSize(totalSize)}',
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'ملفاتي المحفوظة',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...files.map((file) {
                  final exists = File(file.path).existsSync();

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    color: Colors.white,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      leading: Icon(
                        exists
                            ? Icons.insert_drive_file_outlined
                            : Icons.warning_amber_rounded,
                        color: exists
                            ? AppColors.primary
                            : Colors.orange,
                        size: 30,
                      ),
                      title: Text(
                        file.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '${_formatSize(file.size)} • '
                        '${file.downloadedAt.toLocal().toString().split(".").first}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      trailing: IconButton(
                        tooltip: 'حذف',
                        onPressed: () => _deleteFile(
                          context,
                          ref,
                          file.id,
                          file.name,
                        ),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}
