import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' as drift;
import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/remote_game_repository.dart';
import '../../engines/checkout_practice.dart';
import '../../engines/cricket.dart';
import '../../engines/game_logic_engine.dart';
import '../../engines/half_it.dart';
import '../../generated/remote_game.pb.dart';
import '../../generated/service.pb.dart';
import '../../model/db.dart';
import '../../repository.dart';
import 'remote_match_event.dart';
import 'remote_match_state.dart';

class RemoteMatchBloc extends Bloc<RemoteMatchEvent, RemoteMatchState> {
  final RemoteGameRepository repository;
  final Repository localRepository;

  StreamController<ClientMatchEvent>? _clientEventController;
  StreamSubscription<ServerMatchEvent>? _serverEventSub;
  String? _currentMatchId;
  String? _myPlayerId;
  bool _isReconnecting = false;
  Timer? _reconnectTimer;

  GameLogicEngine? _engine;
  Mtch? _match;
  List<Score> _scoreBoard = [];
  GameConfig? _config;
  final Map<String, int> _remoteToLocalId = {};
  final Map<int, String> _localToRemoteId = {};
  List<String> _playerIdsOrder = [];
  final Map<String, String> _playerDisplayNames = {};
  final Map<String, List<DartThrow>> _playerMatchThrows = {};
  int _turnIndex = 0;
  int _legIndex = 0;
  bool _isHost = false;

  RemoteMatchBloc({
    required this.repository,
    Repository? localRepository,
  })  : localRepository = localRepository ?? Repository(),
        super(const RemoteMatchInitial()) {
    on<StartRemoteMatch>(_onStartRemoteMatch);
    on<StageThrowEvent>(_onStageThrow);
    on<ClearSlotEvent>(_onClearSlot);
    on<CommitTurnEvent>(_onCommitTurn);
    on<SendWebRtcSignalEvent>(_onSendWebRtcSignal);
    on<SendHitZoomEvent>(_onSendHitZoom);
    on<ServerEventReceived>(_onServerEventReceived);
    on<DisconnectMatchEvent>(_onDisconnectMatch);
  }

  GameLogicEngine? get engine => _engine;
  Mtch? get currentMatch => _match;
  List<Score> get scoreBoard => _scoreBoard;

  Future<void> _onStartRemoteMatch(
    StartRemoteMatch event,
    Emitter<RemoteMatchState> emit,
  ) async {
    emit(const RemoteMatchConnecting());
    _currentMatchId = event.matchId;
    _myPlayerId = event.myPlayerId;
    _config = event.config;

    if (event.participants != null && event.participants!.isNotEmpty) {
      _playerIdsOrder = event.participants!.map((p) => p.playerId).toList();
      for (final p in event.participants!) {
        _playerDisplayNames[p.playerId] =
            p.displayName.isNotEmpty ? p.displayName : p.playerId;
      }
      _isHost = event.participants!
          .firstWhere((p) => p.playerId == _myPlayerId,
              orElse: () => event.participants!.first)
          .isHost;
    } else if (event.playerIds != null && event.playerIds!.isNotEmpty) {
      _playerIdsOrder = List<String>.from(event.playerIds!);
      _isHost = _playerIdsOrder.first == _myPlayerId;
    } else {
      _playerIdsOrder = [_myPlayerId ?? 'player_1'];
      _isHost = true;
    }

    if (_config != null && _playerIdsOrder.isNotEmpty) {
      await _initLocalEngine(_config!, _playerIdsOrder);
    }

    await _initStream();

    if (_engine != null && _match != null) {
      emit(RemoteMatchInProgress(
        snapshot: _buildSnapshot(),
        myPlayerId: _myPlayerId ?? '',
      ));
    }
  }

  Future<void> _initStream() async {
    await _cleanupStream();
    _clientEventController = StreamController<ClientMatchEvent>();

    repository.attachMatchEventSink(
      _clientEventController!,
      matchId: _currentMatchId,
    );

    try {
      final serverStream =
          repository.streamMatch(_clientEventController!.stream);
      _serverEventSub = serverStream.listen(
        (serverEvent) {
          _isReconnecting = false;
          add(ServerEventReceived(serverEvent));
        },
        onError: (e) => _handleStreamDisconnect(e),
        onDone: () => _handleStreamDisconnect(),
      );

      // Send initial join authentication event
      _clientEventController!.add(ClientMatchEvent(
        matchId: _currentMatchId ?? '',
        joinToken: repository.currentToken ?? '',
      ));
    } catch (e) {
      _handleStreamDisconnect(e);
    }
  }

  void _handleStreamDisconnect([Object? error]) {
    if (state is RemoteMatchInProgress && !_isReconnecting) {
      _isReconnecting = true;
      add(ServerEventReceived(ServerMatchEvent()
        ..errorMessage = "Connection lost. Reconnecting..."));

      _reconnectTimer?.cancel();
      _reconnectTimer = Timer(const Duration(seconds: 2), () {
        if (_isReconnecting && _currentMatchId != null) {
          _initStream();
        }
      });
    } else if (state is RemoteMatchConnecting) {
      final msg = error != null
          ? 'Unable to connect to match server: $error'
          : 'Match stream closed before receiving initial game state.';
      add(ServerEventReceived(ServerMatchEvent()..errorMessage = msg));
    }
  }

  Future<void> _initLocalEngine(GameConfig config, List<String> playerIds) async {
    _config = config;
    _playerIdsOrder = List<String>.from(playerIds);
    _isHost = _playerIdsOrder.isNotEmpty && _playerIdsOrder.first == _myPlayerId;
    _remoteToLocalId.clear();
    _localToRemoteId.clear();
    _playerMatchThrows.clear();

    List<Player> localPlayers = [];
    try {
      final existingPlayers = await localRepository.loadPlayers();
      for (int i = 0; i < _playerIdsOrder.length; i++) {
        final pid = _playerIdsOrder[i];
        final name = _playerDisplayNames[pid] ?? pid;
        final match = existingPlayers
            .where((p) => p.displayName.value == name)
            .firstOrNull;

        int localId;
        if (match != null && match.id.present) {
          localId = match.id.value;
        } else {
          localId = await localRepository.createPlayer(Player(
            id: const drift.Value.absent(),
            displayName: name,
            avatarLink: '',
          ));
        }
        _remoteToLocalId[pid] = localId;
        _localToRemoteId[localId] = pid;
        localPlayers.add(Player(
          id: drift.Value(localId),
          displayName: name,
          avatarLink: '',
        ));
        _playerMatchThrows[pid] = [];
      }
    } catch (_) {
      for (int i = 0; i < _playerIdsOrder.length; i++) {
        final pid = _playerIdsOrder[i];
        final localId = i + 1;
        final name = _playerDisplayNames[pid] ?? pid;
        _remoteToLocalId[pid] = localId;
        _localToRemoteId[localId] = pid;
        localPlayers.add(Player(
          id: drift.Value(localId),
          displayName: name,
          avatarLink: '',
        ));
        _playerMatchThrows[pid] = [];
      }
    }

    final localIds = localPlayers.map((p) => p.id.value).toList();
    final mode = config.gameMode.toLowerCase();
    Map<String, dynamic> settings = {};
    if (config.settingsJson.isNotEmpty) {
      try {
        settings = jsonDecode(config.settingsJson) as Map<String, dynamic>;
      } catch (_) {}
    }

    if (mode == 'cricket') {
      final targets = (settings['targets'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          [15, 16, 17, 18, 19, 20, 25];
      final needed = (settings['needed_to_open'] as num?)?.toInt() ?? 3;
      _engine = CricketGameEngine(
        CricketGameEngineSettings(
          targets: targets,
          neededToOpen: needed,
          startPlayer: BeginnerType.same,
        ),
        localIds,
        localPlayers,
      );
    } else if (mode == 'half_it') {
      _engine = HalfGameEngine(
        HalfGameEngineSettings(
          neededLegsToWin: 1,
          startPoints: 40,
          startPlayer: BeginnerType.same,
          targets: [
            HalfChoice(point: 15, hitType: HitType.ThisNumber),
            HalfChoice(point: 16, hitType: HitType.ThisNumber),
            HalfChoice(point: 0, hitType: HitType.AnyDouble),
            HalfChoice(point: 17, hitType: HitType.ThisNumber),
            HalfChoice(point: 18, hitType: HitType.ThisNumber),
            HalfChoice(point: 0, hitType: HitType.AnyTriple),
            HalfChoice(point: 19, hitType: HitType.ThisNumber),
            HalfChoice(point: 20, hitType: HitType.ThisNumber),
            HalfChoice(point: 25, hitType: HitType.ThisNumber),
          ],
        ),
        localIds,
        localPlayers,
      );
    } else if (mode == 'checkout_practice') {
      _engine = CheckoutPracticeGameEngine(
        CheckoutPracticeGameEngineSettings(
          targets: [40, 50, 60],
        ),
        localIds,
        localPlayers,
      );
    } else {
      // Default to Classical X01
      final startScore = (settings['starting_score'] as num?)?.toInt() ??
          (settings['startingScore'] as num?)?.toInt() ??
          501;
      final legsToWin = (settings['legs_to_win'] as num?)?.toInt() ??
          (settings['legsToWin'] as num?)?.toInt() ??
          3;
      final outRuleStr = (settings['out_rule'] as String?)?.toLowerCase() ??
          (settings['outType'] as String?)?.toLowerCase() ??
          'double';
      final outType = outRuleStr == 'single'
          ? InOutType.single
          : (outRuleStr == 'master' ? InOutType.master : InOutType.double);
      final inRuleStr = (settings['in_rule'] as String?)?.toLowerCase() ?? 'single';
      final inType = inRuleStr == 'double'
          ? InOutType.double
          : (inRuleStr == 'master' ? InOutType.master : InOutType.single);

      _engine = ClassicalGameEngine(
        ClassicalGameEngineSettings(
          legStart: startScore,
          neededLegsToWin: legsToWin,
          bgType: BeginnerType.same,
          startPlayer: BeginnerType.same,
          inType: inType,
          outType: outType,
        ),
        localIds,
        localPlayers,
      );
    }

    final games = localPlayers.map((p) {
      return Game(
        playerId: drift.Value(p.id.value),
        id: const drift.Value.absent(),
        mtchId: const drift.Value.absent(),
        legs: [
          Leg(
            id: const drift.Value.absent(),
            gameId: const drift.Value.absent(),
            turns: [],
          ),
        ],
      );
    }).toList();

    _match = Mtch(
      gameType: _engine!.gameType(),
      gameMode: _engine!.gameMode(),
      id: const drift.Value.absent(),
      turn: const drift.Value(0),
      date: drift.Value(DateTime.now()),
      isRemote: const drift.Value(true),
      remoteMatchId: drift.Value(_currentMatchId),
      baseScore: drift.Value(_engine is ClassicalGameEngine
          ? (_engine as ClassicalGameEngine).engineSettings.legStart
          : null),
      games: games,
    );

    _match = _engine!.orderGamesAtBeginOfGame(_match!);
    _scoreBoard = _engine!.scoreBoard(_match);
    _turnIndex = 0;
    _legIndex = 0;
  }

  void _onStageThrow(
    StageThrowEvent event,
    Emitter<RemoteMatchState> emit,
  ) {
    if (state is! RemoteMatchInProgress) return;
    final curr = state as RemoteMatchInProgress;
    if (!curr.isMyTurn) return;

    final dartThrow = DartThrow(
      slotIndex: event.slotIndex,
      sector: event.sector,
      multiplier: event.multiplier,
      coordX: event.coordX,
      coordY: event.coordY,
      scoreValue: _calculateThrowPoints(event.sector, event.multiplier),
    );

    repository.stageThrow(dartThrow, matchId: _currentMatchId);

    final updatedStaged = List<DartThrow>.from(curr.myStagedThrows);
    final existingIdx =
        updatedStaged.indexWhere((t) => t.slotIndex == event.slotIndex);
    if (existingIdx >= 0) {
      updatedStaged[existingIdx] = dartThrow;
    } else {
      updatedStaged.add(dartThrow);
    }

    emit(curr.copyWith(myStagedThrows: updatedStaged));
  }

  void _onClearSlot(
    ClearSlotEvent event,
    Emitter<RemoteMatchState> emit,
  ) {
    if (state is! RemoteMatchInProgress) return;
    final curr = state as RemoteMatchInProgress;

    repository.clearSlot(event.slotIndex, matchId: _currentMatchId);

    final updatedStaged = curr.myStagedThrows
        .where((t) => t.slotIndex != event.slotIndex)
        .toList();
    final updatedZooms = Map<int, HitZoomData>.from(curr.turnHitZooms)
      ..remove(event.slotIndex);

    emit(curr.copyWith(
      myStagedThrows: updatedStaged,
      turnHitZooms: updatedZooms,
    ));
  }

  Future<void> _onCommitTurn(
    CommitTurnEvent event,
    Emitter<RemoteMatchState> emit,
  ) async {
    if (state is! RemoteMatchInProgress) return;
    final curr = state as RemoteMatchInProgress;
    if (!curr.isMyTurn || _engine == null || _match == null) return;

    final stagedThrows = List<DartThrow>.from(curr.myStagedThrows);
    final thrws = stagedThrows.map(_dartThrowToThrw).toList();

    final myLocalId = _remoteToLocalId[_myPlayerId] ??
        _engine!.currentPlayer(_match, _scoreBoard);

    // Apply turn to deterministic local engine
    _match = _match!.addPoints(thrws, myLocalId);
    _scoreBoard = _engine!.scoreBoardUpdate(
      _scoreBoard,
      _match!,
      Turn(id: const drift.Value.absent(), thrws: thrws),
      myLocalId,
    );
    _playerMatchThrows[_myPlayerId ?? '']?.addAll(stagedThrows);

    String? wonLegPlayerId;
    if (_engine!.onGoing(_match, _scoreBoard) == onGoingState.finishedLeg) {
      _advanceToNextLeg();
      wonLegPlayerId = _myPlayerId;
    }

    final localHash = _computeStateHash();
    final commit = TurnCommit(
      turnIndex: _turnIndex,
      playerId: _myPlayerId ?? '',
      throws: stagedThrows,
      stateHash: localHash,
      legIndex: _legIndex,
    );

    repository.commitTurn(commit, matchId: _currentMatchId);
    _turnIndex++;

    if (_engine!.onGoing(_match, _scoreBoard) == onGoingState.won) {
      await _handleMatchFinished(_myPlayerId!, emit);
      return;
    }

    emit(curr.copyWith(
      snapshot: _buildSnapshot(),
      myStagedThrows: const [],
      turnHitZooms: const {},
      lastLegWonPlayerId: wonLegPlayerId,
      clearStateMismatch: true,
    ));
  }

  void _onSendWebRtcSignal(
    SendWebRtcSignalEvent event,
    Emitter<RemoteMatchState> emit,
  ) {
    _clientEventController?.add(ClientMatchEvent(
      matchId: _currentMatchId ?? '',
      webrtcSignal: event.signal,
    ));
  }

  void _onSendHitZoom(
    SendHitZoomEvent event,
    Emitter<RemoteMatchState> emit,
  ) {
    _clientEventController?.add(ClientMatchEvent(
      matchId: _currentMatchId ?? '',
      hitZoom: event.hitZoom,
    ));

    if (state is RemoteMatchInProgress) {
      final curr = state as RemoteMatchInProgress;
      final updatedZooms = Map<int, HitZoomData>.from(curr.turnHitZooms)
        ..[event.hitZoom.slotIndex] = event.hitZoom;
      emit(curr.copyWith(
        latestHitZoom: event.hitZoom,
        turnHitZooms: updatedZooms,
      ));
    }
  }

  Future<void> _onServerEventReceived(
    ServerEventReceived event,
    Emitter<RemoteMatchState> emit,
  ) async {
    final se = event.event;

    if (se.hasErrorMessage()) {
      if (state is RemoteMatchInProgress) {
        final curr = state as RemoteMatchInProgress;
        if (_isReconnecting) {
          emit(curr.copyWith(isReconnecting: true));
        }
      } else {
        emit(RemoteMatchError(se.errorMessage));
      }
      return;
    }

    if (se.hasReplayTurns()) {
      final replay = se.replayTurns;
      await _initLocalEngine(replay.config, replay.playerIds);
      for (final tb in replay.turns) {
        _applyTurnBroadcast(tb);
      }
      if (_engine != null && _match != null) {
        if (_engine!.onGoing(_match, _scoreBoard) == onGoingState.won) {
          final winnerLocal = _engine!.currentPlayer(_match, _scoreBoard);
          final winnerRemote = _localToRemoteId[winnerLocal] ?? '';
          await _handleMatchFinished(winnerRemote, emit);
        } else {
          emit(RemoteMatchInProgress(
            snapshot: _buildSnapshot(),
            myPlayerId: _myPlayerId ?? '',
            isReconnecting: false,
          ));
        }
      }
      return;
    }

    if (se.hasRecoverySnapshot()) {
      final snap = se.recoverySnapshot;
      if (!_isHost) {
        _restoreEngineStateJson(snap.stateJson);
        if (state is RemoteMatchInProgress) {
          final curr = state as RemoteMatchInProgress;
          emit(curr.copyWith(
            snapshot: _buildSnapshot(),
            isAwaitingRecovery: false,
            clearStateMismatch: true,
          ));
        }
      }
      return;
    }

    if (se.hasMatchFinished()) {
      final mf = se.matchFinished;
      await _saveMatchLocally(mf.winnerPlayerId);
      emit(RemoteMatchFinished(
        finalSnapshot: _buildSnapshot(
          isFinished: true,
          winnerPlayerId: mf.winnerPlayerId,
        ),
        winnerPlayerId: mf.winnerPlayerId,
        didIWin: mf.winnerPlayerId == _myPlayerId,
        playerStats: mf.playerStats,
      ));
      return;
    }

    if (state is! RemoteMatchInProgress) return;
    final curr = state as RemoteMatchInProgress;

    if (se.hasThrowStaged()) {
      final t = se.throwStaged;
      final updatedOpponentThrows =
          List<DartThrow>.from(curr.opponentStagedThrows);
      final idx =
          updatedOpponentThrows.indexWhere((dt) => dt.slotIndex == t.slotIndex);
      if (idx >= 0) {
        updatedOpponentThrows[idx] = t;
      } else {
        updatedOpponentThrows.add(t);
      }
      emit(curr.copyWith(opponentStagedThrows: updatedOpponentThrows));
    } else if (se.hasSlotCleared()) {
      final clearedSlot = se.slotCleared;
      final updatedOpponentThrows = curr.opponentStagedThrows
          .where((dt) => dt.slotIndex != clearedSlot)
          .toList();
      final updatedZooms = Map<int, HitZoomData>.from(curr.turnHitZooms)
        ..remove(clearedSlot);
      emit(curr.copyWith(
        opponentStagedThrows: updatedOpponentThrows,
        turnHitZooms: updatedZooms,
      ));
    } else if (se.hasTurnCommitted()) {
      final tb = se.turnCommitted;
      String? wonLegPlayerId;

      if (tb.playerId != _myPlayerId) {
        wonLegPlayerId = _applyTurnBroadcast(tb);
      }

      final localHash = _computeStateHash();
      final hashesMatch = tb.stateHash.isEmpty || localHash == tb.stateHash;

      if (!hashesMatch) {
        if (_isHost) {
          final snapshot = HostRecoverySnapshot(
            turnIndex: _turnIndex,
            stateJson: _serializeEngineStateJson(),
            stateHash: localHash,
          );
          repository.sendRecoverySnapshot(snapshot, matchId: _currentMatchId);
        } else {
          emit(curr.copyWith(
            isAwaitingRecovery: true,
            stateMismatchError:
                'State desync detected. Awaiting recovery snapshot from host...',
          ));
          return;
        }
      }

      if (_engine != null &&
          _match != null &&
          _engine!.onGoing(_match, _scoreBoard) == onGoingState.won) {
        await _handleMatchFinished(tb.playerId, emit);
        return;
      }

      emit(curr.copyWith(
        snapshot: _buildSnapshot(),
        myStagedThrows: const [],
        opponentStagedThrows: const [],
        turnHitZooms: const {},
        lastLegWonPlayerId: wonLegPlayerId,
        clearStateMismatch: hashesMatch,
      ));
    } else if (se.hasWebrtcSignal()) {
      emit(curr.copyWith(latestWebRtcSignal: se.webrtcSignal));
    } else if (se.hasHitZoom()) {
      final updatedZooms = Map<int, HitZoomData>.from(curr.turnHitZooms)
        ..[se.hitZoom.slotIndex] = se.hitZoom;
      emit(curr.copyWith(
        latestHitZoom: se.hitZoom,
        turnHitZooms: updatedZooms,
      ));
    } else if (se.hasPlayerDisconnected()) {
      emit(curr.copyWith(disconnectedPlayerId: se.playerDisconnected));
    } else if (se.hasPlayerReconnected()) {
      emit(curr.copyWith(clearDisconnected: true));
    }
  }

  String? _applyTurnBroadcast(TurnBroadcast tb) {
    if (_engine == null || _match == null) return null;
    final thrws = tb.throws.map(_dartThrowToThrw).toList();
    final playerLocalId = _remoteToLocalId[tb.playerId] ??
        _engine!.currentPlayer(_match, _scoreBoard);

    _match = _match!.addPoints(thrws, playerLocalId);
    _scoreBoard = _engine!.scoreBoardUpdate(
      _scoreBoard,
      _match!,
      Turn(id: const drift.Value.absent(), thrws: thrws),
      playerLocalId,
    );
    _playerMatchThrows[tb.playerId]?.addAll(tb.throws);

    String? wonLegId;
    if (_engine!.onGoing(_match, _scoreBoard) == onGoingState.finishedLeg) {
      _advanceToNextLeg();
      wonLegId = tb.playerId;
    }
    _turnIndex = tb.turnIndex + 1;
    return wonLegId;
  }

  void _advanceToNextLeg() {
    _match = _engine!.orderGamesAtBeginOfLeg(_match!.addLeg());
    _scoreBoard = _engine!.scoreBoardUpdate(
      _scoreBoard,
      _match!,
      Turn(id: const drift.Value.absent(), thrws: []),
      -1,
    );
    _legIndex++;
  }

  Future<void> _handleMatchFinished(
    String winnerPlayerId,
    Emitter<RemoteMatchState> emit,
  ) async {
    final playerStatsList = _buildAllPlayerStats();

    if (_isHost) {
      final request = FinishMatchRequest(
        winnerPlayerId: winnerPlayerId,
        playerStats: playerStatsList,
        matchSummaryJson: jsonEncode({'winner': winnerPlayerId}),
      );
      repository.finishMatch(request, matchId: _currentMatchId);
    }

    await _saveMatchLocally(winnerPlayerId);

    emit(RemoteMatchFinished(
      finalSnapshot: _buildSnapshot(
        isFinished: true,
        winnerPlayerId: winnerPlayerId,
      ),
      winnerPlayerId: winnerPlayerId,
      didIWin: winnerPlayerId == _myPlayerId,
      playerStats: playerStatsList,
    ));
  }

  Future<void> _saveMatchLocally(String winnerPlayerId) async {
    if (_match == null) return;
    try {
      final winnerLocalId = _remoteToLocalId[winnerPlayerId];
      final m = _match!.copy(
        winnerId: drift.Value(winnerLocalId),
        isRemote: const drift.Value(true),
        remoteMatchId: drift.Value(_currentMatchId),
        endDate: drift.Value(DateTime.now()),
      );
      await localRepository.addMtch(m);
    } catch (e) {
      // Local save exception gracefully caught
      print('Failed saving remote match locally: $e');
    }
  }

  String _computeStateHash() {
    if (_engine == null || _match == null) return '';
    final buffer = StringBuffer();
    for (final pid in _playerIdsOrder) {
      final localId = _remoteToLocalId[pid];
      final score =
          _scoreBoard.where((s) => s.playerId == localId).firstOrNull;
      final sc = score?.score ?? 0;
      final won = score?.wonLeg ?? 0;
      buffer.write('$pid:$sc:$won;');
    }
    buffer.write('leg:$_legIndex;');
    buffer.write('turn:$_turnIndex;');
    return sha256.convert(utf8.encode(buffer.toString())).toString();
  }

  String _serializeEngineStateJson() {
    final Map<String, dynamic> data = {
      'turn_index': _turnIndex,
      'leg_index': _legIndex,
      'scores': _playerIdsOrder.map((pid) {
        final localId = _remoteToLocalId[pid];
        final score =
            _scoreBoard.where((s) => s.playerId == localId).firstOrNull;
        return {
          'player_id': pid,
          'score': score?.score ?? 0,
          'won_leg': score?.wonLeg ?? 0,
        };
      }).toList(),
    };
    return jsonEncode(data);
  }

  void _restoreEngineStateJson(String stateJson) {
    try {
      final data = jsonDecode(stateJson) as Map<String, dynamic>;
      _turnIndex = (data['turn_index'] as num?)?.toInt() ?? _turnIndex;
      _legIndex = (data['leg_index'] as num?)?.toInt() ?? _legIndex;
      final scoresData = data['scores'] as List<dynamic>? ?? [];
      for (final s in scoresData) {
        final pid = s['player_id'] as String;
        final localId = _remoteToLocalId[pid];
        final score =
            _scoreBoard.where((sc) => sc.playerId == localId).firstOrNull;
        if (score != null) {
          score.score = (s['score'] as num).toInt();
          score.wonLeg = (s['won_leg'] as num).toInt();
        }
      }
    } catch (e) {
      print('Failed to restore engine state: $e');
    }
  }

  RemoteMatchSnapshot _buildSnapshot({
    bool isFinished = false,
    String? winnerPlayerId,
  }) {
    final currLocalId = _engine?.currentPlayer(_match, _scoreBoard);
    final activeRemoteId = _localToRemoteId[currLocalId] ??
        (_playerIdsOrder.isNotEmpty ? _playerIdsOrder.first : '');

    final playerStates = _playerIdsOrder.map((pid) {
      final localId = _remoteToLocalId[pid];
      final score =
          _scoreBoard.where((s) => s.playerId == localId).firstOrNull;
      final stats = score?.statistics ?? {};

      final avg = (stats['avg_game'] as num?)?.toDouble() ?? 0.0;
      final fnAvg = (stats['firstNineAverage'] as num?)?.toDouble() ?? 0.0;
      final coPct = (stats['checkout'] as num?)?.toDouble() ?? 0.0;
      final p60 = (stats['plus60'] as num?)?.toInt() ?? 0;
      final p80 = (stats['plus80'] as num?)?.toInt() ?? 0;
      final p100 = (stats['plus100'] as num?)?.toInt() ?? 0;
      final p140 = (stats['plus140'] as num?)?.toInt() ?? 0;
      final p180 = (stats['plus180'] as num?)?.toInt() ?? 0;

      return RemotePlayerState(
        playerId: pid,
        displayName: _playerDisplayNames[pid] ?? pid,
        currentScore: score?.score ?? 0,
        legsWon: score?.wonLeg ?? 0,
        average: avg,
        firstNineAverage: fnAvg,
        checkoutPercentage: coPct,
        plus60: p60,
        plus80: p80,
        plus100: p100,
        plus140: p140,
        plus180: p180,
        hits: score?.hits ?? const {},
        matchThrows: _playerMatchThrows[pid] ?? const [],
        isTurn: pid == activeRemoteId,
      );
    }).toList();

    return RemoteMatchSnapshot(
      matchId: _currentMatchId ?? '',
      matchCode: _currentMatchId ?? '',
      activePlayerId: activeRemoteId,
      currentLeg: _legIndex,
      currentSet: 0,
      players: playerStates,
      config: _config ?? GameConfig(),
      isFinished: isFinished,
      winnerPlayerId: winnerPlayerId ?? '',
      stateHash: _computeStateHash(),
    );
  }

  List<PlayerMatchStats> _buildAllPlayerStats() {
    return _playerIdsOrder.map((pid) {
      final localId = _remoteToLocalId[pid];
      final score =
          _scoreBoard.where((s) => s.playerId == localId).firstOrNull;
      final stats = score?.statistics ?? {};

      final avg = (stats['avg_game'] as num?)?.toDouble() ?? 0.0;
      final fnAvg = (stats['firstNineAverage'] as num?)?.toDouble() ?? 0.0;
      final coPct = (stats['checkout'] as num?)?.toDouble() ?? 0.0;
      final p60 = (stats['plus60'] as num?)?.toInt() ?? 0;
      final p80 = (stats['plus80'] as num?)?.toInt() ?? 0;
      final p100 = (stats['plus100'] as num?)?.toInt() ?? 0;
      final p140 = (stats['plus140'] as num?)?.toInt() ?? 0;
      final p180 = (stats['plus180'] as num?)?.toInt() ?? 0;
      final totalPts = (stats['sumAvg'] as num?)?.toInt() ?? 0;
      final totalThrows = (stats['darts_game'] as num?)?.toInt() ?? 0;

      return PlayerMatchStats(
        playerId: pid,
        average: avg,
        firstNineAverage: fnAvg,
        checkoutPercentage: coPct,
        plus60: p60,
        plus80: p80,
        plus100: p100,
        plus140: p140,
        plus180: p180,
        totalPoints: $fixnum.Int64(totalPts),
        totalThrows: totalThrows,
        statsJson: jsonEncode(
            stats.map((k, v) => MapEntry(k, v.toString()))),
      );
    }).toList();
  }

  Thrw _dartThrowToThrw(DartThrow dt) {
    final mIndex = dt.multiplier.clamp(0, 3);
    final multiplicity = Multiplicity.values[mIndex];
    return Thrw(
      id: const drift.Value.absent(),
      multiplicity: multiplicity,
      section: dt.sector,
      xCoord: drift.Value(dt.coordX),
      yCoord: drift.Value(dt.coordY),
    );
  }

  int _calculateThrowPoints(int sector, int multiplier) {
    if (sector == 25) return multiplier == 2 ? 50 : 25;
    return sector * multiplier;
  }

  void _onDisconnectMatch(
    DisconnectMatchEvent event,
    Emitter<RemoteMatchState> emit,
  ) {
    _cleanupStream();
    emit(const RemoteMatchInitial());
  }

  Future<void> _cleanupStream() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    repository.detachMatchEventSink();
    await _serverEventSub?.cancel();
    _serverEventSub = null;
    final controller = _clientEventController;
    _clientEventController = null;
    if (controller != null) {
      if (!controller.hasListener) {
        try {
          await controller.stream.listen((_) {}).cancel();
        } catch (_) {}
      }
      await controller.close();
    }
  }

  @override
  Future<void> close() async {
    await _cleanupStream();
    return super.close();
  }
}
