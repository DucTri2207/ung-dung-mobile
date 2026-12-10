import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:material_ui/material_ui.dart';

/// Manages time-of-day or countdown alarms with looping alarm ringtone playback.
class AlarmController extends ChangeNotifier {
  AlarmController({this.onStartSound, this.onStopSound});

  final Future<void> Function()? onStartSound;
  final Future<void> Function()? onStopSound;

  final FlutterRingtonePlayer _ringtone = FlutterRingtonePlayer();
  Timer? _tickTimer;
  DateTime? _targetTime;
  Duration _remaining = Duration.zero;
  TimeOfDay? _alarmTimeOfDay;
  bool _isArmed = false;
  bool _isRinging = false;

  TimeOfDay? get alarmTimeOfDay => _alarmTimeOfDay;
  Duration get remaining => _remaining;
  bool get isArmed => _isArmed;
  bool get isRinging => _isRinging;

  void setAlarmTime(TimeOfDay time, {DateTime? now}) {
    final current = now ?? DateTime.now();
    var target = DateTime(
      current.year,
      current.month,
      current.day,
      time.hour,
      time.minute,
    );
    if (!target.isAfter(current)) {
      target = target.add(const Duration(days: 1));
    }
    _alarmTimeOfDay = time;
    _startSchedule(target, current);
  }

  void setCountdown(Duration duration, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final safeDuration = duration <= Duration.zero
        ? const Duration(seconds: 1)
        : duration;
    final target = current.add(safeDuration);
    _alarmTimeOfDay = TimeOfDay(hour: target.hour, minute: target.minute);
    _startSchedule(target, current);
  }

  void _startSchedule(DateTime target, DateTime current) {
    _tickTimer?.cancel();
    stopRinging(notify: false);
    _targetTime = target;
    _remaining = target.difference(current);
    _isArmed = true;
    notifyListeners();

    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final diff = _targetTime!.difference(DateTime.now());
      if (diff <= Duration.zero) {
        _remaining = Duration.zero;
        _isArmed = false;
        _tickTimer?.cancel();
        _triggerRing();
      } else {
        _remaining = diff;
        notifyListeners();
      }
    });
  }

  Future<void> playPreview() async {
    await _triggerRing();
  }

  Future<void> _triggerRing() async {
    _isRinging = true;
    notifyListeners();
    try {
      if (onStartSound != null) {
        await onStartSound!();
      } else {
        await HapticFeedback.vibrate();
        await _ringtone.play(
          fromAsset: 'assets/sounds/alarm.wav',
          looping: true,
          volume: 1.0,
          asAlarm: true,
        );
      }
    } catch (_) {
      try {
        await _ringtone.playAlarm(looping: true, volume: 1.0, asAlarm: true);
      } catch (_) {}
    }
  }

  Future<void> stopRinging({bool notify = true}) async {
    _isRinging = false;
    try {
      if (onStopSound != null) {
        await onStopSound!();
      } else {
        await _ringtone.stop();
      }
    } catch (_) {}
    if (notify) notifyListeners();
  }

  void cancelAlarm() {
    _tickTimer?.cancel();
    _isArmed = false;
    _remaining = Duration.zero;
    _targetTime = null;
    stopRinging();
  }

  static String formatDuration(Duration d) {
    final total = d.inSeconds < 0 ? 0 : d.inSeconds;
    final h = (total ~/ 3600).toString().padLeft(2, '0');
    final m = ((total % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    try {
      _ringtone.stop();
    } catch (_) {}
    super.dispose();
  }
}
