import 'package:material_ui/material_ui.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/converter_screen.dart';

/// Converts lengths bidirectionally between meters and feet.
class UnitConverterScreen extends StatelessWidget {
  const UnitConverterScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  static const double _feetPerMeter = 3.28084;

  @override
  Widget build(BuildContext context) {
    return ConverterScreen(
      title: 'Chuyển đổi đơn vị đo',
      forwardLabel: 'Mét → Feet',
      reverseLabel: 'Feet → Mét',
      forwardInputPrompt: 'Nhập độ dài (m):',
      reverseInputPrompt: 'Nhập độ dài (ft):',
      forwardHint: 'Ví dụ: 10',
      reverseHint: 'Ví dụ: 32.8',
      forwardInputUnit: ' m',
      reverseInputUnit: ' ft',
      forwardResultPrefix: 'Giá trị đổi sang feet là:',
      reverseResultPrefix: 'Giá trị đổi sang mét là:',
      forwardUnit: ' ft',
      reverseUnit: ' m',
      forwardConvert: (meters) => meters * _feetPerMeter,
      reverseConvert: (feet) => feet / _feetPerMeter,
      fractionDigits: 2,
      fabIcon: Icons.swap_horiz,
      minForwardInput: 0,
      minReverseInput: 0,
      minInputMessage: 'Độ dài không thể là số âm',
      showAppBar: showAppBar,
    );
  }
}
