enum VoiceAction {
  setAlarm,
  setCountdown,
  startStopwatch,
  stopStopwatch,
  resetStopwatch,
  lapStopwatch,
  stopAlarm,
  unknown,
}

/// Parsed command returned by [VoiceCommandParser.parse].
class VoiceCommand {
  const VoiceCommand({
    required this.action,
    this.hour,
    this.minute,
    this.countdown,
  });

  final VoiceAction action;
  final int? hour;
  final int? minute;
  final Duration? countdown;
}

/// Parses multilingual (VI, EN, JA, KO) voice phrases for alarm, timer, and stopwatch.
class VoiceCommandParser {
  static String normalize(String input) {
    final lower = input.toLowerCase().trim();
    const accented =
        'áàảãạăắằẳẵặâấầẩẫậđéèẻẽẹêếềểễệíìỉĩịóòỏõọôốồổỗộơớờởỡợúùủũụưứừửữựýỳỷỹỵ';
    const plain =
        'aaaaaaaaaaaaaaaaadeeeeeeeeeeeiiiiiooooooooooooooooo'
        'uuuuuuuuuuuyyyyy';
    assert(accented.length == plain.length);
    final buffer = StringBuffer();
    for (final codeUnit in lower.codeUnits) {
      final ch = String.fromCharCode(codeUnit);
      final idx = accented.indexOf(ch);
      buffer.write(idx >= 0 ? plain[idx] : ch);
    }
    return _replaceSpokenNumbers(
      buffer.toString().replaceAll(RegExp(r'\s+'), ' '),
    );
  }

  static String _replaceSpokenNumbers(String s) {
    const phrases = <String, String>{
      'nam muoi lam': '55',
      'bon muoi lam': '45',
      'ba muoi lam': '35',
      'hai muoi lam': '25',
      'muoi lam': '15',
      'hai muoi': '20',
      'ba muoi': '30',
      'bon muoi': '40',
      'nam muoi': '50',
      'muoi hai': '12',
      'muoi mot': '11',
      'muoi': '10',
      'khong': '0',
      'mot': '1',
      'hai': '2',
      'ba': '3',
      'bon': '4',
      'tu': '4',
      'nam': '5',
      'sau': '6',
      'bay': '7',
      'tam': '8',
      'chin': '9',
      'fifteen': '15',
      'twenty': '20',
      'thirty': '30',
      'forty five': '45',
      'twelve': '12',
      'eleven': '11',
      'ten': '10',
      'nine': '9',
      'eight': '8',
      'seven': '7',
      'six': '6',
      'five': '5',
      'four': '4',
      'three': '3',
      'two': '2',
      'one': '1',
    };
    var out = s;
    for (final entry in phrases.entries) {
      out = out.replaceAll(RegExp('\\b${entry.key}\\b'), entry.value);
    }
    return out;
  }

  static int _applyMeridiem(int hour, String raw, String norm) {
    final isPm =
        norm.contains('chieu') ||
        norm.contains('toi') ||
        RegExp(r'\bp\.?m\.?\b').hasMatch(norm) ||
        raw.contains('午後') ||
        raw.contains('오후');
    final isAm =
        norm.contains('sang') ||
        RegExp(r'\ba\.?m\.?\b').hasMatch(norm) ||
        raw.contains('午前') ||
        raw.contains('오전');
    if (isPm && hour >= 1 && hour < 12) return hour + 12;
    if (isAm && hour == 12) return 0;
    return hour;
  }

  static VoiceCommand parse(String raw) {
    final text = normalize(raw);
    if (text.isEmpty) {
      return const VoiceCommand(action: VoiceAction.unknown);
    }

    if (text.contains('tat chuong') ||
        text.contains('tat bao thuc') ||
        text.contains('stop alarm') ||
        text.contains('dismiss alarm') ||
        raw.contains('アラーム停止') ||
        raw.contains('알람 꺼')) {
      return const VoiceCommand(action: VoiceAction.stopAlarm);
    }

    final mentionsStopwatch =
        text.contains('bam gio') ||
        text.contains('stopwatch') ||
        raw.contains('ストップウォッチ') ||
        raw.contains('스톱워치');

    if (mentionsStopwatch) {
      if (text.contains('dat lai') ||
          text.contains('reset') ||
          text.contains('xoa') ||
          raw.contains('リセット') ||
          raw.contains('초기화')) {
        return const VoiceCommand(action: VoiceAction.resetStopwatch);
      }
      if (text.contains('dung') ||
          text.contains('ngung') ||
          text.contains('stop') ||
          text.contains('pause') ||
          raw.contains('停止') ||
          raw.contains('정지')) {
        return const VoiceCommand(action: VoiceAction.stopStopwatch);
      }
      if (text.contains('vong') ||
          text.contains('lap') ||
          raw.contains('ラップ') ||
          raw.contains('랩')) {
        return const VoiceCommand(action: VoiceAction.lapStopwatch);
      }
      if (text.contains('bat dau') ||
          text.contains('tiep tuc') ||
          text.contains('chay') ||
          text.contains('mo') ||
          text.contains('start') ||
          text.contains('resume') ||
          raw.contains('開始') ||
          raw.contains('시작') ||
          text == 'bam gio' ||
          text == 'stopwatch') {
        return const VoiceCommand(action: VoiceAction.startStopwatch);
      }
    }

    if (text == 'bat dau' || text == 'start') {
      return const VoiceCommand(action: VoiceAction.startStopwatch);
    }
    if (text == 'tam dung' || text == 'dung' || text == 'stop') {
      return const VoiceCommand(action: VoiceAction.stopStopwatch);
    }
    if (text == 'dat lai' || text == 'reset') {
      return const VoiceCommand(action: VoiceAction.resetStopwatch);
    }
    if (text == 'vong' ||
        text == 'bam vong' ||
        text == 'luu vong' ||
        text == 'lap') {
      return const VoiceCommand(action: VoiceAction.lapStopwatch);
    }

    // 1. Match explicit clock markers: "7 gio 30", "7 gio ruoi", "14h05", "06:45", "7時30分", "7시 30분".
    final explicitTime = RegExp(
      r'(\d{1,2})\s*(?:gio|h|:|時|시)\s*(?:(ruoi|반|半)|(\d{1,2}))?',
    ).firstMatch(text);
    if (explicitTime != null) {
      final rawHour = int.tryParse(explicitTime.group(1)!);
      final isHalf =
          explicitTime.group(2) != null ||
          raw.contains('半') ||
          raw.contains('반');
      final minute = isHalf
          ? 30
          : int.tryParse(explicitTime.group(3) ?? '0');
      if (rawHour != null &&
          minute != null &&
          rawHour >= 0 &&
          rawHour <= 23 &&
          minute >= 0 &&
          minute <= 59) {
        final hour = _applyMeridiem(rawHour, raw, text);
        return VoiceCommand(
          action: VoiceAction.setAlarm,
          hour: hour,
          minute: minute,
        );
      }
    }

    // 2. Match English spoken time like "set alarm for 7 30 pm" or "wake me up at 8 am".
    final enTime = RegExp(
      r'(?:alarm|wake(?:\s+me)?(?:\s+up)?)(?:\s+(?:for|at))?\s+(\d{1,2})(?:\s+(\d{1,2}))?(?:\s*(a\.?m\.?|p\.?m\.?))?\b',
    ).firstMatch(text);
    if (enTime != null) {
      final rawHour = int.tryParse(enTime.group(1)!);
      final minute = int.tryParse(enTime.group(2) ?? '0');
      if (rawHour != null &&
          minute != null &&
          rawHour >= 0 &&
          rawHour <= 23 &&
          minute >= 0 &&
          minute <= 59) {
        final hour = _applyMeridiem(rawHour, raw, text);
        return VoiceCommand(
          action: VoiceAction.setAlarm,
          hour: hour,
          minute: minute,
        );
      }
    }

    // 3. Match countdown durations: "10 giay", "2 phut", "15 seconds", "10秒", "10초".
    final secMatch = RegExp(
      r'(\d+)\s*(?:giay|sec|second|seconds|秒|초)',
    ).firstMatch(text);
    final minMatch = RegExp(
      r'(\d+)\s*(?:phut|min|minute|minutes|分|분)',
    ).firstMatch(text);
    if (secMatch != null || minMatch != null) {
      final minutes = minMatch != null ? int.parse(minMatch.group(1)!) : 0;
      final seconds = secMatch != null ? int.parse(secMatch.group(1)!) : 0;
      final duration = Duration(minutes: minutes, seconds: seconds);
      if (duration > Duration.zero) {
        return VoiceCommand(
          action: VoiceAction.setCountdown,
          countdown: duration,
        );
      }
    }

    return const VoiceCommand(action: VoiceAction.unknown);
  }
}
