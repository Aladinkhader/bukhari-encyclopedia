
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const Color primaryColor = Color(0xFF073B87);
  static const Color backgroundColor = Color(0xFFF3F6FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'موسوعة البخاري',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'مرحباً بك في موسوعة البخاري',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'مرجع علمي متكامل لخدمة صحيح الإمام البخاري.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 24),
            _buildMenuCard(
              context,
              Icons.menu_book,
              'كتب صحيح البخاري',
              'الكتب والأبواب والأحاديث',
            ),
            _buildMenuCard(
              context,
              Icons.search,
              'البحث في الموسوعة',
              'ابحث عن حديث أو راوٍ أو كلمة',
            ),
            _buildMenuCard(
              context,
              Icons.people,
              'علم الرجال',
              'الرواة والجرح والتعديل',
            ),
            _buildMenuCard(
              context,
              Icons.library_books,
              'المراجع العلمية',
              'مصادر الموسوعة ومراجعها',
            ),
            _buildMenuCard(
              context,
              Icons.download,
              'المحتوى المحمّل',
              'قراءة الموسوعة دون إنترنت',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(
          Icons.circle,
          color: primaryColor,
          size: 0,
        ),
        title: Row(
          children: [
            Icon(icon, color: primaryColor),
            const SizedBox(width: 12),
            Expanded(child: Text(title)),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(subtitle),
        ),
      ),
    );
  }
}
