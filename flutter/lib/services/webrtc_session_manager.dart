import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../generated/remote_game.pb.dart';

class WebRtcSessionManager {
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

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

    await localRenderer.initialize();
    await remoteRenderer.initialize();

    _initialized = true;
  }

  Future<void> _createPeerConnection(String myPlayerId, String opponentPlayerId) async {
    if (_peerConnection != null) return;

    _peerConnection = await createPeerConnection(_iceConfiguration);

    _peerConnection!.onIceCandidate = (RTCIceCandidate candidate) {
      if (candidate.candidate == null) return;
      final candidateMap = {
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      };
      onSignalGenerated?.call(WebRtcSignal(
        fromPlayerId: myPlayerId,
        toPlayerId: opponentPlayerId,
        iceCandidate: jsonEncode(candidateMap),
      ));
    };

    _peerConnection!.onTrack = (RTCTrackEvent event) {
      if (event.streams.isNotEmpty) {
        _remoteStream = event.streams[0];
        remoteRenderer.srcObject = _remoteStream;
        onRemoteStreamReceived?.call();
      }
    };

    try {
      _localStream = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': {
          'facingMode': 'user',
          'width': {'ideal': 640},
          'height': {'ideal': 480},
        },
      });
      localRenderer.srcObject = _localStream;

      for (final track in _localStream!.getTracks()) {
        await _peerConnection!.addTrack(track, _localStream!);
      }
    } catch (e) {
      debugPrint('WebRtcSessionManager: Could not open local media capture: $e');
    }
  }

  Future<void> startAsHost({
    required String myPlayerId,
    required String opponentPlayerId,
  }) async {
    await _createPeerConnection(myPlayerId, opponentPlayerId);
    if (_peerConnection == null) return;

    final offer = await _peerConnection!.createOffer({
      'offerToReceiveVideo': 1,
      'offerToReceiveAudio': 1,
    });
    await _peerConnection!.setLocalDescription(offer);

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

    if (signal.hasSdpOffer()) {
      await _createPeerConnection(myPlayerId, opponentPlayerId);
      if (_peerConnection == null) return;

      await _peerConnection!.setRemoteDescription(
        RTCSessionDescription(signal.sdpOffer, 'offer'),
      );

      final answer = await _peerConnection!.createAnswer({
        'offerToReceiveVideo': 1,
        'offerToReceiveAudio': 1,
      });
      await _peerConnection!.setLocalDescription(answer);

      onSignalGenerated?.call(WebRtcSignal(
        fromPlayerId: myPlayerId,
        toPlayerId: opponentPlayerId,
        sdpAnswer: answer.sdp,
      ));
    } else if (signal.hasSdpAnswer()) {
      if (_peerConnection == null) return;
      await _peerConnection!.setRemoteDescription(
        RTCSessionDescription(signal.sdpAnswer, 'answer'),
      );
    } else if (signal.hasIceCandidate()) {
      if (_peerConnection == null) return;
      try {
        final Map<String, dynamic> candidateMap =
            jsonDecode(signal.iceCandidate) as Map<String, dynamic>;
        final candidate = RTCIceCandidate(
          candidateMap['candidate'] as String?,
          candidateMap['sdpMid'] as String?,
          candidateMap['sdpMLineIndex'] as int?,
        );
        await _peerConnection!.addCandidate(candidate);
      } catch (e) {
        debugPrint('WebRtcSessionManager: Failed to add ICE candidate: $e');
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

    await _peerConnection?.close();
    _peerConnection = null;

    await localRenderer.dispose();
    await remoteRenderer.dispose();
    _initialized = false;
  }
}
