
import 'package:flutter/material.dart';

import '../../domain/models/hadith.dart';
import '../widgets/hadith_sections_tabs.dart';

class HadithSectionsPage extends StatelessWidget {
  final Hadith hadith;
  final List<Widget> sectionPages;

  const HadithSectionsPage({
    super.key,
    required this.hadith,
    required this.sectionPages,
  }) : assert(sectionPages.length == 13);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الحديث رقم ${hadith.hadithNumber}'),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: HadithSectionsTabs(
          pages: sectionPages,
        ),
      ),
    );
  }
}
