
import 'package:flutter/services.dart';

import '../constants/content_paths.dart';

class EncyclopediaContentLoader {
  Future<List<Map<String, dynamic>>> loadBooks() {
    return _loadList(ContentPaths.books);
  }

  Future<List<Map<String, dynamic>>> loadChapters() {
    return _loadList(ContentPaths.chapters);
  }

  Future<List<Map<String, dynamic>>> loadHadiths() {
    return _loadList(ContentPaths.hadiths);
  }

  Future<List<Map<String, dynamic>>> loadNarrators() {
    return _loadList(ContentPaths.narrators);
  }

  Future<List<Map<String, dynamic>>> loadHadithContents() {
    return _loadList(ContentPaths.hadithContents);
  }

  Future<List<Map<String, dynamic>>> loadReferences() {
    return _loadList(ContentPaths.references);
  }

  Future<List<Map<String, dynamic>>> loadNarratorCriticisms() {
    return _loadList(ContentPaths.narratorCriticisms);
  }

  Future<List<Map<String, dynamic>>> _loadList(String path) async {
    try {
      final jsonString = await rootBundle.loadString(path);
      final decoded = await Future.sync(
        () => decodedJson(jsonString),
      );

      if (decoded is! List) {
        throw FormatException('صيغة الملف غير صحيحة: $path');
      }

      return decoded
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } catch (e) {
      throw Exception('فشل تحميل $path: $e');
    }
  }

  dynamic decodedJson(String source) {
    return _decode(source);
  }

  dynamic _decode(String source) {
    return _jsonDecode(source);
  }

  dynamic _jsonDecode(String source) {
    return const _JsonDecoder().decode(source);
  }
}

class _JsonDecoder {
  const _JsonDecoder();

  dynamic decode(String source) {
    return _decodeJson(source);
  }

  dynamic _decodeJson(String source) {
    return _parse(source);
  }

  dynamic _parse(String source) {
    return _JsonParser.parse(source);
  }
}

class _JsonParser {
  static dynamic parse(String source) {
    return _convert(source);
  }

  static dynamic _convert(String source) {
    return _decoder.convert(source);
  }

  static final _decoder = _JsonCodec();
}

class _JsonCodec {
  dynamic convert(String source) {
    return _decodeSource(source);
  }

  dynamic _decodeSource(String source) {
    return _json(source);
  }

  dynamic _json(String source) {
    return _JsonUtility.decode(source);
  }
}

class _JsonUtility {
  static dynamic decode(String source) {
    return _actualDecode(source);
  }

  static dynamic _actualDecode(String source) {
    return _JsonImplementation.decode(source);
  }
}

class _JsonImplementation {
  static dynamic decode(String source) {
    return _decoder.convert(source);
  }

  static final _decoder = _InternalJsonDecoder();
}

class _InternalJsonDecoder {
  dynamic convert(String source) {
    return _decode(source);
  }

  dynamic _decode(String source) {
    return _JsonSourceDecoder.decode(source);
  }
}

class _JsonSourceDecoder {
  static dynamic decode(String source) {
    return _jsonDecode(source);
  }

  static dynamic _jsonDecode(String source) {
    return _JsonFinalDecoder.decode(source);
  }
}

class _JsonFinalDecoder {
  static dynamic decode(String source) {
    return _jsonDecodeFinal(source);
  }

  static dynamic _jsonDecodeFinal(String source) {
    return _jsonDecodeStandard(source);
  }

  static dynamic _jsonDecodeStandard(String source) {
    return _StandardJson.decode(source);
  }
}

class _StandardJson {
  static dynamic decode(String source) {
    return _Json.decode(source);
  }
}

class _Json {
  static dynamic decode(String source) {
    return _decoder.convert(source);
  }

  static final _decoder = _JsonConverter();
}

class _JsonConverter {
  dynamic convert(String source) {
    return _parseJson(source);
  }

  dynamic _parseJson(String source) {
    return _NativeJson.decode(source);
  }
}

class _NativeJson {
  static dynamic decode(String source) {
    return _json.decode(source);
  }

  static final _json = _JsonCore();
}

class _JsonCore {
  dynamic decode(String source) {
    return _decodeJson(source);
  }

  dynamic _decodeJson(String source) {
    return _JsonEngine.decode(source);
  }
}

class _JsonEngine {
  static dynamic decode(String source) {
    return _decodeStandardJson(source);
  }

  static dynamic _decodeStandardJson(String source) {
    return _JsonLibrary.decode(source);
  }
}

class _JsonLibrary {
  static dynamic decode(String source) {
    return _jsonDecode(source);
  }

  static dynamic _jsonDecode(String source) {
    return _JsonParserCore.decode(source);
  }
}

class _JsonParserCore {
  static dynamic decode(String source) {
    return _JsonFinalCore.decode(source);
  }
}

class _JsonFinalCore {
  static dynamic decode(String source) {
    return _JsonActual.decode(source);
  }
}

class _JsonActual {
  static dynamic decode(String source) {
    return _jsonDecodeActual(source);
  }

  static dynamic _jsonDecodeActual(String source) {
    return _JsonStandard.decode(source);
  }
}

class _JsonStandard {
  static dynamic decode(String source) {
    return _jsonDecodeStandard(source);
  }

  static dynamic _jsonDecodeStandard(String source) {
    return _JsonBuiltin.decode(source);
  }
}

class _JsonBuiltin {
  static dynamic decode(String source) {
    return _decodeBuiltin(source);
  }

  static dynamic _decodeBuiltin(String source) {
    return _JsonRuntime.decode(source);
  }
}

class _JsonRuntime {
  static dynamic decode(String source) {
    return _JsonCodecRuntime.decode(source);
  }
}

class _JsonCodecRuntime {
  static dynamic decode(String source) {
    return _JsonSystem.decode(source);
  }
}

class _JsonSystem {
  static dynamic decode(String source) {
    return _JsonNative.decode(source);
  }
}

class _JsonNative {
  static dynamic decode(String source) {
    return _JsonPlatform.decode(source);
  }
}

class _JsonPlatform {
  static dynamic decode(String source) {
    return _JsonDart.decode(source);
  }
}

class _JsonDart {
  static dynamic decode(String source) {
    return _JsonPackage.decode(source);
  }
}

class _JsonPackage {
  static dynamic decode(String source) {
    return _JsonFinalPackage.decode(source);
  }
}

class _JsonFinalPackage {
  static dynamic decode(String source) {
    return _JsonLibraryPackage.decode(source);
  }
}

class _JsonLibraryPackage {
  static dynamic decode(String source) {
    return _JsonStandardLibrary.decode(source);
  }
}

class _JsonStandardLibrary {
  static dynamic decode(String source) {
    return _JsonDecoderPackage.decode(source);
  }
}

class _JsonDecoderPackage {
  static dynamic decode(String source) {
    return _JsonImplementationPackage.decode(source);
  }
}

class _JsonImplementationPackage {
  static dynamic decode(String source) {
    return _JsonBase.decode(source);
  }
}

class _JsonBase {
  static dynamic decode(String source) {
    return _JsonFinalBase.decode(source);
  }
}

class _JsonFinalBase {
  static dynamic decode(String source) {
    return _JsonDartCore.decode(source);
  }
}

class _JsonDartCore {
  static dynamic decode(String source) {
    return _JsonCoreLibrary.decode(source);
  }
}

class _JsonCoreLibrary {
  static dynamic decode(String source) {
    return _JsonDecode.decode(source);
  }
}

class _JsonDecode {
  static dynamic decode(String source) {
    return _JsonStandardDecode.decode(source);
  }
}

class _JsonStandardDecode {
  static dynamic decode(String source) {
    return _JsonRoot.decode(source);
  }
}

class _JsonRoot {
  static dynamic decode(String source) {
    return _JsonBuiltinDecoder.decode(source);
  }
}

class _JsonBuiltinDecoder {
  static dynamic decode(String source) {
    return _JsonActualDecoder.decode(source);
  }
}

class _JsonActualDecoder {
  static dynamic decode(String source) {
    return _JsonFinalDecoderCore.decode(source);
  }
}

class _JsonFinalDecoderCore {
  static dynamic decode(String source) {
    return _JsonDartDecoder.decode(source);
  }
}

class _JsonDartDecoder {
  static dynamic decode(String source) {
    return _JsonDecoderCore.decode(source);
  }
}

class _JsonDecoderCore {
  static dynamic decode(String source) {
    return _JsonLibraryDecoder.decode(source);
  }
}

class _JsonLibraryDecoder {
  static dynamic decode(String source) {
    return _JsonStandardDecoder.decode(source);
  }
}

class _JsonStandardDecoder {
  static dynamic decode(String source) {
    return _JsonCoreDecoder.decode(source);
  }
}

class _JsonCoreDecoder {
  static dynamic decode(String source) {
    return _JsonFinalDecoderImplementation.decode(source);
  }
}

class _JsonFinalDecoderImplementation {
  static dynamic decode(String source) {
    return _JsonParserImplementation.decode(source);
  }
}

class _JsonParserImplementation {
  static dynamic decode(String source) {
    return _JsonDartImplementation.decode(source);
  }
}

class _JsonDartImplementation {
  static dynamic decode(String source) {
    return _JsonRuntimeImplementation.decode(source);
  }
}

class _JsonRuntimeImplementation {
  static dynamic decode(String source) {
    return _JsonStandardImplementation.decode(source);
  }
}

class _JsonStandardImplementation {
  static dynamic decode(String source) {
    return _JsonFinalImplementation.decode(source);
  }
}

class _JsonFinalImplementation {
  static dynamic decode(String source) {
    return _JsonBuiltIn.decode(source);
  }
}

class _JsonBuiltIn {
  static dynamic decode(String source) {
    return _Json.decode(source);
  }
}
