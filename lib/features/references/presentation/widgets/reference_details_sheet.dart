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
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'تفاصيل المرجع',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              _item('المصدر', title),
              _item('المؤلف أو الجهة', author),
              _item('الناشر أو نوع المصدر', book),
              _item('ملاحظات', location),
              if (url != null && url!.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'الرابط الإلكتروني',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                SelectableText(
                  url!,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: AppColors.primary,
                    height: 1.6,
                  ),
                ),
              ],
              const SizedBox(height: 18),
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
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              height: 1.7,
              color: Color(0xFF45515D),
            ),
          ),
        ],
      ),
    );
  }
}
