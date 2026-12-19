
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class HadithSectionsTabs extends StatelessWidget {
  final List<Widget> pages;

  const HadithSectionsTabs({
    super.key,
    required this.pages,
  }) : assert(pages.length == 13);

  static const List<String> sections = [
    'الحديث',
    'الشرح',
    'الفقه',
    'فقه التراجم',
    'الرجال',
    'اللغة وغريب الحديث',
    'النحو والإعراب',
    'الشعر والشواهد',
    'البلاغة',
    'القرآن والتفسير',
    'العقيدة',
    'الفوائد',
    'التخريج والعلل',
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: sections.length,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey,
            indicatorColor: AppColors.primary,
            tabs: sections
                .map((section) => Tab(text: section))
                .toList(),
          ),
          Expanded(
            child: TabBarView(
              children: pages,
            ),
          ),
        ],
      ),
    );
  }
}
