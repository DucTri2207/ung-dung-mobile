import 'dart:io';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/realtime_camera_translate_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/speech_service.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/translation_service.dart';

/// ML Kit Translation screen supporting Text (7pt), Voice (9pt), Image/Scanner OCR (10pt), and Camera Realtime.
class TranslateScreen extends StatefulWidget {
  const TranslateScreen({super.key, this.service});

  final TranslationService? service;

  @override
  State<TranslateScreen> createState() => _TranslateScreenState();
}

class _TranslateScreenState extends State<TranslateScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  late final TranslationService _service;
  late final bool _ownsService;

  int _sourceIndex = 0; // English
  int _targetIndex = 1; // Vietnamese
  bool _isWorking = false;
  bool _isListening = false;
  double _soundLevel = 0;
  String _statusText = '';
  String _translatedResult = '';
  String? _previewImagePath;

  AppLanguage get _sourceLang => AppLanguage.supported[_sourceIndex];
  AppLanguage get _targetLang => AppLanguage.supported[_targetIndex];

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? TranslationService();
  }

  @override
  void dispose() {
    _inputController.dispose();
    SpeechService.instance.cancelOwner(this);
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _swapLanguages() {
    setState(() {
      final tmp = _sourceIndex;
      _sourceIndex = _targetIndex;
      _targetIndex = tmp;
      if (_translatedResult.isNotEmpty) {
        _inputController.text = _translatedResult;
        _translatedResult = '';
      }
    });
  }

  Future<void> _runTranslate() async {
    FocusScope.of(context).unfocus();
    final raw = _inputController.text.trim();
    if (raw.isEmpty) {
      setState(() => _statusText = 'Vui lòng nhập, nói hoặc quét văn bản cần dịch');
      return;
    }

    setState(() {
      _isWorking = true;
      _statusText = 'Đang chuẩn bị dịch...';
    });

    try {
      final out = await _service.translate(
        text: raw,
        source: _sourceLang.mlLang,
        target: _targetLang.mlLang,
        onStatus: (msg) {
          if (mounted) setState(() => _statusText = msg);
        },
      );
      if (!mounted) return;
      setState(() {
        _translatedResult = out;
        _statusText = 'Đã dịch (${_sourceLang.label} → ${_targetLang.label})';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusText = 'Lỗi dịch ML Kit: $e');
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  Future<void> _toggleVoiceTranslate() async {
    if (_isListening) {
      await SpeechService.instance.stop(this);
      return;
    }

    setState(() {
      _isListening = true;
      _soundLevel = 0;
      _statusText = 'Đang nghe (${_sourceLang.label})... Hãy nói vào Micro';
    });

    final started = await SpeechService.instance.start(
      owner: this,
      localeId: _sourceLang.speechLocale,
      onWords: (words, _) {
        if (!mounted) return;
        setState(() {
          _inputController.text = words;
        });
      },
      onSoundLevel: (level) {
        if (!mounted) return;
        setState(() => _soundLevel = level);
      },
      onDone: (finalWords, error) {
        if (!mounted) return;
        setState(() {
          _isListening = false;
          _soundLevel = 0;
          if (error != null) {
            _statusText = error;
          } else if (finalWords.isEmpty) {
            _statusText =
                'Chưa nghe rõ câu nói. Hãy bấm "Nói & Dịch" và nói lại.';
          }
        });
        if (error == null && finalWords.isNotEmpty) {
          _inputController.text = finalWords;
          _runTranslate();
        }
      },
    );

    if (!started && mounted) {
      setState(() => _isListening = false);
    }
  }

  Future<void> _processImageFile(String path) async {
    setState(() {
      _isWorking = true;
      _previewImagePath = path;
      _statusText = 'Đang nhận diện chữ trong ảnh (ML Kit OCR)...';
    });

    try {
      final extracted = await _service.recognizeFile(path);
      if (!mounted) return;
      if (extracted.isEmpty) {
        setState(() {
          _isWorking = false;
          _statusText = 'Không tìm thấy chữ nào trong ảnh này';
        });
        return;
      }
      _inputController.text = extracted;
      await _runTranslate();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isWorking = false;
        _statusText = 'Lỗi đọc chữ từ ảnh: $e';
      });
    }
  }

  Future<void> _scanWithDocumentScanner() async {
    try {
      final result = await CunningDocumentScanner.scanDocuments(
        noOfPages: 1,
        scannerSource: ScannerSource.cameraAndGallery,
      );
      if (result == null || result.images.isEmpty) return;
      await _processImageFile(result.images.first);
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusText = 'Không mở được trình quét tài liệu: $e');
    }
  }

  Future<void> _pickAndTranslateImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 90);
      if (picked == null) return;
      await _processImageFile(picked.path);
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusText = 'Không lấy được ảnh: $e');
    }
  }

  Future<void> _runBundledSampleOcr() async {
    try {
      final data = await rootBundle.load('assets/images/sample_ocr.png');
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/sample_ocr.png');
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
      if (_sourceIndex != 0) {
        setState(() {
          _sourceIndex = 0; // English
          _targetIndex = 1; // Vietnamese
        });
      }
      await _processImageFile(file.path);
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusText = 'Lỗi nạp ảnh mẫu OCR: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final languages = AppLanguage.supported;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dịch Thuật ML Kit (AI)'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          isExpanded: true,
                          value: _sourceIndex,
                          items: [
                            for (var i = 0; i < languages.length; i++)
                              DropdownMenuItem(
                                value: i,
                                child: Text(languages[i].label),
                              ),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _sourceIndex = val);
                          },
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Đảo chiều ngôn ngữ',
                      onPressed: _swapLanguages,
                      icon: const Icon(Icons.swap_horiz),
                    ),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          isExpanded: true,
                          value: _targetIndex,
                          items: [
                            for (var i = 0; i < languages.length; i++)
                              DropdownMenuItem(
                                value: i,
                                child: Text(languages[i].label),
                              ),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _targetIndex = val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _inputController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Văn bản nguồn (${_sourceLang.label})',
                hintText: 'Nhập chữ, bấm Giọng nói hoặc Quét ảnh...',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Xóa',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _inputController.clear();
                    setState(() {
                      _translatedResult = '';
                      _previewImagePath = null;
                      _statusText = '';
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isWorking ? null : _runTranslate,
                    icon: const Icon(Icons.translate),
                    label: const Text('Dịch Text'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    style: _isListening
                        ? FilledButton.styleFrom(
                            backgroundColor: Colors.red.shade100,
                          )
                        : null,
                    onPressed: _isWorking ? null : _toggleVoiceTranslate,
                    icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
                    label: Text(_isListening ? 'Đang nghe...' : 'Nói & Dịch'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: _isWorking ? null : _scanWithDocumentScanner,
                  icon: const Icon(Icons.document_scanner),
                  label: const Text('Quét tài liệu'),
                ),
                OutlinedButton.icon(
                  onPressed: _isWorking
                      ? null
                      : () => _pickAndTranslateImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Chụp ảnh'),
                ),
                OutlinedButton.icon(
                  onPressed: _isWorking
                      ? null
                      : () => _pickAndTranslateImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Thư viện'),
                ),
                OutlinedButton.icon(
                  onPressed: _isWorking ? null : _runBundledSampleOcr,
                  icon: const Icon(Icons.auto_fix_high),
                  label: const Text('Ảnh mẫu OCR'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RealtimeCameraTranslateScreen(
                      sourceLang: _sourceLang,
                      targetLang: _targetLang,
                      service: _service,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.videocam),
              label: const Text('Camera Dịch Realtime (Điểm cộng)'),
            ),
            if (_isListening) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: ((_soundLevel + 2) / 12).clamp(0.05, 1.0),
                color: Colors.redAccent,
              ),
            ],
            if (_statusText.isNotEmpty || _isWorking) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (_isWorking) ...[
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      _statusText,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ),
                ],
              ),
            ],
            if (_previewImagePath != null) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(_previewImagePath!),
                  height: 120,
                  fit: BoxFit.contain,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Card(
              color: Colors.deepPurple.shade50,
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Bản dịch (${_targetLang.label}):',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (_translatedResult.isNotEmpty)
                          IconButton(
                            tooltip: 'Sao chép bản dịch',
                            icon: const Icon(Icons.copy, size: 20),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: _translatedResult),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Đã sao chép bản dịch'),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      _translatedResult.isEmpty
                          ? 'Kết quả dịch sẽ hiển thị tại đây'
                          : _translatedResult,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
