import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phan_tran_duc_tri_2380602319/main.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/alarm_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/information_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/stopwatch_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/team_info_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/translate_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/voice_clock_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/youtube_video_screen.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/alarm_controller.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/stopwatch_controller.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/translation_service.dart';
import 'package:phan_tran_duc_tri_2380602319/utils/voice_command_parser.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

void main() {
  testWidgets('Req 1: BottomNavigationBar switches across all 5 tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Ứng dụng chuyển đổi'), findsOneWidget);

    await tester.tap(find.text('Giờ & Voice'));
    await tester.pump();
    expect(find.text('Báo Thức & Giờ (Voice)'), findsOneWidget);

    await tester.tap(find.text('Dịch AI'));
    await tester.pump();
    expect(find.text('Dịch Thuật ML Kit (AI)'), findsOneWidget);

    await tester.tap(find.text('Cá nhân'));
    await tester.pump();
    expect(find.text('Thông Tin Cá Nhân'), findsOneWidget);
    expect(find.text('Phan Trần Đức Trí'), findsOneWidget);

    await tester.tap(find.text('Nhóm'));
    await tester.pump();
    expect(find.text('Thông Tin Nhóm'), findsOneWidget);
  });

  testWidgets('Req 2: InformationScreen launches tel:, mailto:, and YouTube', (
    WidgetTester tester,
  ) async {
    final launchedUris = <Uri>[];
    final launchedModes = <LaunchMode>[];

    await tester.pumpWidget(
      MaterialApp(
        home: InformationScreen(
          onLaunchUrl: (uri, {mode = LaunchMode.platformDefault}) async {
            launchedUris.add(uri);
            launchedModes.add(mode);
            return true;
          },
        ),
      ),
    );

    expect(find.text('Phan Trần Đức Trí'), findsOneWidget);

    // Tap phone card -> tel:0356781111
    await tester.tap(find.text('0356 781 111'));
    await tester.pump();
    expect(launchedUris.last.toString(), 'tel:0356781111');

    // Edit phone number and dial again
    await tester.tap(find.byIcon(Icons.edit));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0912 345 678');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.text('0912 345 678'), findsOneWidget);

    await tester.tap(find.text('0912 345 678'));
    await tester.pump();
    expect(launchedUris.last.toString(), 'tel:0912345678');

    // Tap email card -> mailto:
    await tester.tap(find.text('phantranductri@hutech.edu.vn'));
    await tester.pump();
    expect(launchedUris.last.scheme, 'mailto');
    expect(launchedUris.last.path, 'phantranductri@hutech.edu.vn');

    // Tap YouTube button -> externalApplication
    await tester.ensureVisible(find.text('Mở App YouTube (url_launcher)'));
    await tester.tap(find.text('Mở App YouTube (url_launcher)'));
    await tester.pump();
    expect(launchedUris.last.host, 'www.youtube.com');
    expect(launchedModes.last, LaunchMode.externalApplication);
  });

  test('Req 3: VoiceCommandParser supports VI, EN, JA, KO clock commands', () {
    final vi = VoiceCommandParser.parse('báo thức 2 giờ 15 chiều');
    expect(vi.action, VoiceAction.setAlarm);
    expect(vi.hour, 14);
    expect(vi.minute, 15);

    final enAm = VoiceCommandParser.parse('Set alarm for 6 45 am');
    expect(enAm.action, VoiceAction.setAlarm);
    expect(enAm.hour, 6);
    expect(enAm.minute, 45);

    final enPm = VoiceCommandParser.parse('Wake me up at 7 30 pm');
    expect(enPm.action, VoiceAction.setAlarm);
    expect(enPm.hour, 19);
    expect(enPm.minute, 30);

    final ja = VoiceCommandParser.parse('午後2時15分 アラーム');
    expect(ja.action, VoiceAction.setAlarm);
    expect(ja.hour, 14);
    expect(ja.minute, 15);

    final ko = VoiceCommandParser.parse('오후 2시 15분 알람');
    expect(ko.action, VoiceAction.setAlarm);
    expect(ko.hour, 14);
    expect(ko.minute, 15);

    final timer = VoiceCommandParser.parse('Timer 15 seconds');
    expect(timer.action, VoiceAction.setCountdown);
    expect(timer.countdown, const Duration(seconds: 15));

    final spokenVi = VoiceCommandParser.parse('đặt báo thức bảy giờ rưỡi sáng');
    expect(spokenVi.action, VoiceAction.setAlarm);
    expect(spokenVi.hour, 7);
    expect(spokenVi.minute, 30);
  });

  testWidgets('Req 3: VoiceClockScreen triggers Android system alarm intent', (
    WidgetTester tester,
  ) async {
    int? openedHour;
    int? openedMinute;
    final alarm = AlarmController(
      onStartSound: () async {},
      onStopSound: () async {},
    );
    final stopwatch = StopwatchController();

    await tester.pumpWidget(
      MaterialApp(
        home: VoiceClockScreen(
          alarmController: alarm,
          stopwatchController: stopwatch,
          onOpenSystemAlarm: (h, m, _) async {
            openedHour = h;
            openedMinute = m;
          },
        ),
      ),
    );

    // Switch to English and enable Android system clock sync
    await tester.tap(find.text('English'));
    await tester.pump();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    await tester.tap(find.text('Wake me up at 7 30 pm'));
    await tester.pump();

    expect(alarm.alarmTimeOfDay, const TimeOfDay(hour: 19, minute: 30));
    expect(openedHour, 19);
    expect(openedMinute, 30);

    alarm.dispose();
    stopwatch.dispose();
  });

  testWidgets('Req 4: TranslateScreen translates text via TranslationService', (
    WidgetTester tester,
  ) async {
    final mockService = TranslationService(
      customTranslate: (text, src, tgt) async => 'Xin chào HUTECH ($text)',
    );

    await tester.pumpWidget(
      MaterialApp(home: TranslateScreen(service: mockService)),
    );

    await tester.enterText(find.byType(TextField), 'Hello HUTECH');
    await tester.tap(find.text('Dịch Text'));
    await tester.pumpAndSettle();

    expect(find.text('Xin chào HUTECH (Hello HUTECH)'), findsOneWidget);
  });

  testWidgets('Req 6: TeamInfoScreen swipes across members in PageView', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TeamInfoScreen()));

    expect(find.textContaining('(1/3)'), findsOneWidget);
    expect(find.text('Phan Trần Đức Trí'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('(2/3)'), findsOneWidget);
    expect(find.text('Thành viên 2'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('(3/3)'), findsOneWidget);
    expect(find.text('Thành viên 3'), findsOneWidget);
  });

  testWidgets('Converters, Alarm, Stopwatch, and YouTube validation stay intact', (
    WidgetTester tester,
  ) async {
    expect(
      YoutubePlayerController.convertUrlToId('https://youtu.be/fq4N0hgOWzU'),
      'fq4N0hgOWzU',
    );

    await tester.pumpWidget(const MaterialApp(home: YoutubeVideoScreen()));
    await tester.tap(find.text('Xem video'));
    await tester.pump();
    expect(find.text('Vui lòng nhập link YouTube'), findsOneWidget);

    var startCount = 0;
    final alarm = AlarmController(
      onStartSound: () async => startCount++,
      onStopSound: () async {},
    );
    await tester.pumpWidget(MaterialApp(home: AlarmScreen(controller: alarm)));
    await tester.tap(find.text('Nghe thử chuông'));
    await tester.pump();
    expect(startCount, 1);
    alarm.dispose();

    final sw = StopwatchController();
    await tester.pumpWidget(MaterialApp(home: StopwatchScreen(controller: sw)));
    await tester.tap(find.text('Bắt đầu'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(sw.isRunning, isTrue);
    sw.dispose();
  });
}
