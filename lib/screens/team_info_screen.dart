import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class TeamMember {
  TeamMember({
    required this.name,
    required this.studentId,
    required this.role,
    required this.phone,
    required this.email,
    this.avatarUrl,
    this.localImagePath,
  });

  String name;
  String studentId;
  String role;
  String phone;
  String email;
  String? avatarUrl;
  String? localImagePath;
}

/// Swipeable team member showcase using PageView (Requirement 6).
class TeamInfoScreen extends StatefulWidget {
  const TeamInfoScreen({super.key});

  @override
  State<TeamInfoScreen> createState() => _TeamInfoScreenState();
}

class _TeamInfoScreenState extends State<TeamInfoScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.9);
  final ImagePicker _picker = ImagePicker();
  int _currentPage = 0;

  final List<TeamMember> _members = [
    TeamMember(
      name: 'Phan Trần Đức Trí',
      studentId: '2380602319',
      role: 'Nhóm trưởng • Lập trình Mobile',
      phone: '0356 781 111',
      email: 'phantranductri@hutech.edu.vn',
      avatarUrl:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS8H_p02k_i3Fk2i52o-ADBb2P5-L390hxX-A&s',
    ),
    TeamMember(
      name: 'Thành viên 2',
      studentId: '2380600002',
      role: 'Thành viên • Thiết kế UI & Kiểm thử',
      phone: '0901 234 567',
      email: 'thanhvien2@hutech.edu.vn',
    ),
    TeamMember(
      name: 'Thành viên 3',
      studentId: '2380600003',
      role: 'Thành viên • Tích hợp ML Kit & Voice',
      phone: '0909 888 999',
      email: 'thanhvien3@hutech.edu.vn',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openMemberDialog({TeamMember? existing}) async {
    var name = existing?.name ?? '';
    var studentId = existing?.studentId ?? '';
    var role = existing?.role ?? 'Thành viên • Khoa CNTT';
    var phone = existing?.phone ?? '';
    var email = existing?.email ?? '';
    String? pickedPath = existing?.localImagePath;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(
            existing == null ? 'Thêm thành viên mới' : 'Chỉnh sửa thành viên',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final img = await _picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (img != null) {
                      setModalState(() => pickedPath = img.path);
                    }
                  },
                  icon: const Icon(Icons.photo),
                  label: Text(
                    pickedPath == null
                        ? 'Chọn ảnh đại diện từ máy'
                        : 'Đã chọn ảnh mới',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  initialValue: name,
                  onChanged: (v) => name = v,
                  decoration: const InputDecoration(labelText: 'Họ và tên'),
                ),
                TextFormField(
                  initialValue: studentId,
                  onChanged: (v) => studentId = v,
                  decoration: const InputDecoration(labelText: 'MSSV'),
                ),
                TextFormField(
                  initialValue: role,
                  onChanged: (v) => role = v,
                  decoration: const InputDecoration(labelText: 'Vai trò'),
                ),
                TextFormField(
                  initialValue: phone,
                  onChanged: (v) => phone = v,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Số điện thoại'),
                ),
                TextFormField(
                  initialValue: email,
                  onChanged: (v) => email = v,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && name.trim().isNotEmpty) {
      setState(() {
        if (existing != null) {
          existing
            ..name = name.trim()
            ..studentId = studentId.trim()
            ..role = role.trim()
            ..phone = phone.trim()
            ..email = email.trim()
            ..localImagePath = pickedPath;
        } else {
          _members.add(
            TeamMember(
              name: name.trim(),
              studentId: studentId.trim(),
              role: role.trim(),
              phone: phone.trim(),
              email: email.trim(),
              localImagePath: pickedPath,
            ),
          );
          _currentPage = _members.length - 1;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_pageController.hasClients) {
              _pageController.animateToPage(
                _currentPage,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
          });
        }
      });
    }
  }

  Widget _buildAvatar(TeamMember m) {
    Widget child;
    if (m.localImagePath != null && File(m.localImagePath!).existsSync()) {
      child = Image.file(File(m.localImagePath!), fit: BoxFit.cover);
    } else if (m.avatarUrl != null) {
      child = Image.network(
        m.avatarUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            Image.asset('images/school.png', fit: BoxFit.cover),
      );
    } else {
      child = Image.asset('images/school.png', fit: BoxFit.cover);
    }

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.teal, width: 3),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey.shade50,
      appBar: AppBar(
        title: const Text('Thông Tin Nhóm'),
        centerTitle: true,
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Sửa thành viên hiện tại',
            icon: const Icon(Icons.edit),
            onPressed: () =>
                _openMemberDialog(existing: _members[_currentPage]),
          ),
          IconButton(
            tooltip: 'Thêm thành viên',
            icon: const Icon(Icons.person_add),
            onPressed: () => _openMemberDialog(),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          Text(
            'Lướt sang trái / phải để xem thành viên (${_currentPage + 1}/${_members.length})',
            style: TextStyle(
              color: Colors.teal.shade900,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _members.length,
              onPageChanged: (idx) => setState(() => _currentPage = idx),
              itemBuilder: (context, index) {
                final m = _members[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.0,
                    vertical: 8.0,
                  ),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildAvatar(m),
                          const SizedBox(height: 16),
                          Text(
                            m.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Chip(
                            label: Text('MSSV: ${m.studentId}'),
                            backgroundColor: Colors.teal.shade50,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            m.role,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.teal.shade800,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          const Text('Khoa: Công Nghệ Thông Tin - HUTECH'),
                          const Divider(height: 28),
                          ListTile(
                            leading: const Icon(
                              Icons.phone,
                              color: Colors.teal,
                            ),
                            title: Text(m.phone),
                            trailing: const Icon(Icons.call, size: 20),
                            onTap: () {
                              final digits = m.phone.replaceAll(
                                RegExp(r'[^0-9+]'),
                                '',
                              );
                              if (digits.isNotEmpty) {
                                launchUrl(Uri(scheme: 'tel', path: digits));
                              }
                            },
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.email,
                              color: Colors.teal,
                            ),
                            title: Text(m.email),
                            onTap: () {
                              if (m.email.isNotEmpty) {
                                launchUrl(Uri(scheme: 'mailto', path: m.email));
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _members.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == i ? 24 : 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: _currentPage == i
                          ? Colors.teal
                          : Colors.teal.shade200,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
