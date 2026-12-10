# Ứng Dụng Mobile Flutter — Demo Đa Tính Năng (Voice, ML Kit AI, Camera OCR & Tiện Ích)

Dự án ứng dụng di động Flutter (`phan_tran_duc_tri_2380602319`) minh họa các tính năng lập trình di động hiện đại: chuyển đổi đơn vị, điều khiển báo thức & bấm giờ bằng giọng nói đa ngôn ngữ, dịch thuật AI ngoại tuyến bằng Google ML Kit (văn bản, giọng nói, quét tài liệu OCR, camera realtime), tích hợp tiện ích cá nhân/YouTube và quản lý thông tin nhóm.

---

## Slide thuyết trình & Tài liệu đính kèm

| Tài liệu | Định dạng | Đường dẫn |
| --- | --- | --- |
| **Slide: Cảm biến rung smartphone** (9 trang) | PDF (xem trực tiếp trên GitHub) | [docs/Slide_Cam_Bien_Rung_Smartphone.pdf](docs/Slide_Cam_Bien_Rung_Smartphone.pdf) |
| **Slide: Cảm biến rung smartphone** (bản gốc chỉnh sửa) | PowerPoint (`.pptx`) | [docs/Slide_Cam_Bien_Rung_Smartphone.pptx](docs/Slide_Cam_Bien_Rung_Smartphone.pptx) |
| **Slide trên Canva** (xem trực tuyến) | Canva View Link | [Xem trên Canva](https://www.canva.com/d/IAFtDYMH9f2JEva) |
| **Tài liệu ôn tập Cảm biến rung & Camera AI** | PDF | [Tai_Lieu_On_Tap_Cam_Bien_Rung_Camera_AI.pdf](Tai_Lieu_On_Tap_Cam_Bien_Rung_Camera_AI.pdf) |

---

## Tính năng chính của ứng dụng

Ứng dụng sử dụng thanh điều hướng đáy (`BottomNavigationBar`) với **5 tab chức năng**:

### 1. Chuyển đổi (`Chuyển đổi`)
- **Nhiệt độ**: Quy đổi nhanh giữa các đơn vị nhiệt độ (°C, °F, K).
- **Đơn vị đo**: Quy đổi các đơn vị đo chiều dài thông dụng.

### 2. Đồng hồ & Điều khiển giọng nói (`Giờ & Voice`)
- **Voice đa ngôn ngữ**: Nhận diện lệnh giọng nói qua `speech_to_text` hỗ trợ **Tiếng Việt (`vi_VN`)**, **English (`en_US`)**, **日本語 (`ja_JP`)**, **한국어 (`ko_KR`)**.
  - Ví dụ lệnh tiếng Việt: *"Đặt báo thức 07:30"*, *"Báo thức 2 giờ 15 chiều"*, *"Hẹn giờ 5 giây"*, *"Bắt đầu bấm giờ"*, *"Dừng bấm giờ"*.
  - Hỗ trợ kích hoạt ứng dụng Đồng hồ hệ thống Android thông qua `android_intent_plus` (`SET_ALARM`).
- **Báo thức**: Quản lý danh sách báo thức và phát chuông (`flutter_ringtone_player` / `assets/sounds/alarm.wav`).
- **Bấm giờ**: Bắt đầu, tạm dừng, đặt lại và ghi mốc thời gian.

### 3. Dịch thuật AI & Camera OCR (`Dịch AI`)
- **Dịch văn bản ngoại tuyến**: Sử dụng `google_mlkit_translation` (tự động tải mô hình ngôn ngữ lần đầu và chạy trực tiếp trên thiết bị).
- **Dịch giọng nói**: Nhấn giữ/chạm micro để nói và dịch ngay sang ngôn ngữ đích.
- **Quét văn bản (OCR) từ ảnh & tài liệu**:
  - Chọn ảnh từ thư viện (`image_picker`), dùng ảnh mẫu có sẵn (`assets/images/sample_ocr.png`), hoặc quét tài liệu tự cắt viền (`cunning_document_scanner`).
  - Trích xuất văn bản bằng `google_mlkit_text_recognition` rồi dịch tự động.
- **Dịch Camera Realtime**: Mở luồng camera trực tiếp (`camera`), nhận diện văn bản theo thời gian thực và hiển thị bản dịch ngay trên màn hình.

### 4. Thông tin cá nhân & Video (`Cá nhân`)
- Hiển thị thông tin sinh viên, chỉnh sửa nhanh số điện thoại.
- Tác vụ hệ thống qua `url_launcher`: gọi điện (`tel:`), gửi email (`mailto:`), mở ứng dụng YouTube ngoài.
- Xem video YouTube trực tiếp trong ứng dụng (`youtube_player_flutter`).

### 5. Thông tin nhóm (`Nhóm`)
- Thẻ thành viên dạng vuốt ngang (`PageView`).
- Hỗ trợ thêm mới, chỉnh sửa thông tin và chọn ảnh đại diện từ thư viện ảnh.

---

## Hướng dẫn cài đặt & sử dụng

### Yêu cầu môi trường
- **Flutter SDK** (Dart SDK `^3.14.0` theo `pubspec.yaml`).
- **Android Studio / Android SDK** hoặc thiết bị Android thật (khuyến nghị dùng **máy thật** để trải nghiệm đầy đủ Micro, Camera Realtime, Document Scanner và Google ML Kit).
- Kết nối Internet ở lần chạy đầu tiên để tải gói thư viện và mô hình ngôn ngữ Google ML Kit.

### Các bước chạy dự án

1. **Clone repository**
   ```bash
   git clone https://github.com/DucTri2207/ung-dung-mobile.git
   cd ung-dung-mobile
   ```

2. **Cài đặt dependencies**
   ```bash
   flutter pub get
   ```

3. **Kiểm tra thiết bị kết nối**
   ```bash
   flutter devices
   ```

4. **Chạy ứng dụng**
   ```bash
   flutter run
   ```

5. **Chạy kiểm thử (Unit / Widget tests)**
   ```bash
   flutter test
   ```

### Lưu ý quyền ứng dụng (Android)
Các quyền sau đã được khai báo trong `android/app/src/main/AndroidManifest.xml` và sẽ được hệ thống hỏi khi sử dụng tính năng tương ứng:
- `CAMERA`: Dùng cho Dịch Camera Realtime và Quét tài liệu OCR.
- `RECORD_AUDIO`: Dùng cho Điều khiển báo thức bằng giọng nói và Dịch giọng nói.
- `INTERNET`: Tải mô hình ngôn ngữ ML Kit lần đầu và phát video YouTube.
- `SET_ALARM` & `WAKE_LOCK`: Đặt báo thức hệ thống và đánh thức thiết bị khi báo thức kêu.

---

## Cấu trúc thư mục

```text
.
├── docs/
│   ├── Slide_Cam_Bien_Rung_Smartphone.pdf     # Slide thuyết trình (PDF)
│   └── Slide_Cam_Bien_Rung_Smartphone.pptx    # Slide thuyết trình (PowerPoint)
├── Tai_Lieu_On_Tap_Cam_Bien_Rung_Camera_AI.pdf # Tài liệu ôn tập
├── assets/
│   ├── images/sample_ocr.png                  # Ảnh mẫu kiểm thử OCR
│   └── sounds/alarm.wav                       # Âm thanh chuông báo thức
├── images/
│   └── school.png                             # Ảnh minh họa
├── lib/
│   ├── main.dart                              # Điểm vào ứng dụng
│   ├── screens/                               # Các màn hình giao diện (5 tab & màn hình con)
│   │   ├── home_screen.dart
│   │   ├── converter_hub_screen.dart
│   │   ├── temperature_converter_screen.dart
│   │   ├── unit_converter_screen.dart
│   │   ├── clock_hub_screen.dart
│   │   ├── voice_clock_screen.dart
│   │   ├── alarm_screen.dart
│   │   ├── stopwatch_screen.dart
│   │   ├── translate_screen.dart
│   │   ├── realtime_camera_translate_screen.dart
│   │   ├── information_screen.dart
│   │   ├── youtube_video_screen.dart
│   │   └── team_info_screen.dart
│   └── utils/                                 # Logic xử lý (Alarm, Stopwatch, Speech, Parser, ML Kit)
│       ├── alarm_controller.dart
│       ├── stopwatch_controller.dart
│       ├── speech_service.dart
│       ├── voice_command_parser.dart
│       └── translation_service.dart
├── android/                                   # Cấu hình nền tảng Android
├── web/                                       # Cấu hình nền tảng Web
├── test/                                      # Kiểm thử tự động
└── pubspec.yaml                               # Khai báo thư viện & tài nguyên
```

---

## Tác giả

- **Phan Trần Đức Trí** — MSSV: `2380602319`
- Khoa Công nghệ Thông tin — HUTECH
