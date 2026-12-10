import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/translation_service.dart';

/// Bonus feature: Live camera stream OCR + ML Kit Realtime Translation overlay.
class RealtimeCameraTranslateScreen extends StatefulWidget {
  const RealtimeCameraTranslateScreen({
    super.key,
    required this.sourceLang,
    required this.targetLang,
    required this.service,
  });

  final AppLanguage sourceLang;
  final AppLanguage targetLang;
  final TranslationService service;

  @override
  State<RealtimeCameraTranslateScreen> createState() =>
      _RealtimeCameraTranslateScreenState();
}

class _RealtimeCameraTranslateScreenState
    extends State<RealtimeCameraTranslateScreen> {
  static const Map<DeviceOrientation, int> _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  CameraController? _cameraController;
  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;
  bool _initializing = true;
  bool _isBusy = false;
  bool _isPaused = false;
  DateTime _lastFrameTime = DateTime.fromMillisecondsSinceEpoch(0);
  String _errorMessage = '';
  String _detectedText = '';
  String _translatedText = '';

  @override
  void initState() {
    super.initState();
    _setupCamera();
  }

  Future<void> _setupCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (!mounted) return;
        setState(() {
          _initializing = false;
          _errorMessage = 'Không tìm thấy Camera trên thiết bị này';
        });
        return;
      }

      final backIdx = cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      _cameras = cameras;
      _cameraIndex = backIdx >= 0 ? backIdx : 0;
      await _startController(_cameras[_cameraIndex]);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _errorMessage = 'Không khởi động được Camera: $e';
      });
    }
  }

  Future<void> _startController(CameraDescription desc) async {
    final prev = _cameraController;
    if (prev != null) {
      try {
        if (prev.value.isStreamingImages) await prev.stopImageStream();
      } catch (_) {}
      await prev.dispose();
    }
    final controller = CameraController(
      desc,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );
    await controller.initialize();
    await controller.startImageStream(_onCameraFrame);
    if (!mounted) {
      await controller.dispose();
      return;
    }
    setState(() {
      _cameraController = controller;
      _initializing = false;
      _errorMessage = '';
    });
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _initializing) return;
    setState(() => _initializing = true);
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    try {
      await _startController(_cameras[_cameraIndex]);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _errorMessage = 'Lỗi đổi Camera: $e';
      });
    }
  }

  Future<void> _onCameraFrame(CameraImage image) async {
    if (_isPaused || _isBusy) return;
    final now = DateTime.now();
    if (now.difference(_lastFrameTime).inMilliseconds < 850) return;
    _lastFrameTime = now;
    _isBusy = true;

    try {
      final inputImage = _buildInputImage(image);
      if (inputImage == null) return;
      final text = await widget.service.recognizeInputImage(inputImage);
      if (!mounted || _isPaused) return;
      if (text.isEmpty) return;

      if (text != _detectedText) {
        final translated = await widget.service.translate(
          text: text,
          source: widget.sourceLang.mlLang,
          target: widget.targetLang.mlLang,
        );
        if (!mounted) return;
        setState(() {
          _detectedText = text;
          _translatedText = translated;
        });
      }
    } catch (_) {
      // Skip transient frame conversion errors silently.
    } finally {
      _isBusy = false;
    }
  }

  InputImage? _buildInputImage(CameraImage image) {
    final controller = _cameraController;
    if (controller == null || image.planes.isEmpty) return null;

    final camera = controller.description;
    final sensorOrientation = camera.sensorOrientation;
    InputImageRotation? rotation;

    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      var comp = _orientations[controller.value.deviceOrientation];
      if (comp == null) return null;
      if (camera.lensDirection == CameraLensDirection.front) {
        comp = (sensorOrientation + comp) % 360;
      } else {
        comp = (sensorOrientation - comp + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(comp);
    }
    if (rotation == null) return null;

    final format =
        InputImageFormatValue.fromRawValue(image.format.raw) ??
        (Platform.isAndroid
            ? InputImageFormat.nv21
            : InputImageFormat.bgra8888);

    final Uint8List bytes;
    if (image.planes.length == 1) {
      bytes = image.planes.first.bytes;
    } else {
      final allBytes = WriteBuffer();
      for (final plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      bytes = allBytes.done().buffer.asUint8List();
    }

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  @override
  void dispose() {
    final ctrl = _cameraController;
    if (ctrl != null) {
      try {
        if (ctrl.value.isStreamingImages) {
          ctrl.stopImageStream();
        }
      } catch (_) {}
      ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          'Realtime: ${widget.sourceLang.label} → ${widget.targetLang.label}',
        ),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        actions: [
          if (_cameras.length > 1)
            IconButton(
              tooltip: 'Đổi Camera Trước / Sau',
              icon: const Icon(Icons.cameraswitch),
              onPressed: _switchCamera,
            ),
          IconButton(
            tooltip: _isPaused ? 'Tiếp tục quét' : 'Tạm dừng khung hình',
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
            onPressed: () => setState(() => _isPaused = !_isPaused),
          ),
        ],
      ),
      body: _initializing
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                Center(child: CameraPreview(_cameraController!)),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 20,
                  child: Card(
                    color: Colors.black.withValues(alpha: 0.78),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _detectedText.isEmpty
                                ? 'Hướng camera vào văn bản để tự động nhận diện...'
                                : 'Gốc: $_detectedText',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const Divider(color: Colors.white24),
                          Text(
                            _translatedText.isEmpty
                                ? (_isPaused
                                      ? 'Đã tạm dừng quét'
                                      : 'Đang chờ chữ trong khung hình...')
                                : 'Dịch: $_translatedText',
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.amberAccent,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
