import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/alarm_controller.dart';

/// Simple alarm clock screen showing live clock time, countdown, and sound controls.
class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key, this.controller, this.showAppBar = true});

  final AlarmController? controller;
  final bool showAppBar;

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  late final AlarmController _alarm;
  late final bool _ownsController;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _alarm = widget.controller ?? AlarmController();
    _alarm.addListener(_onUpdate);
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _alarm.removeListener(_onUpdate);
    if (_ownsController) _alarm.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _alarm.alarmTimeOfDay ?? TimeOfDay.now(),
    );
    if (picked != null) {
      _alarm.setAlarmTime(picked);
    }
  }

  String _formatClock(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _formatTimeOfDay(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final selected = _alarm.alarmTimeOfDay;
    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(title: const Text('Đồng hồ báo thức'))
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Giờ hiện tại: ${_formatClock(_now)}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Card(
              color: _alarm.isRinging ? Colors.orange.shade100 : null,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Icon(
                      _alarm.isRinging ? Icons.alarm_on : Icons.alarm,
                      size: 56,
                      color: _alarm.isRinging
                          ? Colors.deepOrange
                          : Colors.blueGrey,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      selected == null
                          ? 'Chưa đặt giờ báo thức'
                          : 'Báo thức: ${_formatTimeOfDay(selected)}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_alarm.isRinging)
                      const Text(
                        'Đang reo chuông báo thức!',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    else if (_alarm.isArmed)
                      Text(
                        'Còn lại: ${AlarmController.formatDuration(_alarm.remaining)}',
                        style: const TextStyle(fontSize: 18),
                      )
                    else
                      const Text('Chọn giờ hoặc hẹn nhanh để test chuông'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.access_time),
              label: const Text('Chọn giờ báo thức'),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () =>
                      _alarm.setCountdown(const Duration(seconds: 5)),
                  child: const Text('Hẹn thử 5 giây'),
                ),
                OutlinedButton(
                  onPressed: _alarm.playPreview,
                  child: const Text('Nghe thử chuông'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_alarm.isRinging)
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                onPressed: _alarm.stopRinging,
                icon: const Icon(Icons.alarm_off),
                label: const Text('Tắt chuông'),
              )
            else if (_alarm.isArmed)
              OutlinedButton.icon(
                onPressed: _alarm.cancelAlarm,
                icon: const Icon(Icons.cancel),
                label: const Text('Hủy báo thức'),
              ),
          ],
        ),
      ),
    );
  }
}
