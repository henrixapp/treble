import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';

class MjpegStreamView extends StatefulWidget {
  final String streamUrl;
  final BoxFit fit;

  const MjpegStreamView({
    Key? key,
    required this.streamUrl,
    this.fit = BoxFit.cover,
  }) : super(key: key);

  @override
  State<MjpegStreamView> createState() => _MjpegStreamViewState();
}

class _MjpegStreamViewState extends State<MjpegStreamView> {
  Uint8List? _currentFrame;
  HttpClient? _httpClient;
  StreamSubscription? _subscription;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _startStream();
  }

  @override
  void didUpdateWidget(covariant MjpegStreamView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.streamUrl != widget.streamUrl) {
      _stopStream();
      _startStream();
    }
  }

  void _startStream() async {
    _stopStream();
    setState(() {
      _hasError = false;
    });

    try {
      final uri = Uri.parse(widget.streamUrl);
      _httpClient = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final request = await _httpClient!.getUrl(uri);
      final response = await request.close();

      if (response.statusCode != 200) {
        if (mounted) setState(() => _hasError = true);
        return;
      }

      final buffer = BytesBuilder(copy: false);

      _subscription = response.listen(
        (chunk) {
          buffer.add(chunk);
          final bytes = buffer.toBytes();

          // Search for JPEG SOI (0xFF, 0xD8) and EOI (0xFF, 0xD9)
          int startIdx = -1;
          for (int i = 0; i < bytes.length - 1; i++) {
            if (bytes[i] == 0xFF && bytes[i + 1] == 0xD8) {
              startIdx = i;
              break;
            }
          }

          if (startIdx != -1) {
            for (int i = startIdx + 2; i < bytes.length - 1; i++) {
              if (bytes[i] == 0xFF && bytes[i + 1] == 0xD9) {
                final frameBytes = bytes.sublist(startIdx, i + 2);
                if (mounted) {
                  setState(() {
                    _currentFrame = frameBytes;
                    _hasError = false;
                  });
                }
                buffer.clear();
                if (i + 2 < bytes.length) {
                  buffer.add(bytes.sublist(i + 2));
                }
                break;
              }
            }
          }
        },
        onError: (err) {
          if (mounted) setState(() => _hasError = true);
        },
        onDone: () {
          if (mounted) setState(() => _hasError = true);
        },
      );
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  void _stopStream() {
    _subscription?.cancel();
    _subscription = null;
    _httpClient?.close(force: true);
    _httpClient = null;
  }

  @override
  void dispose() {
    _stopStream();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Container(
        color: Colors.black87,
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.videocam_off, color: Colors.white54, size: 36),
              SizedBox(height: 6),
              Text('Board Stream Offline', style: TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
        ),
      );
    }

    if (_currentFrame == null) {
      return Container(
        color: Colors.black87,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white30),
        ),
      );
    }

    return Image.memory(
      _currentFrame!,
      fit: widget.fit,
      gaplessPlayback: true,
    );
  }
}
