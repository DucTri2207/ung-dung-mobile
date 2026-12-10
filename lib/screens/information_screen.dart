import 'package:material_ui/material_ui.dart';
import 'package:phan_tran_duc_tri_2380602319/screens/youtube_video_screen.dart';
import 'package:url_launcher/url_launcher.dart';

typedef UrlLaunchCallback =
    Future<bool> Function(Uri uri, {LaunchMode mode});

/// Personal profile screen with dialer (`tel:`), email (`mailto:`), and YouTube actions.
class InformationScreen extends StatefulWidget {
  const InformationScreen({super.key, this.onLaunchUrl});

  final UrlLaunchCallback? onLaunchUrl;

  @override
  State<InformationScreen> createState() => _InformationScreenState();
}

class _InformationScreenState extends State<InformationScreen> {
  String _phone = '0356 781 111';
  final String _email = 'phantranductri@hutech.edu.vn';

  Future<void> _openUri(
    Uri uri, {
    LaunchMode mode = LaunchMode.platformDefault,
    required String errorMessage,
  }) async {
    try {
      final launcher =
          widget.onLaunchUrl ??
          (Uri u, {LaunchMode mode = LaunchMode.platformDefault}) =>
              launchUrl(u, mode: mode);
      final ok = await launcher(uri, mode: mode);
      if (!ok && mounted) {
        _showSnack(errorMessage, isError: true);
      }
    } catch (_) {
      if (mounted) {
        _showSnack(errorMessage, isError: true);
      }
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade700 : Colors.teal.shade700,
        ),
      );
  }

  Future<void> _callPhone() async {
    final digits = _phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isEmpty) {
      _showSnack('Số điện thoại không hợp lệ', isError: true);
      return;
    }
    await _openUri(
      Uri(scheme: 'tel', path: digits),
      errorMessage: 'Không mở được ứng dụng Điện thoại trên thiết bị này',
    );
  }

  Future<void> _sendEmail() async {
    await _openUri(
      Uri(
        scheme: 'mailto',
        path: _email,
        queryParameters: const {'subject': 'Liên hệ Bài Tập Vận Dụng 3'},
      ),
      errorMessage: 'Không mở được ứng dụng Email trên thiết bị này',
    );
  }

  Future<void> _openYoutubeApp() async {
    await _openUri(
      Uri.parse('https://www.youtube.com'),
      mode: LaunchMode.externalApplication,
      errorMessage: 'Không mở được ứng dụng YouTube',
    );
  }

  Future<void> _editPhoneDialog() async {
    var draft = _phone;
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cập nhật số điện thoại'),
        content: TextFormField(
          initialValue: _phone,
          keyboardType: TextInputType.phone,
          onChanged: (v) => draft = v,
          decoration: const InputDecoration(
            labelText: 'Số điện thoại',
            hintText: 'Ví dụ: 0901 234 567',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, draft.trim()),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    if (updated != null && updated.isNotEmpty) {
      setState(() => _phone = updated);
      _showSnack('Đã cập nhật SĐT: $updated');
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc muốn đăng xuất khỏi tài khoản này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      _showSnack('Đã đăng xuất thành công');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey.shade50,
      appBar: AppBar(
        title: const Text('Thông Tin Cá Nhân'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: Colors.teal, width: 3),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.network(
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS8H_p02k_i3Fk2i52o-ADBb2P5-L390hxX-A&s',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        Image.asset('images/school.png', fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 14.0),
                const Text(
                  'Phan Trần Đức Trí',
                  style: TextStyle(
                    fontSize: 26.0,
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'MSSV: 2380602319 • Khoa: Công Nghệ Thông Tin',
                  style: TextStyle(
                    color: Colors.teal.shade700,
                    fontSize: 16.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(
                  height: 22.0,
                  width: 260.0,
                  child: Divider(color: Colors.teal.shade200, thickness: 1),
                ),
                InfoCard(
                  text: _phone,
                  subtitle: 'Chạm để mở ứng dụng Điện thoại',
                  icon: Icons.phone,
                  onPressed: _callPhone,
                  trailing: IconButton(
                    tooltip: 'Đổi số điện thoại',
                    icon: const Icon(Icons.edit, color: Colors.teal),
                    onPressed: _editPhoneDialog,
                  ),
                ),
                InfoCard(
                  text: _email,
                  subtitle: 'Chạm để gửi Email',
                  icon: Icons.email,
                  onPressed: _sendEmail,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 25.0,
                    vertical: 8.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        onPressed: _openYoutubeApp,
                        icon: const Icon(Icons.smart_display),
                        label: const Text('Mở App YouTube (url_launcher)'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const YoutubeVideoScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.ondemand_video),
                        label: const Text('Xem link YouTube ngay trong App'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18.0),
                ElevatedButton.icon(
                  onPressed: _confirmLogout,
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: const Text(
                    'Đăng Xuất',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable contact card widget for phone and email actions.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.text,
    required this.icon,
    required this.onPressed,
    this.subtitle,
    this.trailing,
  });

  final String text;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onPressed;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 25.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        onTap: onPressed,
        leading: Icon(icon, color: Colors.teal),
        title: Text(
          text,
          style: TextStyle(
            color: Colors.teal.shade900,
            fontSize: 17.0,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: subtitle != null ? Text(subtitle!) : null,
        trailing:
            trailing ??
            const Icon(Icons.arrow_forward_ios, color: Colors.teal, size: 16),
      ),
    );
  }
}
