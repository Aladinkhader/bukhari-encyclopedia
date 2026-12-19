class HadithSection {
  final String id;
  final String title;

  const HadithSection({
    required this.id,
    required this.title,
  });

  static const List<HadithSection> all = [
    HadithSection(id: 'hadith', title: 'الحديث'),
    HadithSection(id: 'explanation', title: 'الشرح'),
    HadithSection(id: 'jurisprudence', title: 'الفقه'),
    HadithSection(id: 'bukhari_chapter_fiqh', title: 'فقه التراجم'),
    HadithSection(id: 'narrators', title: 'الرجال'),
    HadithSection(id: 'language', title: 'اللغة وغريب الحديث'),
    HadithSection(id: 'grammar', title: 'النحو والإعراب'),
    HadithSection(id: 'poetry', title: 'الشعر والشواهد'),
    HadithSection(id: 'rhetoric', title: 'البلاغة'),
    HadithSection(id: 'quran_tafsir', title: 'القرآن والتفسير'),
    HadithSection(id: 'creed', title: 'العقيدة'),
    HadithSection(id: 'benefits', title: 'الفوائد'),
    HadithSection(id: 'takhrij', title: 'التخريج والعلل'),
  ];
}
