
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class ReferenceDetailsSheet extends StatelessWidget {
  final String title;
  final String author;
  final String book;
  final String location;
  final String? url;

  const ReferenceDetailsSheet({
    super.key,
    required this.title,
    required this.author,
    required this.book,
    required this.location,
    this.url,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'مرجع المعلومة',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              _item('المصدر', title),
              _item('المؤلف', author),
              _item('الكتاب', book),
              _item('موضع المعلومة', location),
              if (url != null && url!.isNotEmpty)
                SelectableText(
                  url!,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: AppColors.primary),
                ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إغلاق'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }
}
