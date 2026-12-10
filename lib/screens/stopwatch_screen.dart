import 'package:material_ui/material_ui.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/stopwatch_controller.dart';

/// Simple stopwatch screen with Start/Pause, Lap, and Reset controls.
class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({super.key, this.controller, this.showAppBar = true});

  final StopwatchController? controller;
  final bool showAppBar;

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen> {
  late final StopwatchController _stopwatch;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _stopwatch = widget.controller ?? StopwatchController();
    _stopwatch.addListener(_onUpdate);
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _stopwatch.removeListener(_onUpdate);
    if (_ownsController) _stopwatch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final laps = _stopwatch.laps;
    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(title: const Text('Đồng hồ bấm giờ'))
          : null,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Text(
              _stopwatch.formattedTime,
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: _stopwatch.toggle,
                  icon: Icon(
                    _stopwatch.isRunning ? Icons.pause : Icons.play_arrow,
                  ),
                  label: Text(_stopwatch.isRunning ? 'Tạm dừng' : 'Bắt đầu'),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _stopwatch.elapsed > Duration.zero
                      ? _stopwatch.lap
                      : null,
                  icon: const Icon(Icons.flag),
                  label: const Text('Lưu vòng'),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _stopwatch.elapsed > Duration.zero || laps.isNotEmpty
                      ? _stopwatch.reset
                      : null,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Đặt lại'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            Expanded(
              child: laps.isEmpty
                  ? const Center(child: Text('Chưa có mốc vòng nào'))
                  : ListView.builder(
                      itemCount: laps.length,
                      itemBuilder: (context, index) {
                        final lapNumber = laps.length - index;
                        return ListTile(
                          leading: Text('Vòng $lapNumber'),
                          trailing: Text(
                            laps[index],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
