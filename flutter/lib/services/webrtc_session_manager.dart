import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';
import '../generated/remote_game.pb.dart';

class WebRtcSessionManager {
  final Map<String, RTCPeerConnection> _peers = {};
  final Map<String, MediaStream> _remoteStreams = {};
  MediaStream? _localStream;
  MediaStream? get localStream => _localStream;

  String? _activeRemotePlayerId;

  final RTCVideoRenderer localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer remoteRenderer = RTCVideoRenderer();

  bool _isMuted = false;
  bool get isMuted => _isMuted;

  bool _initialized = false;
  bool get isInitialized => _initialized;

  void Function(WebRtcSignal signal)? onSignalGenerated;
  void Function()? onRemoteStreamReceived;

  static final Map<String, dynamic> _iceConfiguration = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
    ],
    'sdpSemantics': 'unified-plan',
  };

  Future<void> init({
    required void Function(WebRtcSignal signal) onSignal,
    void Function()? onRemoteStream,
  }) async {
    if (_initialized) return;
    onSignalGenerated = onSignal;
    onRemoteStreamReceived = onRemoteStream;

    try {
      await localRenderer.initialize();
      await remoteRenderer.initialize();
      await startLocalCapture();
    } catch (e) {
      debugPrint('WebRtcSessionManager: initialization warning: $e');
    }

    _initialized = true;
  }

  Future<void> startLocalCapture() async {
    if (_localStream != null) return;

    bool canVideo = true;
    bool canAudio = true;

    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      try {
        final statuses = await [
          Permission.camera,
          Permission.microphone,
        ].request();
        canVideo = statuses[Permission.camera]?.isGranted ?? false;
        canAudio = statuses[Permission.microphone]?.isGranted ?? false;
      } catch (e) {
        debugPrint('WebRtcSessionManager: Permission request error: $e');
      }

      if (!canVideo && !canAudio) {
        debugPrint(
            'WebRtcSessionManager: Neither camera nor microphone permission granted.');
        return;
      }
    }

    try {
      final Map<String, dynamic> mediaConstraints = {
        'audio': canAudio,
        'video': canVideo
            ? {
                'facingMode': 'user',
                'width': {'ideal': 640},
                'height': {'ideal': 480},
              }
            : false,
      };

      _localStream =
          await navigator.mediaDevices.getUserMedia(mediaConstraints);
      localRenderer.srcObject = _localStream;

      for (final pc in _peers.values) {
        for (final track in _localStream!.getTracks()) {
          await pc.addTrack(track, _localStream!);
        }
      }
    } catch (e) {
      debugPrint('WebRtcSessionManager: Could not open local media capture: $e');

      // Attempt audio-only fallback if video + audio failed
      if (canAudio && canVideo) {
        try {
          debugPrint(
              'WebRtcSessionManager: Attempting audio-only fallback capture...');
          _localStream = await navigator.mediaDevices.getUserMedia({
            'audio': true,
            'video': false,
          });
          localRenderer.srcObject = _localStream;
          for (final pc in _peers.values) {
            for (final track in _localStream!.getTracks()) {
              await pc.addTrack(track, _localStream!);
            }
          }
        } catch (audioErr) {
          debugPrint(
              'WebRtcSessionManager: Audio fallback capture also failed: $audioErr');
        }
      }
    }
  }

  Future<Map<Permission, PermissionStatus>> checkPermissions() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return {};
    }
    return {
      Permission.camera: await Permission.camera.status,
      Permission.microphone: await Permission.microphone.status,
    };
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }

  void setActiveRemotePlayer(String playerId) {
    if (_activeRemotePlayerId == playerId) return;
    _activeRemotePlayerId = playerId;
    if (_remoteStreams.containsKey(playerId)) {
      remoteRenderer.srcObject = _remoteStreams[playerId];
      onRemoteStreamReceived?.call();
    }
  }

  Future<RTCPeerConnection> _getOrCreatePeer(String myPlayerId, String peerPlayerId) async {
    if (_peers.containsKey(peerPlayerId)) {
      return _peers[peerPlayerId]!;
    }

    final pc = await createPeerConnection(_iceConfiguration);

    pc.onIceCandidate = (RTCIceCandidate candidate) {
      if (candidate.candidate == null) return;
      final candidateMap = {
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      };
      onSignalGenerated?.call(WebRtcSignal(
        fromPlayerId: myPlayerId,
        toPlayerId: peerPlayerId,
        iceCandidate: jsonEncode(candidateMap),
      ));
    };

    pc.onTrack = (RTCTrackEvent event) {
      if (event.streams.isNotEmpty) {
        final stream = event.streams[0];
        _remoteStreams[peerPlayerId] = stream;

        if (_activeRemotePlayerId == null || _activeRemotePlayerId == peerPlayerId) {
          _activeRemotePlayerId = peerPlayerId;
          remoteRenderer.srcObject = stream;
        }
        onRemoteStreamReceived?.call();
      }
    };

    if (_localStream != null) {
      for (final track in _localStream!.getTracks()) {
        await pc.addTrack(track, _localStream!);
      }
    }

    _peers[peerPlayerId] = pc;
    return pc;
  }

  Future<void> startAsHost({
    required String myPlayerId,
    required String opponentPlayerId,
  }) async {
    final pc = await _getOrCreatePeer(myPlayerId, opponentPlayerId);

    final offer = await pc.createOffer({
      'offerToReceiveVideo': 1,
      'offerToReceiveAudio': 1,
    });
    await pc.setLocalDescription(offer);

    onSignalGenerated?.call(WebRtcSignal(
      fromPlayerId: myPlayerId,
      toPlayerId: opponentPlayerId,
      sdpOffer: offer.sdp,
    ));
  }

  Future<void> handleSignal(
    WebRtcSignal signal, {
    required String myPlayerId,
  }) async {
    final opponentPlayerId = signal.fromPlayerId;
    if (opponentPlayerId.isEmpty) return;

    if (signal.hasSdpOffer()) {
      final pc = await _getOrCreatePeer(myPlayerId, opponentPlayerId);
      await pc.setRemoteDescription(
        RTCSessionDescription(signal.sdpOffer, 'offer'),
      );

      final answer = await pc.createAnswer({
        'offerToReceiveVideo': 1,
        'offerToReceiveAudio': 1,
      });
      await pc.setLocalDescription(answer);

      onSignalGenerated?.call(WebRtcSignal(
        fromPlayerId: myPlayerId,
        toPlayerId: opponentPlayerId,
        sdpAnswer: answer.sdp,
      ));
    } else if (signal.hasSdpAnswer()) {
      if (_peers.containsKey(opponentPlayerId)) {
        await _peers[opponentPlayerId]!.setRemoteDescription(
          RTCSessionDescription(signal.sdpAnswer, 'answer'),
        );
      }
    } else if (signal.hasIceCandidate()) {
      if (_peers.containsKey(opponentPlayerId)) {
        try {
          final Map<String, dynamic> candidateMap =
              jsonDecode(signal.iceCandidate) as Map<String, dynamic>;
          final candidate = RTCIceCandidate(
            candidateMap['candidate'] as String?,
            candidateMap['sdpMid'] as String?,
            candidateMap['sdpMLineIndex'] as int?,
          );
          await _peers[opponentPlayerId]!.addCandidate(candidate);
        } catch (e) {
          debugPrint('WebRtcSessionManager: Failed to add ICE candidate: $e');
        }
      }
    }
  }

  void toggleMute() {
    if (_localStream != null) {
      final audioTracks = _localStream!.getAudioTracks();
      if (audioTracks.isNotEmpty) {
        _isMuted = !_isMuted;
        audioTracks.first.enabled = !_isMuted;
      }
    }
  }

  Future<void> dispose() async {
    for (final track in _localStream?.getTracks() ?? []) {
      await track.stop();
    }
    await _localStream?.dispose();
    _localStream = null;

    for (final pc in _peers.values) {
      await pc.close();
    }
    _peers.clear();
    _remoteStreams.clear();
    _activeRemotePlayerId = null;

    await localRenderer.dispose();
    await remoteRenderer.dispose();
    _initialized = false;
  }
}
