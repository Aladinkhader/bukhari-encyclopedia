
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class DownloadProgressCard extends StatelessWidget {
  final String title;
  final double progress;
  final VoidCallback? onCancel;

  const DownloadProgressCard({
    super.key,
    required this.title,
    required this.progress,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: value,
              color: AppColors.primary,
              backgroundColor: Colors.grey.shade200,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${(value * 100).round()}%'),
                if (onCancel != null)
                  TextButton(
                    onPressed: onCancel,
                    child: const Text('إلغاء'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
