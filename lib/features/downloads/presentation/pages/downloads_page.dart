
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../hadith/data/services/encyclopedia_data_importer.dart';
import '../../providers/downloads_provider.dart';

class DownloadsPage extends ConsumerStatefulWidget {
  const DownloadsPage({super.key});

  @override
  ConsumerState<DownloadsPage> createState() =>
      _DownloadsPageState();
}

class _DownloadsPageState extends ConsumerState<DownloadsPage> {
  bool _downloading = false;
  String? _offlineMessage;
  Map<String, int>? _offlineResults;
  int _commentaryCompleted = 0;
  int _commentaryTotal = 0;
  int _commentaryImported = 0;

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes بايت';

    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} كيلوبايت';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} ميجابايت';
  }

  Future<void> _downloadOfflineContent() async {
    if (_downloading) return;

    setState(() {
      _downloading = true;
      _offlineMessage = null;
      _offlineResults = null;
      _commentaryCompleted = 0;
      _commentaryTotal = 0;
      _commentaryImported = 0;
    });

    try {
      final results = await EncyclopediaDataImporter().importAll(
        onCommentaryProgress: (completed, total, imported) {
          if (!mounted) return;

          setState(() {
            _commentaryCompleted = completed;
            _commentaryTotal = total;
            _commentaryImported = imported;
          });
        },
      );

      if (!mounted) return;

      setState(() {
        _offlineResults = results;
        _offlineMessage =
            'تم حفظ البيانات المتاحة في قاعدة البيانات المحلية. '
            'يمكن تصفحها دون إنترنت بعد اكتمال التنزيل. '
            'يمكن إعادة الضغط لاحقاً لاستكمال أي محتوى لم يُحفظ.';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _offlineMessage =
            'تعذر إكمال التنزيل. تحقق من اتصال الإنترنت وحاول مجدداً.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _downloading = false;
        });
      }
    }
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

  Widget _buildOfflineDownloadCard() {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.cloud_download_outlined,
                  color: AppColors.primary,
                  size: 30,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'تنزيل بيانات الموسوعة',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            const Text(
              'احفظ الأحاديث والكتب والأبواب المتاحة على جهازك '
              'والشروح المعتمدة: فتح الباري وعمدة القاري، '
              'لتصفح الموسوعة دون اتصال بالإنترنت بعد اكتمال التنزيل. '
              'التنزيل قابل للاستئناف، ولا يعيد حفظ الشروح الموجودة مسبقاً.',
              style: TextStyle(height: 1.8),
            ),
            if (_downloading && _commentaryTotal > 0) ...[
              const SizedBox(height: 14),
              Text(
                'تنزيل الشروح: $_commentaryCompleted من '
                '$_commentaryTotal حديثًا — تم حفظ '
                '$_commentaryImported مادة',
                style: const TextStyle(height: 1.7),
              ),
              const SizedBox(height: 7),
              LinearProgressIndicator(
                value: _commentaryCompleted / _commentaryTotal,
                minHeight: 7,
                borderRadius: BorderRadius.circular(8),
                color: AppColors.primary,
              ),
            ],
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed:
                  _downloading ? null : _downloadOfflineContent,
              icon: _downloading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.download),
              label: Text(
                _downloading
                    ? 'جارٍ تنزيل البيانات...'
                    : 'تنزيل وحفظ البيانات',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            if (_offlineMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _offlineMessage!,
                style: const TextStyle(height: 1.7),
              ),
            ],
            if (_offlineResults != null) ...[
              const Divider(height: 24),
              for (final entry in _offlineResults!.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(_label(entry.key))),
                      Text(
                        entry.value.toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _label(String key) {
    const labels = {
      'books': 'الكتب',
      'chapters': 'الأقسام',
      'hadiths': 'الأحاديث',
      'narrator_source_records': 'سجلات مصادر الرواة',
      'sanad_candidates': 'الأسماء المرشحة للمراجعة',
      'chapter_headings': 'تراجم الأبواب',
      'heading_hadith_links': 'روابط الأبواب بالأحاديث',
      'heading_skipped_records': 'السجلات التي تم تجاوزها',
      'science_contents': 'المواد العلمية',
      'commentary_hadiths_checked': 'الأحاديث التي فُحصت للشروح',
      'commentary_contents_imported': 'مواد الشرح المحفوظة',
      'commentary_hadiths_skipped': 'أحاديث الشرح المكتملة أو غير المطابقة',
      'commentary_hadiths_failed': 'أحاديث تعذر تنزيل شرحها',
      'fiqh_contents_imported': 'الفوائد الفقهية المحفوظة',
      'narrator_contents_imported': 'مواد علم الرجال والأسانيد المحفوظة',
      'language_contents_imported': 'مواد اللغة وغريب الحديث المحفوظة',
    };

    return labels[key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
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
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _buildOfflineDownloadCard(),
            ),
            Expanded(
              child: downloadsAsync.when(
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
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Text(
                          'لا توجد ملفات إضافية محفوظة.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            height: 1.8,
                            color: Colors.black54,
                          ),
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
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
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
                                    '${files.length} ملف • '
                                    '${_formatSize(totalSize)}',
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
                            contentPadding:
                                const EdgeInsets.symmetric(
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
          ],
        ),
      ),
    );
  }
}
