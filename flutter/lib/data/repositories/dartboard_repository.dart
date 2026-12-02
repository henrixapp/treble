import 'dart:async';
import 'package:treble/data/repositories/settings_repository.dart';
import 'package:grpc/grpc.dart';
import 'package:mdns_dart/mdns_dart.dart';
import '../../generated/service.pbgrpc.dart';

enum BoardConnectionState {
  disconnected,
  connecting,
  connected,
  error,
}

class DartboardRepository {
  final SettingsRepository _settingsRepository;
  ClientChannel? _channel;
  TrebleServiceClient? _client;

  BoardConnectionState _connectionState = BoardConnectionState.disconnected;
  final StreamController<BoardConnectionState> _connectionStateController =
      StreamController<BoardConnectionState>.broadcast();

  final StreamController<SingleDartScore> _scoreController =
      StreamController<SingleDartScore>.broadcast();
  final StreamController<SystemStatus> _statusController =
      StreamController<SystemStatus>.broadcast();

  StreamSubscription<SingleDartScore>? _scoreSub;
  StreamSubscription<SystemStatus>? _statusSub;

  SystemStatus? _lastStatus;
  BoardConfig? _lastConfig;
  bool _isReconnecting = false;
  Timer? _reconnectTimer;

  DartboardRepository(
    this._settingsRepository, {
    TrebleServiceClient? client,
    ClientChannel? channel,
  }) {
    if (client != null && channel != null) {
      _client = client;
      _channel = channel;
      _connectionState = BoardConnectionState.connected;
      _startStreams();
    }
  }

  BoardConnectionState get connectionState => _connectionState;
  bool get isConnected => _connectionState == BoardConnectionState.connected;
  Stream<BoardConnectionState> get connectionStateStream =>
      _connectionStateController.stream;
  SystemStatus? get lastStatus => _lastStatus;
  BoardConfig? get lastConfig => _lastConfig;

  String get host => _settingsRepository.BoardIP();
  int get port => _settingsRepository.BoardPort();

  Future<void> connect(String targetHost, int targetPort) async {
    _reconnectTimer?.cancel();
    _setConnectionState(BoardConnectionState.connecting);

    await _tearDown();

    await _settingsRepository.setBoardIP(targetHost);
    await _settingsRepository.setBoardPort(targetPort);

    try {
      final channel = ClientChannel(
        targetHost,
        port: targetPort,
        options: const ChannelOptions(
          credentials: ChannelCredentials.insecure(),
          idleTimeout: Duration(minutes: 5),
        ),
      );
      final client = TrebleServiceClient(channel);

      // Validate connection with a lightweight ping
      final config = await client.getBoardConfig(
        GetBoardConfigMessage(),
        options: CallOptions(timeout: const Duration(seconds: 4)),
      );

      _channel = channel;
      _client = client;
      _lastConfig = config;
      _setConnectionState(BoardConnectionState.connected);
      _startStreams();
    } catch (e) {
      _setConnectionState(BoardConnectionState.error);
      _scheduleReconnect();
      rethrow;
    }
  }

  void _startStreams() {
    if (_client == null) return;

    _scoreSub?.cancel();
    _scoreSub = _client!.streamScores(ConnectRequest()).listen(
      (score) {
        _scoreController.add(score);
      },
      onError: (err) {
        _handleStreamError('StreamScores error: $err');
      },
      onDone: () {
        _handleStreamError('StreamScores stream closed');
      },
      cancelOnError: true,
    );

    _statusSub?.cancel();
    _statusSub = _client!.streamSystemStatus(ConnectRequest()).listen(
      (status) {
        _lastStatus = status;
        _statusController.add(status);
        if (_connectionState != BoardConnectionState.connected) {
          _setConnectionState(BoardConnectionState.connected);
        }
      },
      onError: (err) {
        _handleStreamError('StreamSystemStatus error: $err');
      },
      onDone: () {
        _handleStreamError('StreamSystemStatus stream closed');
      },
      cancelOnError: true,
    );
  }

  void _handleStreamError(String message) {
    if (_connectionState != BoardConnectionState.disconnected &&
        _connectionState != BoardConnectionState.error) {
      _setConnectionState(BoardConnectionState.error);
    }
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_isReconnecting) return;
    _isReconnecting = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), () async {
      _isReconnecting = false;
      await autoReconnect();
    });
  }

  Future<bool> autoReconnect() async {
    _setConnectionState(BoardConnectionState.connecting);

    // 1. Try known IP if set
    final currentHost = host;
    final currentPort = port;
    if (currentHost.isNotEmpty) {
      try {
        await connect(currentHost, currentPort);
        return true;
      } catch (_) {
        // Fall through to mDNS
      }
    }

    // 2. Discover via mDNS
    return await discoverAndConnect();
  }

  Future<bool> discoverAndConnect() async {
    try {
      final stream = await MDNSClient.query(QueryParams(
        service: '_grpc._tcp',
        timeout: const Duration(seconds: 5),
        reusePort: true,
      ));

      await for (final s in stream) {
        if (s.name.contains("TrebleServer") ||
            s.name.toLowerCase().contains("treble")) {
          final addr = s.primaryAddress?.address ??
              (s.allAddresses.isNotEmpty ? s.allAddresses.first.address : null);
          final sPort = s.port != 0 ? s.port : 50051;
          if (addr != null) {
            try {
              await connect(addr, sPort);
              return true;
            } catch (_) {
              // Try next discovered candidate if connection fails
            }
          }
        }
      }

      _setConnectionState(BoardConnectionState.disconnected);
      return false;
    } catch (_) {
      _setConnectionState(BoardConnectionState.disconnected);
      return false;
    }
  }

  void _setConnectionState(BoardConnectionState state) {
    _connectionState = state;
    _connectionStateController.add(state);
  }

  Future<void> _tearDown() async {
    await _scoreSub?.cancel();
    await _statusSub?.cancel();
    _scoreSub = null;
    _statusSub = null;
    try {
      await _channel?.shutdown();
    } catch (_) {}
    _channel = null;
    _client = null;
  }

  Stream<SingleDartScore> streamScores() => _scoreController.stream;
  Stream<SingleDartScore> streamSingleDartScored() => _scoreController.stream;
  Stream<SystemStatus> streamSystemStatus() => _statusController.stream;

  Future<BoardConfig> getBoardConfig() async {
    _checkClient();
    try {
      final config = await _client!.getBoardConfig(GetBoardConfigMessage());
      _lastConfig = config;
      return config;
    } on GrpcError catch (e) {
      throw _handleGrpcError(e);
    }
  }

  Future<ConfigStatus> setBoardConfig(BoardConfig cfg) async {
    _checkClient();
    try {
      final status = await _client!.setBoardConfig(cfg);
      _lastConfig = cfg;
      return status;
    } on GrpcError catch (e) {
      throw _handleGrpcError(e);
    }
  }

  Future<CameraImage> getCameraImage(String id) async {
    _checkClient();
    try {
      final request = CameraImageRequest()..camId = id;
      return await _client!.getCameraPicture(request);
    } on GrpcError catch (e) {
      throw _handleGrpcError(e);
    }
  }

  Future<ListCamerasResponse> listCameras() async {
    _checkClient();
    try {
      return await _client!.listCameras(ListCamerasRequest());
    } on GrpcError catch (e) {
      throw _handleGrpcError(e);
    }
  }

  Future<CameraConfig> autoDetectCorners(String camId) async {
    _checkClient();
    try {
      final request = CameraImageRequest()..camId = camId;
      return await _client!.autoDetectCorners(request);
    } on GrpcError catch (e) {
      throw _handleGrpcError(e);
    }
  }

  Future<CalibrationWireframe> getCalibrationWireframe(
    CameraConfig config,
  ) async {
    _checkClient();
    try {
      return await _client!.getCalibrationWireframe(config);
    } on GrpcError catch (e) {
      throw _handleGrpcError(e);
    }
  }

  /// Best-effort submission of human-verified Turn Feedback to the board server.
  Future<ConfigStatus?> submitTurnFeedback(List<ThrowOutcome> outcomes) async {
    if (_client == null || outcomes.isEmpty) return null;
    try {
      return await _client!.submitTurnFeedback(
        SubmitTurnFeedbackRequest(outcomes: outcomes),
      );
    } catch (_) {
      return null;
    }
  }

  void _checkClient() {
    if (_client == null) {
      throw Exception('DartboardRepository is not connected to a server.');
    }
  }

  Exception _handleGrpcError(GrpcError error) {
    switch (error.code) {
      case StatusCode.notFound:
        return Exception('Resource not found');
      case StatusCode.unavailable:
        _handleStreamError('Server unavailable');
        return Exception('Server unavailable');
      case StatusCode.unauthenticated:
        return Exception('Authentication required');
      default:
        return Exception('Network error: ${error.message}');
    }
  }

  void dispose() {
    _reconnectTimer?.cancel();
    _tearDown();
    _connectionStateController.close();
    _scoreController.close();
    _statusController.close();
  }
}
