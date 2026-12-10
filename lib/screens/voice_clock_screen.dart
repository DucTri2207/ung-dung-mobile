import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/alarm_controller.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/speech_service.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/stopwatch_controller.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/voice_command_parser.dart';

typedef SystemAlarmCallback =
    Future<void> Function(int hour, int minute, String message);

class _VoiceLangOption {
  const _VoiceLangOption({
    required this.localeId,
    required this.label,
    required this.samples,
  });

  final String localeId;
  final String label;
  final List<String> samples;
}

/// Multilingual voice-controlled alarm, Android system clock launcher, and stopwatch.
class VoiceClockScreen extends StatefulWidget {
  const VoiceClockScreen({
    super.key,
    this.alarmController,
    this.stopwatchController,
    this.onOpenSystemAlarm,
    this.showAppBar = true,
  });

  final AlarmController? alarmController;
  final StopwatchController? stopwatchController;
  final SystemAlarmCallback? onOpenSystemAlarm;
  final bool showAppBar;

  @override
  State<VoiceClockScreen> createState() => _VoiceClockScreenState();
}

class _VoiceClockScreenState extends State<VoiceClockScreen> {
  static const List<_VoiceLangOption> _languages = [
    _VoiceLangOption(
      localeId: 'vi_VN',
      label: 'Tiếng Việt',
      samples: [
        'Đặt báo thức 07:30',
        'Báo thức 2 giờ 15 chiều',
        'Hẹn giờ 5 giây',
        'Bắt đầu bấm giờ',
        'Dừng bấm giờ',
      ],
    ),
    _VoiceLangOption(
      localeId: 'en_US',
      label: 'English',
      samples: [
        'Set alarm for 6 45 am',
        'Wake me up at 7 30 pm',
        'Timer 5 seconds',
        'Start stopwatch',
        'Stop stopwatch',
      ],
    ),
    _VoiceLangOption(
      localeId: 'ja_JP',
      label: '日本語',
      samples: ['7時30分 アラーム', '午後2時15分 アラーム', '5秒 タイマー', 'ストップウォッチ開始'],
    ),
    _VoiceLangOption(
      localeId: 'ko_KR',
      label: '한국어',
      samples: ['7시 30분 알람', '오후 2시 15분 알람', '5초 타이머', '스톱워치 시작'],
    ),
  ];

  final TextEditingController _manualController = TextEditingController();
  late final AlarmController _alarm;
  late final StopwatchController _stopwatch;
  late final bool _ownsAlarm;
  late final bool _ownsStopwatch;

  bool _isListening = false;
  bool _syncSystemClock = false;
  double _soundLevel = 0;
  int _selectedLangIndex = 0;
  String _recognizedText = '';
  String _statusMessage = 'Chọn ngôn ngữ, bấm Micro và nói lệnh đặt giờ';

  _VoiceLangOption get _currentLang => _languages[_selectedLangIndex];

  @override
  void initState() {
    super.initState();
    _ownsAlarm = widget.alarmController == null;
    _ownsStopwatch = widget.stopwatchController == null;
    _alarm = widget.alarmController ?? AlarmController();
    _stopwatch = widget.stopwatchController ?? StopwatchController();
    _alarm.addListener(_onUpdate);
    _stopwatch.addListener(_onUpdate);
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  Future<void> _launchAndroidSystemAlarm(int hour, int minute) async {
    final msg = 'Báo thức Voice (${_currentLang.label})';
    if (widget.onOpenSystemAlarm != null) {
      await widget.onOpenSystemAlarm!(hour, minute, msg);
      return;
    }
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final intent = AndroidIntent(
      action: 'android.intent.action.SET_ALARM',
      arguments: <String, dynamic>{
        'android.intent.extra.alarm.HOUR': hour,
        'android.intent.extra.alarm.MINUTES': minute,
        'android.intent.extra.alarm.MESSAGE': msg,
        'android.intent.extra.alarm.SKIP_UI': false,
      },
    );
    await intent.launch();
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await SpeechService.instance.stop(this);
      return;
    }

    setState(() {
      _isListening = true;
      _soundLevel = 0;
      _recognizedText = '';
      _statusMessage = 'Đang nghe (${_currentLang.label})... Hãy nói vào Micro';
    });

    final started = await SpeechService.instance.start(
      owner: this,
      localeId: _currentLang.localeId,
      onWords: (words, _) {
        if (!mounted) return;
        setState(() => _recognizedText = words);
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
            _statusMessage = error;
          } else if (finalWords.isEmpty) {
            _statusMessage =
                'Chưa nhận được câu nói nào. Hãy bấm Micro và nói lại.';
          }
        });
        if (error == null && finalWords.isNotEmpty) {
          _executeCommand(finalWords);
        }
      },
    );

    if (!started && mounted) {
      setState(() => _isListening = false);
    }
  }

  Future<void> _executeCommand(String phrase) async {
    FocusScope.of(context).unfocus();
    final cmd = VoiceCommandParser.parse(phrase);
    String feedback;
    switch (cmd.action) {
      case VoiceAction.setAlarm:
        final time = TimeOfDay(hour: cmd.hour!, minute: cmd.minute!);
        _alarm.setAlarmTime(time);
        final hh = time.hour.toString().padLeft(2, '0');
        final mm = time.minute.toString().padLeft(2, '0');
        feedback = 'Đã đặt báo thức lúc $hh:$mm';
        if (_syncSystemClock) {
          try {
            await _launchAndroidSystemAlarm(time.hour, time.minute);
            feedback = '$feedback (đã mở Đồng hồ thật của Android)';
          } catch (_) {
            feedback = '$feedback (không mở được Đồng hồ hệ thống)';
          }
        }
      case VoiceAction.setCountdown:
        _alarm.setCountdown(cmd.countdown!);
        feedback =
            'Đã hẹn chuông sau ${AlarmController.formatDuration(cmd.countdown!)}';
      case VoiceAction.startStopwatch:
        _stopwatch.start();
        feedback = 'Đã bắt đầu đồng hồ bấm giờ';
      case VoiceAction.stopStopwatch:
        _stopwatch.pause();
        feedback = 'Đã tạm dừng đồng hồ bấm giờ';
      case VoiceAction.resetStopwatch:
        _stopwatch.reset();
        feedback = 'Đã đặt lại đồng hồ bấm giờ';
      case VoiceAction.lapStopwatch:
        _stopwatch.lap();
        feedback = 'Đã lưu mốc vòng bấm giờ';
      case VoiceAction.stopAlarm:
        await _alarm.stopRinging();
        feedback = 'Đã tắt chuông báo thức';
      case VoiceAction.unknown:
        feedback = 'Chưa hiểu lệnh "$phrase" (${_currentLang.label})';
    }
    if (!mounted) return;
    setState(() {
      _recognizedText = phrase;
      _statusMessage = feedback;
    });
  }

  @override
  void dispose() {
    SpeechService.instance.cancelOwner(this);
    _manualController.dispose();
    _alarm.removeListener(_onUpdate);
    _stopwatch.removeListener(_onUpdate);
    if (_ownsAlarm) _alarm.dispose();
    if (_ownsStopwatch) _stopwatch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alarmTime = _alarm.alarmTimeOfDay;
    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(title: const Text('Voice: Đặt giờ đa ngôn ngữ'))
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Ngôn ngữ nhận diện giọng nói:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (var i = 0; i < _languages.length; i++)
                  ChoiceChip(
                    label: Text(_languages[i].label),
                    selected: _selectedLangIndex == i,
                    onSelected: (_) {
                      setState(() => _selectedLangIndex = i);
                    },
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Đặt luôn vào Đồng hồ thật của Android'),
              subtitle: const Text('Gọi Intent SET_ALARM mở ứng dụng Clock'),
              value: _syncSystemClock,
              onChanged: (v) => setState(() => _syncSystemClock = v),
            ),
            const SizedBox(height: 6),
            Center(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _isListening
                      ? Colors.red
                      : Colors.deepOrange,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                ),
                onPressed: _toggleListening,
                icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
                label: Text(
                  _isListening
                      ? 'Đang nghe ${_currentLang.label}... (Chạm dừng)'
                      : 'Nhấn để nói (${_currentLang.label})',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Câu nhận được: ${_recognizedText.isEmpty ? "(chưa có)" : _recognizedText}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (_isListening) ...[
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: ((_soundLevel + 2) / 12).clamp(0.05, 1.0),
                        color: Colors.redAccent,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(_statusMessage),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _manualController,
              onSubmitted: _executeCommand,
              decoration: InputDecoration(
                hintText: 'Nhập hoặc thử câu lệnh (${_currentLang.label})',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Thực thi lệnh',
                  icon: const Icon(Icons.send),
                  onPressed: () => _executeCommand(_manualController.text),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final sample in _currentLang.samples)
                  ActionChip(
                    label: Text(sample),
                    onPressed: () => _executeCommand(sample),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Card(
              color: _alarm.isRinging ? Colors.orange.shade100 : null,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      _alarm.isRinging ? Icons.alarm_on : Icons.alarm,
                      color: _alarm.isRinging ? Colors.deepOrange : null,
                    ),
                    title: Text(
                      _alarm.isRinging
                          ? 'Đang reo chuông!'
                          : _alarm.isArmed
                          ? 'Đang đếm ngược: ${AlarmController.formatDuration(_alarm.remaining)}'
                          : 'Báo thức trong App: Chưa bật',
                    ),
                    trailing: _alarm.isRinging
                        ? FilledButton(
                            onPressed: _alarm.stopRinging,
                            child: const Text('Tắt chuông'),
                          )
                        : _alarm.isArmed
                        ? TextButton(
                            onPressed: _alarm.cancelAlarm,
                            child: const Text('Hủy'),
                          )
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 12,
                      right: 12,
                      bottom: 10,
                    ),
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final h = alarmTime?.hour ?? 7;
                        final m = alarmTime?.minute ?? 30;
                        try {
                          await _launchAndroidSystemAlarm(h, m);
                        } catch (_) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Không mở được ứng dụng Đồng hồ hệ thống',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: Text(
                        alarmTime == null
                            ? 'Mở Đồng hồ thật Android (07:30)'
                            : 'Mở Đồng hồ thật Android (${alarmTime.hour.toString().padLeft(2, '0')}:${alarmTime.minute.toString().padLeft(2, '0')})',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.timer),
                title: Text(
                  'Bấm giờ: ${_stopwatch.formattedTime}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                subtitle: Text(
                  _stopwatch.isRunning ? 'Đang chạy' : 'Đang tạm dừng',
                ),
                trailing: IconButton(
                  tooltip: _stopwatch.isRunning ? 'Tạm dừng' : 'Bắt đầu',
                  icon: Icon(
                    _stopwatch.isRunning ? Icons.pause : Icons.play_arrow,
                  ),
                  onPressed: _stopwatch.toggle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
