
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('عن الموسوعة'),
            subtitle: Text('موسوعة صحيح الإمام البخاري'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('مظهر التطبيق'),
            subtitle: const Text('الألوان والخطوط'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('إدارة التنزيلات'),
            subtitle: const Text('المحتوى المحفوظ دون إنترنت'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.storage_outlined),
            title: const Text('مساحة التخزين'),
            subtitle: const Text('إدارة الملفات المحلية'),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: Icon(
              Icons.menu_book_outlined,
              color: AppColors.primary,
            ),
            title: const Text('مصادر الموسوعة'),
            subtitle: const Text('المراجع العلمية المعتمدة'),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
