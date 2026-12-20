
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../books/domain/models/chapter.dart';
import '../../domain/models/hadith.dart';

class ChapterHadithsPage extends StatelessWidget {
  final Chapter chapter;
  final List<Hadith> hadiths;
  final ValueChanged<Hadith>? onHadithTap;

  const ChapterHadithsPage({
    super.key,
    required this.chapter,
    required this.hadiths,
    this.onHadithTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(chapter.name),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: hadiths.isEmpty
            ? const Center(
                child: Text('لا توجد أحاديث مضافة حالياً'),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: hadiths.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final hadith = hadiths[index];

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary,
                        child: Text(
                          '${hadith.hadithNumber}',
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      title: Text(
                        hadith.matn,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                      ),
                      onTap: onHadithTap == null
                          ? null
                          : () => onHadithTap!(hadith),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
