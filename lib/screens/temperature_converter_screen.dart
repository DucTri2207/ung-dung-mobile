import 'package:material_ui/material_ui.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/converter_screen.dart';

/// Converts temperatures bidirectionally between Celsius and Fahrenheit.
class TemperatureConverterScreen extends StatelessWidget {
  const TemperatureConverterScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return ConverterScreen(
      title: 'Chuyển đổi nhiệt độ',
      forwardLabel: '°C → °F',
      reverseLabel: '°F → °C',
      forwardInputPrompt: 'Nhập nhiệt độ (°C):',
      reverseInputPrompt: 'Nhập nhiệt độ (°F):',
      forwardHint: 'Ví dụ: 37 hoặc 36.5',
      reverseHint: 'Ví dụ: 98.6',
      forwardInputUnit: '°C',
      reverseInputUnit: '°F',
      forwardResultPrefix: 'Nhiệt độ F là:',
      reverseResultPrefix: 'Nhiệt độ C là:',
      forwardUnit: '°F',
      reverseUnit: '°C',
      forwardConvert: (celsius) => celsius * 9 / 5 + 32,
      reverseConvert: (fahrenheit) => (fahrenheit - 32) * 5 / 9,
      fractionDigits: 1,
      fabIcon: Icons.thermostat,
      minForwardInput: -273.15,
      minReverseInput: -459.67,
      minInputMessage: 'Nhiệt độ không thể thấp hơn độ không tuyệt đối',
      showAppBar: showAppBar,
    );
  }
}
