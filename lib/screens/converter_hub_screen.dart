import 'package:material_ui/material_ui.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/temperature_converter_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/unit_converter_screen.dart';

/// Combined converter tab hosting Temperature and Length unit converters.
class ConverterHubScreen extends StatelessWidget {
  const ConverterHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ứng dụng chuyển đổi'),
          centerTitle: true,
          backgroundColor: Colors.deepOrange,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.thermostat), text: 'Nhiệt độ'),
              Tab(icon: Icon(Icons.straighten), text: 'Đơn vị đo'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            TemperatureConverterScreen(showAppBar: false),
            UnitConverterScreen(showAppBar: false),
          ],
        ),
      ),
    );
  }
}
