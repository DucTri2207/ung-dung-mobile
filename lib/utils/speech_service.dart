import 'dart:async';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

typedef SpeechWordsCallback = void Function(String words, bool isFinal);
typedef SpeechSoundCallback = void Function(double level);
typedef SpeechDoneCallback = void Function(String finalWords, String? error);

/// Coordinates the singleton [SpeechToText] across tabs so status/error
/// callbacks always route to the active caller and partial speech results are
/// preserved even when Android's RecognitionService skips a final bundle.
class SpeechService {
  SpeechService._();
  static final SpeechService instance = SpeechService._();

  final SpeechToText _speech = SpeechToText();

  Object? _owner;
  int _sessionId = 0;
  String _latestWords = '';
  bool _finished = true;
  bool _retriedDefaultLocale = false;
  Timer? _settleTimer;

  SpeechWordsCallback? _onWords;
  SpeechSoundCallback? _onSound;
  SpeechDoneCallback? _onDone;

  bool isListeningFor(Object owner) => !_finished && identical(_owner, owner);

  Future<bool> _ensureReady() async {
    _speech.statusListener = _handleStatus;
    _speech.errorListener = _handleError;
    if (_speech.isAvailable) return true;
    final ok = await _speech.initialize(
      onStatus: _handleStatus,
      onError: _handleError,
      finalTimeout: const Duration(seconds: 2),
      options: <SpeechConfigOption>[SpeechToText.androidNoBluetooth],
    );
    _speech.statusListener = _handleStatus;
    _speech.errorListener = _handleError;
    return ok;
  }

  Future<bool> start({
    required Object owner,
    required String localeId,
    required SpeechWordsCallback onWords,
    required SpeechDoneCallback onDone,
    SpeechSoundCallback? onSoundLevel,
  }) async {
    if (!_finished) {
      _finishSession(_sessionId, _latestWords, null);
    }
    if (_speech.isListening) {
      try {
        await _speech.cancel();
      } catch (_) {}
    }

    final ready = await _ensureReady();
    if (!ready) {
      onDone(
        '',
        'Chưa cấp quyền Micro hoặc thiết bị chưa bật dịch vụ nhận diện giọng nói.',
      );
      return false;
    }

    final id = ++_sessionId;
    _owner = owner;
    _latestWords = '';
    _finished = false;
    _retriedDefaultLocale = false;
    _onWords = onWords;
    _onSound = onSoundLevel;
    _onDone = onDone;

    final normalizedLocale = localeId.replaceAll('_', '-');
    return _beginListen(id, normalizedLocale);
  }

  Future<bool> _beginListen(int id, String? localeTag) async {
    try {
      await _speech.listen(
        onResult: (SpeechRecognitionResult res) {
          if (id != _sessionId || _finished) return;
          final text = res.recognizedWords.trim();
          if (text.isNotEmpty) {
            _latestWords = text;
            _onWords?.call(text, res.finalResult);
          }
          if (res.finalResult) {
            _finishSession(id, _latestWords, null);
          }
        },
        onSoundLevelChange: (double level) {
          if (id != _sessionId || _finished) return;
          _onSound?.call(level);
        },
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.dictation,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 4),
          localeId: localeTag,
        ),
      );
      return true;
    } catch (e) {
      _finishSession(id, _latestWords, 'Không thể bật Micro: $e');
      return false;
    }
  }

  Future<void> stop(Object owner) async {
    if (!identical(_owner, owner) || _finished) return;
    final id = _sessionId;
    try {
      await _speech.stop();
    } catch (_) {}
    _settleTimer?.cancel();
    _settleTimer = Timer(const Duration(milliseconds: 300), () {
      _finishSession(id, _latestWords, null);
    });
  }

  Future<void> cancelOwner(Object owner) async {
    if (!identical(_owner, owner) || _finished) return;
    _settleTimer?.cancel();
    _settleTimer = null;
    _finished = true;
    _owner = null;
    _onWords = null;
    _onSound = null;
    _onDone = null;
    try {
      await _speech.cancel();
    } catch (_) {}
  }

  void _handleStatus(String status) {
    if (_finished) return;
    if (status == 'done' || status == 'notListening') {
      final id = _sessionId;
      _settleTimer?.cancel();
      _settleTimer = Timer(const Duration(milliseconds: 350), () {
        _finishSession(id, _latestWords, null);
      });
    }
  }

  void _handleError(SpeechRecognitionError err) {
    if (_finished) return;
    final id = _sessionId;
    final code = err.errorMsg;

    if (!_retriedDefaultLocale &&
        (code.contains('language_unavailable') ||
            code.contains('language_not_supported'))) {
      _retriedDefaultLocale = true;
      unawaited(_retryWithSystemDefault(id));
      return;
    }

    if (_latestWords.isNotEmpty) {
      _finishSession(id, _latestWords, null);
      return;
    }

    _finishSession(id, '', _friendlyError(code));
  }

  Future<void> _retryWithSystemDefault(int id) async {
    if (id != _sessionId || _finished) return;
    try {
      await _speech.cancel();
    } catch (_) {}
    if (id != _sessionId || _finished) return;
    await _beginListen(id, null);
  }

  void _finishSession(int id, String words, String? error) {
    if (id != _sessionId || _finished) return;
    _settleTimer?.cancel();
    _settleTimer = null;
    _finished = true;
    final done = _onDone;
    _owner = null;
    _onWords = null;
    _onSound = null;
    _onDone = null;
    done?.call(words, error);
  }

  static String _friendlyError(String raw) {
    if (raw.contains('speech_timeout') || raw.contains('no_match')) {
      return 'Không nghe thấy giọng nói. Hãy nói rõ vào Micro (trên máy ảo: mở ⋯ → Microphone → bật Virtual microphone uses host audio input).';
    }
    if (raw.contains('permission')) {
      return 'Ứng dụng chưa được cấp quyền Micro (RECORD_AUDIO).';
    }
    if (raw.contains('network')) {
      return 'Lỗi mạng khi nhận diện giọng nói ($raw).';
    }
    if (raw.contains('busy')) {
      return 'Dịch vụ Micro đang bận, vui lòng bấm lại.';
    }
    return 'Lỗi nhận diện giọng nói: $raw';
  }
}
