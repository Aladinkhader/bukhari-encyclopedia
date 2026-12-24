import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../hadith/presentation/pages/sanad_candidates_review_page.dart';
import '../../../references/presentation/pages/references_page.dart';
import 'data_import_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _showInfo(
    BuildContext context,
    String title,
    String message,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          title,
          textAlign: TextAlign.right,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          message,
          textAlign: TextAlign.right,
          style: const TextStyle(height: 1.8),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('الإعدادات'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF073B87),
                    Color(0xFF087DB5),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.menu_book_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'موسوعة صحيح البخاري',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'رفيقك في قراءة صحيح الإمام البخاري',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionTitle('عام'),
            _settingTile(
              icon: Icons.info_outline,
              title: 'عن الموسوعة',
              subtitle: 'التعريف بالتطبيق وأهدافه',
              onTap: () => _showInfo(
                context,
                'عن الموسوعة',
                'موسوعة علمية متخصصة في صحيح الإمام البخاري، تهدف إلى تيسير قراءة الأحاديث وفهمها والانتفاع بعلومها.',
              ),
            ),
            _settingTile(
              icon: Icons.palette_outlined,
              title: 'المظهر والألوان',
              subtitle: 'هوية الموسوعة البصرية',
              onTap: () => _showInfo(
                context,
                'المظهر والألوان',
                'تعتمد الموسوعة اللون الأزرق الملكي والأزرق السماوي والأبيض، مع لمسات ذهبية هادئة.',
              ),
            ),
            const SizedBox(height: 18),
            _sectionTitle('المحتوى'),
            _settingTile(
              icon: Icons.cloud_download_outlined,
              title: 'استيراد بيانات الموسوعة',
              subtitle: 'جلب الأحاديث وحفظها محلياً',
              onTap: () => _openPage(
                context,
                const DataImportPage(),
              ),
            ),
            _settingTile(
              icon: Icons.download_outlined,
              title: 'إدارة التنزيلات',
              subtitle: 'المحتوى المحفوظ دون إنترنت',
              onTap: () => _showInfo(
                context,
                'إدارة التنزيلات',
                'يمكنك متابعة المحتوى المحفوظ من قسم التنزيلات.',
              ),
            ),
            _settingTile(
              icon: Icons.storage_outlined,
              title: 'مساحة التخزين',
              subtitle: 'إدارة البيانات المحلية',
              onTap: () => _showInfo(
                context,
                'مساحة التخزين',
                'ستتوفر تفاصيل مساحة التخزين وإدارتها لاحقاً.',
              ),
            ),
            _settingTile(
              icon: Icons.library_books_outlined,
              title: 'المصادر والمراجع',
              subtitle: 'عرض المراجع العلمية المسجلة',
              onTap: () => _openPage(
                context,
                const ReferencesPage(),
              ),
            ),
            _settingTile(
              icon: Icons.fact_check_outlined,
              title: 'مراجعة مرشحي الرواة',
              subtitle: 'مراجعة الأسماء المستخرجة من الأسانيد',
              onTap: () => _openPage(
                context,
                const SanadCandidatesReviewPage(),
              ),
            ),
            const SizedBox(height: 18),
            _sectionTitle('حول التطبيق'),
            _settingTile(
              icon: Icons.verified_outlined,
              title: 'إصدار التطبيق',
              subtitle: 'الإصدار 1.0.0',
              onTap: () => _showInfo(
                context,
                'إصدار التطبيق',
                'موسوعة صحيح البخاري\nالإصدار 1.0.0',
              ),
            ),
            const SizedBox(height: 28),
            const Center(
              child: Text(
                'نسأل الله الإخلاص والقبول والنفع',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      color: Colors.white,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 5,
        ),
        leading: Icon(
          icon,
          color: AppColors.primary,
          size: 25,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const Icon(
          Icons.arrow_back_ios_new,
          size: 15,
          color: Colors.black45,
        ),
      ),
    );
  }
}
