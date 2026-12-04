import 'dart:async';
import 'package:equatable/equatable.dart';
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

typedef MdnsQueryFn = Future<Stream<ServiceEntry>> Function(QueryParams params);

class DiscoveredBoard extends Equatable {
  final String id;
  final String name;
  final String host;
  final int port;
  final bool isMock;
  final String version;

  const DiscoveredBoard({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    this.isMock = false,
    this.version = '',
  });

  @override
  List<Object?> get props => [id, name, host, port, isMock, version];
}

class DartboardRepository {
  final SettingsRepository _settingsRepository;
  final MdnsQueryFn _mdnsQuery;
  ClientChannel? _channel;
  TrebleServiceClient? _client;

  BoardConnectionState _connectionState = BoardConnectionState.disconnected;
  final StreamController<BoardConnectionState> _connectionStateController =
      StreamController<BoardConnectionState>.broadcast();

  final StreamController<List<DiscoveredBoard>> _boardSelectionController =
      StreamController<List<DiscoveredBoard>>.broadcast();
  List<DiscoveredBoard>? _pendingBoardSelection;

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
    MdnsQueryFn? mdnsQuery,
  }) : _mdnsQuery = mdnsQuery ?? MDNSClient.query {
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
  Stream<List<DiscoveredBoard>> get boardSelectionRequests =>
      _boardSelectionController.stream;
  List<DiscoveredBoard>? get pendingBoardSelection => _pendingBoardSelection;
  SystemStatus? get lastStatus => _lastStatus;
  BoardConfig? get lastConfig => _lastConfig;

  String get host => _settingsRepository.BoardIP();
  int get port => _settingsRepository.BoardPort();
  String get boardName => _settingsRepository.BoardName();

  void clearPendingBoardSelection() {
    _pendingBoardSelection = null;
  }

  Future<void> connect(
    String targetHost,
    int targetPort, {
    String? boardName,
  }) async {
    _reconnectTimer?.cancel();
    _setConnectionState(BoardConnectionState.connecting);

    await _tearDown();

    await _settingsRepository.setBoardIP(targetHost);
    await _settingsRepository.setBoardPort(targetPort);
    await _settingsRepository.setBoardName(boardName ?? '');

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
      _pendingBoardSelection = null;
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
      await autoReconnect(promptOnMultiple: false);
    });
  }

  static Map<String, String> _parseTxtFields(ServiceEntry entry) {
    final result = <String, String>{};
    final rawFields = entry.infoFields.isNotEmpty
        ? entry.infoFields
        : (entry.info.isNotEmpty ? [entry.info] : const <String>[]);
    for (final field in rawFields) {
      final idx = field.indexOf('=');
      if (idx <= 0) continue;
      final key = field.substring(0, idx).trim().toLowerCase();
      final value = field.substring(idx + 1).trim();
      result[key] = value;
    }
    return result;
  }

  static String _stripServiceSuffix(String rawName) {
    var cleaned = rawName.trim();
    for (final suffix in const [
      '._grpc._tcp.local.',
      '._grpc._tcp.local',
      '._grpc._tcp',
      '.local.',
      '.local',
    ]) {
      if (cleaned.toLowerCase().endsWith(suffix)) {
        cleaned = cleaned.substring(0, cleaned.length - suffix.length);
        break;
      }
    }
    return cleaned.trim();
  }

  static DiscoveredBoard? parseServiceEntry(ServiceEntry entry) {
    final txt = _parseTxtFields(entry);
    final isTrebleByTxt = txt['app']?.toLowerCase() == 'treble';
    final isTrebleByName = entry.name.toLowerCase().contains('treble');
    if (!isTrebleByTxt && !isTrebleByName) {
      return null;
    }

    final addr = entry.primaryAddress?.address ??
        (entry.allAddresses.isNotEmpty ? entry.allAddresses.first.address : null);
    if (addr == null || addr.isEmpty) {
      return null;
    }

    final sPort = entry.port != 0 ? entry.port : 50051;
    final strippedName = _stripServiceSuffix(entry.name);
    final displayName = (txt['name'] != null && txt['name']!.isNotEmpty)
        ? txt['name']!
        : (strippedName.isNotEmpty ? strippedName : '$addr:$sPort');
    final isMock = txt['mock']?.toLowerCase() == 'true' ||
        displayName.toLowerCase().contains('mock');
    final id = entry.name.trim().isNotEmpty ? entry.name.trim() : '$addr:$sPort';

    return DiscoveredBoard(
      id: id,
      name: displayName,
      host: addr,
      port: sPort,
      isMock: isMock,
      version: txt['version'] ?? '',
    );
  }

  Stream<DiscoveredBoard> scanBoards({
    Duration timeout = const Duration(seconds: 5),
  }) async* {
    final seenIds = <String>{};
    try {
      final stream = await _mdnsQuery(QueryParams(
        service: '_grpc._tcp',
        timeout: timeout,
        reusePort: true,
      ));

      await for (final entry in stream) {
        final board = parseServiceEntry(entry);
        if (board == null) continue;
        final dedupeKey = board.id.toLowerCase();
        if (seenIds.add(dedupeKey)) {
          yield board;
        }
      }
    } catch (_) {
      // Surface empty/completed stream if mDNS socket fails.
    }
  }

  Future<List<DiscoveredBoard>> collectBoards({
    Duration timeout = const Duration(milliseconds: 2500),
  }) async {
    final boards = <DiscoveredBoard>[];
    await for (final board in scanBoards(timeout: timeout)) {
      boards.add(board);
    }
    return boards;
  }

  DiscoveredBoard? _findMatchingBoard(
    List<DiscoveredBoard> boards,
    String targetName,
  ) {
    final normalized = targetName.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final board in boards) {
      if (board.name.trim().toLowerCase() == normalized ||
          board.id.trim().toLowerCase() == normalized ||
          _stripServiceSuffix(board.id).toLowerCase() == normalized) {
        return board;
      }
    }
    return null;
  }

  void _requestBoardSelection(List<DiscoveredBoard> boards) {
    _reconnectTimer?.cancel();
    _isReconnecting = false;
    _pendingBoardSelection = List<DiscoveredBoard>.unmodifiable(boards);
    if (!_boardSelectionController.isClosed) {
      _boardSelectionController.add(_pendingBoardSelection!);
    }
  }

  Future<bool> autoReconnect({
    bool promptOnMultiple = true,
    Duration discoveryWindow = const Duration(milliseconds: 2500),
  }) async {
    _reconnectTimer?.cancel();
    _isReconnecting = false;
    _setConnectionState(BoardConnectionState.connecting);

    final currentHost = host;
    final currentPort = port;
    final currentName = boardName;

    // 1. Try known IP if set
    if (currentHost.isNotEmpty) {
      try {
        await connect(
          currentHost,
          currentPort,
          boardName: currentName.isNotEmpty ? currentName : null,
        );
        return true;
      } catch (_) {
        // Fall through to mDNS
      }
    }

    // 2. Discover via mDNS
    final boards = await collectBoards(timeout: discoveryWindow);
    if (boards.isEmpty) {
      _setConnectionState(BoardConnectionState.disconnected);
      if (promptOnMultiple) {
        _reconnectTimer?.cancel();
        _isReconnecting = false;
      }
      return false;
    }

    // If a specific Board Server identity is saved, prefer/pin to that board.
    if (currentName.isNotEmpty) {
      final matched = _findMatchingBoard(boards, currentName);
      if (matched != null) {
        try {
          await connect(matched.host, matched.port, boardName: matched.name);
          return true;
        } catch (_) {
          _setConnectionState(BoardConnectionState.disconnected);
          return false;
        }
      }
      // Mid-game reconnects must never silently switch to a different board.
      _setConnectionState(BoardConnectionState.disconnected);
      if (promptOnMultiple) {
        _requestBoardSelection(boards);
      }
      return false;
    }

    // No saved board identity:
    // - On mid-game drop with manual IP, never silently jump to a random board.
    if (!promptOnMultiple && currentHost.isNotEmpty) {
      _setConnectionState(BoardConnectionState.disconnected);
      return false;
    }

    if (boards.length == 1) {
      final only = boards.first;
      try {
        await connect(only.host, only.port, boardName: only.name);
        return true;
      } catch (_) {
        _setConnectionState(BoardConnectionState.disconnected);
        return false;
      }
    }

    _setConnectionState(BoardConnectionState.disconnected);
    if (promptOnMultiple) {
      _requestBoardSelection(boards);
    }
    return false;
  }

  /// Headless discovery helper (connects to the first responsive Treble board).
  Future<bool> discoverAndConnect({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    try {
      await for (final board in scanBoards(timeout: timeout)) {
        try {
          await connect(board.host, board.port, boardName: board.name);
          return true;
        } catch (_) {
          // Try next discovered candidate if connection fails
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
    _boardSelectionController.close();
    _scoreController.close();
    _statusController.close();
  }
}
