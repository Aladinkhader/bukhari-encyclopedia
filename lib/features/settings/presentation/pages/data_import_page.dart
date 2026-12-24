import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../hadith/data/services/encyclopedia_data_importer.dart';

class DataImportPage extends StatefulWidget {
  const DataImportPage({super.key});

  @override
  State<DataImportPage> createState() => _DataImportPageState();
}

class _DataImportPageState extends State<DataImportPage> {
  bool _loading = false;
  String? _message;
  Map<String, int>? _results;

  Future<void> _importData() async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _message = null;
      _results = null;
    });

    try {
      final results =
          await EncyclopediaDataImporter().importAll();

      if (!mounted) return;

      final scienceCount = results['science_contents'] ?? 0;

      setState(() {
        _results = results;
        _message = scienceCount > 0
            ? 'تم استيراد الأحاديث والمواد العلمية الموجودة.'
            : 'تم استيراد بيانات الأحاديث، لكن لم تُضف '
                'مواد العلوم والشروح بعد.';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _message = 'تعذر إكمال الاستيراد:\n$error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scienceCount = _results?['science_contents'] ?? 0;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('استيراد بيانات الموسوعة'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Icon(
              Icons.cloud_download_outlined,
              size: 64,
              color: AppColors.primary,
            ),
            const SizedBox(height: 18),
            const Text(
              'استيراد بيانات صحيح البخاري',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'يتم جلب الأحاديث والكتب من مصدر البيانات '
              'وحفظها في قاعدة البيانات المحلية على الجهاز. '
              'يتطلب ذلك اتصالاً بالإنترنت.',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.9),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loading ? null : _importData,
              icon: _loading
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.download),
              label: Text(
                _loading
                    ? 'جارٍ استيراد البيانات...'
                    : 'بدء الاستيراد',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            if (_message != null) ...[
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.06,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  _message!,
                  style: const TextStyle(height: 1.8),
                ),
              ),
            ],
            if (_results != null) ...[
              const SizedBox(height: 16),
              for (final entry in _results!.entries)
                ListTile(
                  dense: true,
                  title: Text(_label(entry.key)),
                  trailing: Text(
                    entry.value.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              if (scienceCount == 0)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'تنبيه: ملف المواد العلمية لا يحتوي حالياً '
                    'على شروح أو فوائد مدخلة.',
                    style: TextStyle(
                      color: Colors.deepOrange,
                      height: 1.7,
                    ),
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
      'chapters': 'الكتب والأقسام',
      'hadiths': 'الأحاديث',
      'narrator_source_records': 'سجلات مصادر الرواة',
      'sanad_candidates': 'الأسماء المرشحة للمراجعة',
      'science_contents': 'المواد العلمية',
    };

    return labels[key] ?? key;
  }
}
