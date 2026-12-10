import 'package:material_ui/material_ui.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

/// Simple YouTube player screen that loads and plays any pasted YouTube link.
class YoutubeVideoScreen extends StatefulWidget {
  const YoutubeVideoScreen({super.key});

  @override
  State<YoutubeVideoScreen> createState() => _YoutubeVideoScreenState();
}

class _YoutubeVideoScreenState extends State<YoutubeVideoScreen> {
  static const String _sampleUrl = 'https://www.youtube.com/watch?v=fq4N0hgOWzU';

  final TextEditingController _urlController = TextEditingController();
  YoutubePlayerController? _playerController;
  String? _currentVideoId;
  String? _errorText;

  @override
  void dispose() {
    _urlController.dispose();
    _playerController?.close();
    super.dispose();
  }

  void _loadFromInput() {
    FocusScope.of(context).unfocus();
    final raw = _urlController.text.trim();
    if (raw.isEmpty) {
      setState(() => _errorText = 'Vui lòng nhập link YouTube');
      return;
    }

    final videoId = YoutubePlayerController.convertUrlToId(raw);
    if (videoId == null) {
      setState(
        () => _errorText =
            'Link YouTube không hợp lệ (ví dụ: https://youtu.be/...)',
      );
      return;
    }

    if (_playerController == null) {
      _playerController = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        autoPlay: true,
        params: const YoutubePlayerParams(
          showControls: true,
          showFullscreenButton: true,
        ),
      );
    } else {
      _playerController!.loadVideoById(videoId: videoId);
    }

    setState(() {
      _errorText = null;
      _currentVideoId = videoId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Xem video YouTube')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Nhập link YouTube:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              onSubmitted: (_) => _loadFromInput(),
              decoration: InputDecoration(
                hintText: 'https://www.youtube.com/watch?v=...',
                errorText: _errorText,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Xóa link',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _urlController.clear();
                    setState(() => _errorText = null);
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _loadFromInput,
                    icon: const Icon(Icons.play_circle_fill),
                    label: const Text('Xem video'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    _urlController.text = _sampleUrl;
                    _loadFromInput();
                  },
                  child: const Text('Link mẫu'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_currentVideoId != null && _playerController != null) ...[
              YoutubePlayer(
                controller: _playerController!,
                autoPlayWhenVisible: false,
              ),
              const SizedBox(height: 10),
              Text(
                'Đang phát video ID: $_currentVideoId',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ] else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.ondemand_video,
                        size: 56,
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Dán link YouTube ở trên rồi bấm "Xem video"',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
