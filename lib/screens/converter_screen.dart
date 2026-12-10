import 'package:material_ui/material_ui.dart';

/// Shared two-way converter screen with clear units, validation, and alerts.
class ConverterScreen extends StatefulWidget {
  const ConverterScreen({
    super.key,
    required this.title,
    required this.forwardLabel,
    required this.reverseLabel,
    required this.forwardInputPrompt,
    required this.reverseInputPrompt,
    required this.forwardHint,
    required this.reverseHint,
    required this.forwardInputUnit,
    required this.reverseInputUnit,
    required this.forwardResultPrefix,
    required this.reverseResultPrefix,
    required this.forwardUnit,
    required this.reverseUnit,
    required this.forwardConvert,
    required this.reverseConvert,
    required this.fractionDigits,
    required this.fabIcon,
    this.minForwardInput,
    this.minReverseInput,
    this.minInputMessage,
    this.showAppBar = true,
  });

  final String title;
  final String forwardLabel;
  final String reverseLabel;
  final String forwardInputPrompt;
  final String reverseInputPrompt;
  final String forwardHint;
  final String reverseHint;
  final String forwardInputUnit;
  final String reverseInputUnit;
  final String forwardResultPrefix;
  final String reverseResultPrefix;
  final String forwardUnit;
  final String reverseUnit;
  final double Function(double) forwardConvert;
  final double Function(double) reverseConvert;
  final int fractionDigits;
  final IconData fabIcon;
  final double? minForwardInput;
  final double? minReverseInput;
  final String? minInputMessage;
  final bool showAppBar;

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isForward = true;
  String? _headlineResult;
  String? _detailResult;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showNotice(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _setValidationError(String message) {
    setState(() {
      _errorText = message;
    });
    _showNotice(message, isError: true);
  }

  void _convert() {
    FocusScope.of(context).unfocus();
    final raw = _controller.text.trim();
    if (raw.isEmpty) {
      _setValidationError('Bạn chưa nhập giá trị để chuyển đổi');
      return;
    }

    final input = double.tryParse(raw.replaceAll(',', '.'));
    if (input == null || !input.isFinite) {
      _setValidationError('Giá trị không hợp lệ, vui lòng chỉ nhập số');
      return;
    }

    final minAllowed = _isForward
        ? widget.minForwardInput
        : widget.minReverseInput;
    if (minAllowed != null && input < minAllowed) {
      _setValidationError(
        widget.minInputMessage ?? 'Giá trị nhỏ hơn giới hạn cho phép',
      );
      return;
    }

    final output = _isForward
        ? widget.forwardConvert(input)
        : widget.reverseConvert(input);
    if (!output.isFinite) {
      _setValidationError('Kết quả vượt quá giới hạn tính toán');
      return;
    }

    final inUnit = _isForward
        ? widget.forwardInputUnit
        : widget.reverseInputUnit;
    final outUnit = _isForward ? widget.forwardUnit : widget.reverseUnit;
    final prefix = _isForward
        ? widget.forwardResultPrefix
        : widget.reverseResultPrefix;
    final formattedOut = output.toStringAsFixed(widget.fractionDigits);

    setState(() {
      _errorText = null;
      _headlineResult = '$raw$inUnit = $formattedOut$outUnit';
      _detailResult = '$prefix $formattedOut$outUnit';
    });
    _showNotice('Kết quả: $raw$inUnit = $formattedOut$outUnit');
  }

  @override
  Widget build(BuildContext context) {
    final prompt = _isForward
        ? widget.forwardInputPrompt
        : widget.reverseInputPrompt;
    final hint = _isForward ? widget.forwardHint : widget.reverseHint;
    final inputUnit = _isForward
        ? widget.forwardInputUnit
        : widget.reverseInputUnit;

    return Scaffold(
      appBar: widget.showAppBar ? AppBar(title: Text(widget.title)) : null,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SegmentedButton<bool>(
              segments: [
                ButtonSegment<bool>(
                  value: true,
                  label: Text(widget.forwardLabel),
                ),
                ButtonSegment<bool>(
                  value: false,
                  label: Text(widget.reverseLabel),
                ),
              ],
              selected: {_isForward},
              onSelectionChanged: (selection) {
                setState(() {
                  _isForward = selection.first;
                  _errorText = null;
                });
              },
            ),
            const SizedBox(height: 20),
            Text(
              prompt,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              onSubmitted: (_) => _convert(),
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
              decoration: InputDecoration(
                hintText: hint,
                suffixText: inputUnit.trim(),
                errorText: _errorText,
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                suffixIcon: IconButton(
                  tooltip: 'Xóa',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    setState(() {
                      _errorText = null;
                      _headlineResult = null;
                      _detailResult = null;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      _headlineResult ?? 'Nhập số rồi bấm nút chuyển đổi',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_detailResult != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _detailResult!,
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _convert,
        icon: Icon(widget.fabIcon),
        label: const Text('Chuyển đổi'),
      ),
    );
  }
}
