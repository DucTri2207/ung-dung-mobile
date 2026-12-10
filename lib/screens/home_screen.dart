import 'package:material_ui/material_ui.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/clock_hub_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/converter_hub_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/information_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/team_info_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/translate_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/alarm_controller.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/stopwatch_controller.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/translation_service.dart';

/// Main application shell switching across 5 tabs via BottomNavigationBar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.translationService});

  final TranslationService? translationService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final AlarmController _alarmController = AlarmController();
  final StopwatchController _stopwatchController = StopwatchController();

  @override
  void dispose() {
    _alarmController.dispose();
    _stopwatchController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const ConverterHubScreen(),
      ClockHubScreen(
        alarmController: _alarmController,
        stopwatchController: _stopwatchController,
      ),
      TranslateScreen(service: widget.translationService),
      const InformationScreen(),
      const TeamInfoScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey.shade600,
        onTap: _onItemTapped,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz),
            label: 'Chuyển đổi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.alarm),
            label: 'Giờ & Voice',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.translate),
            label: 'Dịch AI',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Cá nhân',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.groups),
            label: 'Nhóm',
          ),
        ],
      ),
    );
  }
}
