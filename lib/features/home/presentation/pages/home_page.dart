
import 'package:flutter/material.dart';

import '../../../books/presentation/pages/books_page.dart';
import '../../../search/presentation/pages/search_page.dart';
import '../../../downloads/presentation/pages/downloads_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const Color primaryColor = Color(0xFF073B87);
  static const Color backgroundColor = Color(0xFFF3F6FA);

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void _showComingSoon(BuildContext context, String section) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'قسم $section قيد التجهيز وسيتم تفعيله.',
          textDirection: TextDirection.rtl,
        ),
      ),
    );
  }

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
              () => _openPage(context, const BooksPage()),
            ),

            _buildMenuCard(
              context,
              Icons.search,
              'البحث في الموسوعة',
              'ابحث عن حديث أو راوٍ أو كلمة',
              () => _openPage(context, const SearchPage()),
            ),

            _buildMenuCard(
              context,
              Icons.people,
              'علم الرجال',
              'الرواة والجرح والتعديل',
              () => _showComingSoon(context, 'علم الرجال'),
            ),

            _buildMenuCard(
              context,
              Icons.library_books,
              'المراجع العلمية',
              'مصادر الموسوعة ومراجعها',
              () => _showComingSoon(context, 'المراجع العلمية'),
            ),

            _buildMenuCard(
              context,
              Icons.download,
              'المحتوى المحمّل',
              'قراءة الموسوعة دون إنترنت',
              () => _openPage(context, const DownloadsPage()),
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
    VoidCallback onTap,
  ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 8,
        ),
        leading: Icon(
          icon,
          color: primaryColor,
          size: 30,
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 18),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(subtitle),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 17,
          color: primaryColor,
        ),
      ),
    );
  }
}
