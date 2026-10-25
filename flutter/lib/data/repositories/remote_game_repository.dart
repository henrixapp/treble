import 'dart:async';
import 'package:grpc/grpc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../generated/remote_game.pbgrpc.dart';

class RemoteGameRepository {
  static const String _tokenKey = 'remote_game_jwt_token';
  static const String _playerIdKey = 'remote_game_player_id';
  static const String _displayNameKey = 'remote_game_display_name';
  static const String _serverHostKey = 'remote_game_server_host';
  static const String _serverPortKey = 'remote_game_server_port';
  static const String _serverSecureKey = 'remote_game_server_is_secure';

  String host;
  int port;
  bool isSecure;

  ClientChannel? _channel;
  RemoteGameServiceClient? _client;
  String? _jwtToken;
  PlayerProfile? _cachedProfile;

  RemoteGameRepository({
    String? host,
    int? port,
    bool? isSecure,
  })  : host = host ?? const String.fromEnvironment('GAME_SERVER_HOST', defaultValue: '127.0.0.1'),
        port = port ?? const int.fromEnvironment('GAME_SERVER_PORT', defaultValue: 50052),
        isSecure = isSecure ?? const bool.fromEnvironment('GAME_SERVER_SECURE', defaultValue: false);

  void _initChannel() {
    if (_channel == null) {
      _channel = ClientChannel(
        host,
        port: port,
        options: ChannelOptions(
          credentials: isSecure
              ? const ChannelCredentials.secure()
              : const ChannelCredentials.insecure(),
        ),
      );
      _client = RemoteGameServiceClient(_channel!);
    }
  }

  RemoteGameServiceClient get client {
    _initChannel();
    return _client!;
  }

  CallOptions get _authCallOptions {
    if (_jwtToken != null && _jwtToken!.isNotEmpty) {
      return CallOptions(metadata: {'authorization': 'Bearer $_jwtToken'});
    }
    return CallOptions();
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedHost = prefs.getString(_serverHostKey);
    final savedPort = prefs.getInt(_serverPortKey);
    final savedSecure = prefs.getBool(_serverSecureKey);

    if (savedHost != null && savedHost.isNotEmpty) host = savedHost;
    if (savedPort != null && savedPort > 0) port = savedPort;
    if (savedSecure != null) isSecure = savedSecure;

    _jwtToken = prefs.getString(_tokenKey);
    final playerId = prefs.getString(_playerIdKey);
    final displayName = prefs.getString(_displayNameKey);

    if (playerId != null && displayName != null) {
      _cachedProfile = PlayerProfile(
        playerId: playerId,
        displayName: displayName,
      );
    }
  }

  Future<void> updateEndpoint({
    required String host,
    required int port,
    required bool isSecure,
  }) async {
    this.host = host.trim();
    this.port = port;
    this.isSecure = isSecure;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_serverHostKey, this.host);
    await prefs.setInt(_serverPortKey, this.port);
    await prefs.setBool(_serverSecureKey, this.isSecure);

    // Reset channel and client so subsequent RPCs connect to new target
    await _channel?.shutdown();
    _channel = null;
    _client = null;
  }

  bool get isAuthenticated => _jwtToken != null && _jwtToken!.isNotEmpty;
  PlayerProfile? get currentProfile => _cachedProfile;
  String? get currentToken => _jwtToken;

  Future<AuthResponse> register({
    required String username,
    required String email,
    required String password,
    required String displayName,
  }) async {
    final response = await client.register(RegisterRequest(
      username: username,
      email: email,
      password: password,
      displayName: displayName,
    ));
    await _saveAuth(response);
    return response;
  }

  Future<AuthResponse> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    final response = await client.login(LoginRequest(
      usernameOrEmail: usernameOrEmail,
      password: password,
    ));
    await _saveAuth(response);
    return response;
  }

  Future<AuthResponse> federatedLogin({
    required FederatedLoginRequest_Provider provider,
    required String idToken,
    required String displayName,
  }) async {
    final response = await client.federatedLogin(FederatedLoginRequest(
      provider: provider,
      idToken: idToken,
      displayName: displayName,
    ));
    await _saveAuth(response);
    return response;
  }

  Future<PlayerProfile> getProfile({String playerId = ''}) async {
    final profile = await client.getProfile(
      GetProfileRequest(playerId: playerId),
      options: _authCallOptions,
    );
    if (playerId.isEmpty) {
      _cachedProfile = profile;
    }
    return profile;
  }

  Future<LobbyState> createLobby(GameConfig config) async {
    return await client.createLobby(
      CreateLobbyRequest(config: config),
      options: _authCallOptions,
    );
  }

  Future<LobbyState> joinLobby(String matchCode) async {
    return await client.joinLobby(
      JoinLobbyRequest(matchCode: matchCode),
      options: _authCallOptions,
    );
  }

  Stream<LobbyState> watchLobby(String matchCode) {
    return client.watchLobby(
      JoinLobbyRequest(matchCode: matchCode),
      options: _authCallOptions,
    );
  }

  Future<LobbyState> startLobbyMatch(String matchCode) async {
    return await client.startLobbyMatch(
      JoinLobbyRequest(matchCode: matchCode),
      options: _authCallOptions,
    );
  }

  Future<LobbyState> leaveLobby(String matchCode) async {
    return await client.leaveLobby(
      JoinLobbyRequest(matchCode: matchCode),
      options: _authCallOptions,
    );
  }

  Future<LobbyState> rematchLobby(String matchCode) async {
    return await client.rematchLobby(
      JoinLobbyRequest(matchCode: matchCode),
      options: _authCallOptions,
    );
  }

  Stream<ServerMatchEvent> streamMatch(Stream<ClientMatchEvent> clientStream) {
    return client.streamMatch(clientStream, options: _authCallOptions);
  }

  StreamController<ClientMatchEvent>? matchEventSink;
  String? currentMatchId;

  void attachMatchEventSink(StreamController<ClientMatchEvent> sink, {String? matchId}) {
    matchEventSink = sink;
    if (matchId != null) currentMatchId = matchId;
  }

  void detachMatchEventSink() {
    matchEventSink = null;
    currentMatchId = null;
  }

  void stageThrow(DartThrow dartThrow, {String? matchId}) {
    matchEventSink?.add(ClientMatchEvent(
      matchId: matchId ?? currentMatchId ?? '',
      stageThrow: dartThrow,
    ));
  }

  void clearSlot(int slotIndex, {String? matchId}) {
    matchEventSink?.add(ClientMatchEvent(
      matchId: matchId ?? currentMatchId ?? '',
      clearSlot: slotIndex,
    ));
  }

  void commitTurn(TurnCommit commit, {String? matchId}) {
    matchEventSink?.add(ClientMatchEvent(
      matchId: matchId ?? currentMatchId ?? '',
      commitTurn: commit,
    ));
  }

  void sendRecoverySnapshot(HostRecoverySnapshot snapshot, {String? matchId}) {
    matchEventSink?.add(ClientMatchEvent(
      matchId: matchId ?? currentMatchId ?? '',
      recoverySnapshot: snapshot,
    ));
  }

  void finishMatch(FinishMatchRequest request, {String? matchId}) {
    matchEventSink?.add(ClientMatchEvent(
      matchId: matchId ?? currentMatchId ?? '',
      finishMatch: request,
    ));
  }

  Future<void> logout() async {
    _jwtToken = null;
    _cachedProfile = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_playerIdKey);
    await prefs.remove(_displayNameKey);
  }

  Future<void> _saveAuth(AuthResponse response) async {
    _jwtToken = response.token;
    _cachedProfile = response.profile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, response.token);
    await prefs.setString(_playerIdKey, response.profile.playerId);
    await prefs.setString(_displayNameKey, response.profile.displayName);
  }

  Future<void> dispose() async {
    await _channel?.shutdown();
    _channel = null;
    _client = null;
  }
}
