import 'bukhari_source_importer.dart';
import 'science_content_importer.dart';

class EncyclopediaDataImporter {
  final BukhariSourceImporter _hadithImporter;
  final ScienceContentImporter _scienceImporter;

  EncyclopediaDataImporter({
    BukhariSourceImporter? hadithImporter,
    ScienceContentImporter? scienceImporter,
  })  : _hadithImporter =
            hadithImporter ?? BukhariSourceImporter(),
        _scienceImporter =
            scienceImporter ?? ScienceContentImporter();

  Future<Map<String, int>> importAll() async {
    final hadithResults = await _hadithImporter.importRemote();

    final scienceCount =
        await _scienceImporter.importContents();

    return {
      ...hadithResults,
      'science_contents': scienceCount,
    };
  }
}
