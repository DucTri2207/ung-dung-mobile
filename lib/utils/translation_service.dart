import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

/// Language descriptor pairing ML Kit translation language with Speech locale.
class AppLanguage {
  const AppLanguage({
    required this.label,
    required this.speechLocale,
    required this.mlLang,
  });

  final String label;
  final String speechLocale;
  final TranslateLanguage mlLang;

  static const List<AppLanguage> supported = [
    AppLanguage(
      label: 'Tiếng Anh',
      speechLocale: 'en_US',
      mlLang: TranslateLanguage.english,
    ),
    AppLanguage(
      label: 'Tiếng Việt',
      speechLocale: 'vi_VN',
      mlLang: TranslateLanguage.vietnamese,
    ),
    AppLanguage(
      label: 'Tiếng Nhật',
      speechLocale: 'ja_JP',
      mlLang: TranslateLanguage.japanese,
    ),
    AppLanguage(
      label: 'Tiếng Hàn',
      speechLocale: 'ko_KR',
      mlLang: TranslateLanguage.korean,
    ),
    AppLanguage(
      label: 'Tiếng Pháp',
      speechLocale: 'fr_FR',
      mlLang: TranslateLanguage.french,
    ),
    AppLanguage(
      label: 'Tiếng Trung',
      speechLocale: 'zh_CN',
      mlLang: TranslateLanguage.chinese,
    ),
  ];
}

typedef CustomTranslateCallback =
    Future<String> Function(
      String text,
      TranslateLanguage source,
      TranslateLanguage target,
    );
typedef CustomOcrFileCallback = Future<String> Function(String filePath);

/// Wraps ML Kit On-Device Translation and Text Recognition with safe cleanup.
class TranslationService {
  TranslationService({this.customTranslate, this.customOcrFile});

  final CustomTranslateCallback? customTranslate;
  final CustomOcrFileCallback? customOcrFile;

  OnDeviceTranslator? _translator;
  TranslateLanguage? _activeSource;
  TranslateLanguage? _activeTarget;
  TextRecognizer? _recognizer;
  OnDeviceTranslatorModelManager? _modelManager;

  Future<String> translate({
    required String text,
    required TranslateLanguage source,
    required TranslateLanguage target,
    void Function(String status)? onStatus,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return '';
    if (source == target) return trimmed;

    if (customTranslate != null) {
      return customTranslate!(trimmed, source, target);
    }

    _modelManager ??= OnDeviceTranslatorModelManager();
    for (final lang in [source, target]) {
      final downloaded = await _modelManager!.isModelDownloaded(lang.bcpCode);
      if (!downloaded) {
        onStatus?.call('Đang tải gói ngôn ngữ (${lang.bcpCode})...');
        await _modelManager!.downloadModel(lang.bcpCode, isWifiRequired: false);
      }
    }

    if (_translator == null ||
        _activeSource != source ||
        _activeTarget != target) {
      await _translator?.close();
      _translator = OnDeviceTranslator(
        sourceLanguage: source,
        targetLanguage: target,
      );
      _activeSource = source;
      _activeTarget = target;
    }

    onStatus?.call('Đang dịch...');
    return _translator!.translateText(trimmed);
  }

  Future<String> recognizeFile(String filePath) async {
    if (customOcrFile != null) {
      return customOcrFile!(filePath);
    }
    _recognizer ??= TextRecognizer(script: TextRecognitionScript.latin);
    final inputImage = InputImage.fromFilePath(filePath);
    final recognized = await _recognizer!.processImage(inputImage);
    return recognized.text.trim();
  }

  Future<String> recognizeInputImage(InputImage inputImage) async {
    _recognizer ??= TextRecognizer(script: TextRecognitionScript.latin);
    final recognized = await _recognizer!.processImage(inputImage);
    return recognized.text.trim();
  }

  Future<void> dispose() async {
    try {
      await _translator?.close();
    } catch (_) {}
    try {
      await _recognizer?.close();
    } catch (_) {}
  }
}
