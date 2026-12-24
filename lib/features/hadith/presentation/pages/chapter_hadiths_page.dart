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
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: hadiths.isEmpty
            ? const Center(
                child: Text('لا توجد أحاديث مضافة حالياً'),
              )
            : Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    color: AppColors.primary.withValues(alpha: 0.06),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أحاديث الكتاب',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          chapter.name,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF526174),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${hadiths.length} حديث',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: hadiths.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final hadith = hadiths[index];

                        return Card(
                          color: Colors.white,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: onHadithTap == null
                                ? null
                                : () => onHadithTap!(hadith),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 17,
                                        backgroundColor:
                                            AppColors.primary,
                                        child: Text(
                                          '${hadith.hadithNumber}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'حديث رقم ${hadith.hadithNumber}',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const Spacer(),
                                      Icon(
                                        Icons.arrow_back_ios_new,
                                        size: 16,
                                        color: AppColors.primary,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    hadith.matn,
                                    textAlign: TextAlign.justify,
                                    textDirection: TextDirection.rtl,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      height: 1.9,
                                      color: Color(0xFF263238),
                                    ),
                                    maxLines: 5,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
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
