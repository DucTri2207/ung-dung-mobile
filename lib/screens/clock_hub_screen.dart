import 'package:material_ui/material_ui.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/alarm_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/stopwatch_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/voice_clock_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/alarm_controller.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/stopwatch_controller.dart';

/// Combined Clock tab containing Multilingual Voice Alarm, Ringing Alarm, and Stopwatch.
class ClockHubScreen extends StatelessWidget {
  const ClockHubScreen({
    super.key,
    required this.alarmController,
    required this.stopwatchController,
  });

  final AlarmController alarmController;
  final StopwatchController stopwatchController;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Báo Thức & Giờ (Voice)'),
          centerTitle: true,
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.mic), text: 'Voice'),
              Tab(icon: Icon(Icons.alarm), text: 'Báo thức'),
              Tab(icon: Icon(Icons.timer), text: 'Bấm giờ'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            VoiceClockScreen(
              alarmController: alarmController,
              stopwatchController: stopwatchController,
              showAppBar: false,
            ),
            AlarmScreen(controller: alarmController, showAppBar: false),
            StopwatchScreen(controller: stopwatchController, showAppBar: false),
          ],
        ),
      ),
    );
  }
}
