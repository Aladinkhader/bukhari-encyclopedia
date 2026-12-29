import 'bukhari_source_importer.dart';
import 'science_content_importer.dart';
import '../../../books/data/services/chapter_heading_importer.dart';

class EncyclopediaDataImporter {
  final BukhariSourceImporter _hadithImporter;
  final ChapterHeadingImporter _headingImporter;
  final ScienceContentImporter _scienceImporter;

  EncyclopediaDataImporter({
    BukhariSourceImporter? hadithImporter,
    ChapterHeadingImporter? headingImporter,
    ScienceContentImporter? scienceImporter,
  })  : _hadithImporter =
            hadithImporter ?? BukhariSourceImporter(),
        _headingImporter =
            headingImporter ?? ChapterHeadingImporter(),
        _scienceImporter =
            scienceImporter ?? ScienceContentImporter();

  Future<Map<String, int>> importAll() async {
    final hadithResults =
        await _hadithImporter.importRemote();

    final headingResults =
        await _headingImporter.importHeadings();

    final scienceCount =
        await _scienceImporter.importContents();

    return {
      ...hadithResults,
      'chapter_headings':
          headingResults['headings'] ?? 0,
      'heading_hadith_links':
          headingResults['linked_hadiths'] ?? 0,
      'heading_skipped_records':
          headingResults['skipped_records'] ?? 0,
      'science_contents': scienceCount,
    };
  }
}
