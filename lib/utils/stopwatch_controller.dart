import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// Shared stopwatch state controller supporting start, pause, lap, and reset.
class StopwatchController extends ChangeNotifier {
  final Stopwatch _stopwatch = Stopwatch();
  final List<String> _laps = [];
  Timer? _timer;

  bool get isRunning => _stopwatch.isRunning;
  Duration get elapsed => _stopwatch.elapsed;
  List<String> get laps => List.unmodifiable(_laps);

  String get formattedTime => formatElapsed(_stopwatch.elapsed);

  static String formatElapsed(Duration d) {
    final minutes = d.inMinutes.toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    final centiseconds = ((d.inMilliseconds % 1000) ~/ 10).toString().padLeft(
      2,
      '0',
    );
    return '$minutes:$seconds.$centiseconds';
  }

  void start() {
    if (_stopwatch.isRunning) return;
    _stopwatch.start();
    _timer ??= Timer.periodic(const Duration(milliseconds: 50), (_) {
      notifyListeners();
    });
    notifyListeners();
  }

  void pause() {
    if (!_stopwatch.isRunning) return;
    _stopwatch.stop();
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  void toggle() {
    if (_stopwatch.isRunning) {
      pause();
    } else {
      start();
    }
  }

  void lap() {
    if (_stopwatch.elapsed == Duration.zero) return;
    _laps.insert(0, formattedTime);
    notifyListeners();
  }

  void reset() {
    _stopwatch.stop();
    _stopwatch.reset();
    _timer?.cancel();
    _timer = null;
    _laps.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
