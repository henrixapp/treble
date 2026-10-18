import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:drift/drift.dart' as drift;
import '../../bloc/remote/remote_lobby_bloc.dart';
import '../../bloc/remote/remote_lobby_event.dart';
import '../../bloc/remote/remote_match_bloc.dart';
import '../../bloc/remote/remote_match_event.dart';
import '../../bloc/remote/remote_match_state.dart';
import '../../components/glass_container.dart';
import '../../components/heatmap.dart';
import '../../components/mjpeg_stream_view.dart';
import '../../components/turn_select_dialog.dart';
import '../../data/repositories/dartboard_repository.dart';
import '../../data/repositories/remote_game_repository.dart';
import '../../engines/checkouts.dart';
import '../../engines/game_logic_engine.dart';
import '../../generated/remote_game.pb.dart';
import '../../generated/service.pb.dart';
import '../../model/db.dart';
import '../../repository.dart';
import '../../services/webrtc_session_manager.dart';
import '../../theme/app_theme.dart';

class RemoteMatchPage extends StatelessWidget {
  final String matchId;
  final String matchCode;
  final String myPlayerId;
  final GameConfig config;

  const RemoteMatchPage({
    Key? key,
    required this.matchId,
    required this.matchCode,
    required this.myPlayerId,
    required this.config,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RemoteMatchBloc(
        repository: context.read<RemoteGameRepository>(),
      )..add(StartRemoteMatch(matchId: matchId, myPlayerId: myPlayerId)),
      child: _RemoteMatchView(
        matchId: matchId,
        myPlayerId: myPlayerId,
        matchCode: matchCode,
        config: config,
      ),
    );
  }
}

class _RemoteMatchView extends StatefulWidget {
  final String matchId;
  final String myPlayerId;
  final String matchCode;
  final GameConfig config;

  const _RemoteMatchView({
    Key? key,
    required this.matchId,
    required this.myPlayerId,
    required this.matchCode,
    required this.config,
  }) : super(key: key);

  @override
  State<_RemoteMatchView> createState() => _RemoteMatchViewState();
}

class _RemoteMatchViewState extends State<_RemoteMatchView> {
  final WebRtcSessionManager _webrtc = WebRtcSessionManager();
  bool _webrtcStarted = false;
  bool _showMjpegBoard = false;
  StreamSubscription? _scoreSub;
  StreamSubscription? _statusSub;
  String? _bannerLegWonText;
  Timer? _legBannerTimer;

  @override
  void initState() {
    super.initState();
    _initWebRtc();
    _listenToLocalBoardScores();
    _listenToDartRetrieval();
  }

  void _maybeStartWebRtcForState(RemoteMatchInProgress state) {
    if (!_webrtc.isInitialized) return;
    if (!_webrtcStarted && state.snapshot.players.length >= 2) {
      _webrtcStarted = true;
      final isHost =
          state.snapshot.players.first.playerId == widget.myPlayerId;
      if (isHost) {
        for (final p in state.snapshot.players) {
          if (p.playerId != widget.myPlayerId) {
            _webrtc.startAsHost(
              myPlayerId: widget.myPlayerId,
              opponentPlayerId: p.playerId,
            );
          }
        }
      }
    }
  }

  Future<void> _initWebRtc() async {
    await _webrtc.init(
      onSignal: (signal) {
        if (mounted) {
          context.read<RemoteMatchBloc>().add(SendWebRtcSignalEvent(signal));
        }
      },
      onRemoteStream: () {
        if (mounted) setState(() {});
      },
    );

    if (mounted) {
      setState(() {});
      final currentState = context.read<RemoteMatchBloc>().state;
      if (currentState is RemoteMatchInProgress) {
        _maybeStartWebRtcForState(currentState);
      }
      if (_webrtc.localRenderer.srcObject == null) {
        final perms = await _webrtc.checkPermissions();
        final camDenied = perms[Permission.camera]?.isDenied == true ||
            perms[Permission.camera]?.isPermanentlyDenied == true;
        final micDenied = perms[Permission.microphone]?.isDenied == true ||
            perms[Permission.microphone]?.isPermanentlyDenied == true;
        if ((camDenied || micDenied) && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Camera/microphone permission denied. Video stream disabled.',
              ),
              action: SnackBarAction(
                label: 'Settings',
                onPressed: () => _webrtc.openSettings(),
              ),
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    }
  }

  void _listenToLocalBoardScores() {
    try {
      final dartboardRepo = context.read<DartboardRepository>();
      _scoreSub = dartboardRepo.streamScores().listen((score) {
        final state = context.read<RemoteMatchBloc>().state;
        if (state is RemoteMatchInProgress && state.isMyTurn) {
          final slotIndex = state.myStagedThrows.length;
          if (slotIndex < 3) {
            context.read<RemoteMatchBloc>().add(
              StageThrowEvent(
                slotIndex: slotIndex,
                sector: score.section.value,
                multiplier: score.multiplicity.value,
                coordX: score.coords.x,
                coordY: score.coords.y,
              ),
            );

            if (score.hasHitZoomJpeg() && score.hitZoomJpeg.isNotEmpty) {
              context.read<RemoteMatchBloc>().add(
                SendHitZoomEvent(
                  HitZoomData(
                    sector: score.section.value,
                    slotIndex: slotIndex,
                    imageJpeg: score.hitZoomJpeg,
                  ),
                ),
              );
            }
          }
        }
      });
    } catch (_) {}
  }

  void _listenToDartRetrieval() {
    try {
      final dartboardRepo = context.read<DartboardRepository>();
      _statusSub = dartboardRepo.streamSystemStatus().listen((status) {
        if (status.state == SystemStatus_State.OVERMOTION_DETECTED) {
          final state = context.read<RemoteMatchBloc>().state;
          if (state is RemoteMatchInProgress &&
              state.isMyTurn &&
              state.myStagedThrows.isNotEmpty) {
            context.read<RemoteMatchBloc>().add(const CommitTurnEvent());
          }
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _legBannerTimer?.cancel();
    _scoreSub?.cancel();
    _statusSub?.cancel();
    _webrtc.dispose();
    super.dispose();
  }

  void _showLegWonBanner(String winnerName, int legNumber) {
    setState(() {
      _bannerLegWonText = "Leg $legNumber won by $winnerName!";
    });
    _legBannerTimer?.cancel();
    _legBannerTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _bannerLegWonText = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Remote Match'),
            Text(
              'Room ${widget.matchCode}',
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.primaryCyan,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            tooltip: 'Match Statistics',
            onPressed: () {
              final state = context.read<RemoteMatchBloc>().state;
              if (state is RemoteMatchInProgress) {
                _showStatsModal(context, state.snapshot.players);
              }
            },
          ),
          IconButton(
            icon: Icon(
              _webrtc.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
            ),
            color: _webrtc.isMuted
                ? AppTheme.accentCoral
                : AppTheme.accentEmerald,
            tooltip: _webrtc.isMuted ? 'Unmute' : 'Mute',
            onPressed: () {
              setState(() {
                _webrtc.toggleMute();
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app_rounded),
            tooltip: 'Exit Match',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: BlocConsumer<RemoteMatchBloc, RemoteMatchState>(
        listener: (context, state) {
          if (state is RemoteMatchFinished) {
            _showFinishedDialog(context, state);
          } else if (state is RemoteMatchInProgress) {
            // Setup WebRTC host/mesh connections once WebRTC is initialized
            _maybeStartWebRtcForState(state);

            // Route video focus to active player
            _webrtc.setActiveRemotePlayer(state.snapshot.activePlayerId);

            if (state.latestWebRtcSignal != null &&
                (state.latestWebRtcSignal!.toPlayerId == widget.myPlayerId ||
                    state.latestWebRtcSignal!.toPlayerId.isEmpty)) {
              _webrtc.handleSignal(
                state.latestWebRtcSignal!,
                myPlayerId: widget.myPlayerId,
              );
            }

            if (state.lastLegWonPlayerId != null) {
              final winner = state.snapshot.players
                  .where((p) => p.playerId == state.lastLegWonPlayerId)
                  .firstOrNull;
              final winnerName = winner != null && winner.displayName.isNotEmpty
                  ? winner.displayName
                  : 'Opponent';
              _showLegWonBanner(winnerName, state.snapshot.currentLeg);
            }

            if (state.lastBustPlayerId != null) {
              final isMe = state.lastBustPlayerId == widget.myPlayerId;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isMe ? 'Bust! Turn ended.' : 'Opponent busted!'),
                  backgroundColor: AppTheme.accentCoral,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          }
        },
        builder: (context, state) {
          if (state is RemoteMatchInitial || state is RemoteMatchConnecting) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: AppTheme.primaryCyan),
                  const SizedBox(height: 16),
                  Text(
                    'Connecting to Room ${widget.matchCode}...',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }
          if (state is RemoteMatchError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: GlassContainer(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppTheme.accentCoral,
                          size: 40,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Match Connection Error',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Back to Lobby'),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Retry'),
                              onPressed: () {
                                context.read<RemoteMatchBloc>().add(
                                  StartRemoteMatch(
                                    matchId: widget.matchId,
                                    myPlayerId: widget.myPlayerId,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          if (state is RemoteMatchInProgress) {
            return _buildMatchLayout(context, state);
          }
          if (state is RemoteMatchFinished) {
            return Center(
              child: Text(
                state.didIWin ? 'Victory!' : 'Match Finished',
                style: AppTheme.scoreDisplay(fontSize: 32),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildMatchLayout(BuildContext context, RemoteMatchInProgress state) {
    return Column(
      children: [
        if (state.isReconnecting)
          Container(
            width: double.infinity,
            color: AppTheme.accentAmber,
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
            child: const Text(
              'Connection lost — reconnecting to game server...',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        if (state.disconnectedPlayerId != null)
          Container(
            width: double.infinity,
            color: AppTheme.accentCoral,
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
            child: Text(
              'Opponent disconnected — waiting 60s Grace Window...',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        if (_bannerLegWonText != null)
          Container(
            width: double.infinity,
            color: AppTheme.accentEmerald,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            child: Text(
              _bannerLegWonText!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF061018), fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Column(
                children: [
                  _buildActiveFocusVideoArea(context, state),
                  _buildScoreboardStrip(state),
                  Expanded(
                    child: state.isMyTurn
                        ? _buildTurnInputArea(context, state)
                        : _buildOpponentWaitingArea(context, state),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveFocusVideoArea(
    BuildContext context,
    RemoteMatchInProgress state,
  ) {
    String mjpegUrl = 'http://127.0.0.1:8082/stream?cam_id=0';
    try {
      final dartboardRepo = context.read<DartboardRepository>();
      final host = dartboardRepo.host;
      if (host.isNotEmpty) {
        mjpegUrl = 'http://$host:8082/stream?cam_id=0';
      }
    } catch (_) {}

    final activePlayer = state.activePlayerScoreState;
    final activeName = activePlayer != null && activePlayer.displayName.isNotEmpty
        ? activePlayer.displayName
        : 'Opponent';

    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.bgDeep,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: _showMjpegBoard
                ? MjpegStreamView(streamUrl: mjpegUrl)
                : (_webrtc.remoteRenderer.srcObject != null
                      ? RTCVideoView(
                          _webrtc.remoteRenderer,
                          objectFit:
                              RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                        )
                      : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                state.isMyTurn
                                    ? Icons.videocam_rounded
                                    : Icons.live_tv_rounded,
                                color: Colors.white38,
                                size: 32,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                state.isMyTurn
                                    ? 'Your Turn · Board / Face Camera Active'
                                    : "Waiting for $activeName's Video Stream...",
                                style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )),
          ),

          // Picture-in-picture Viewport: Local Player Cam
          Positioned(
            right: 10,
            top: 10,
            child: Container(
              width: 70,
              height: 90,
              decoration: BoxDecoration(
                color: AppTheme.surfaceSlate,
                border: Border.all(color: Colors.white24),
                borderRadius: BorderRadius.circular(10),
              ),
              clipBehavior: Clip.antiAlias,
              child: _webrtc.localRenderer.srcObject != null
                  ? RTCVideoView(
                      _webrtc.localRenderer,
                      mirror: true,
                      objectFit:
                          RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                    )
                  : Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () async {
                          await _webrtc.startLocalCapture();
                          if (mounted) {
                            setState(() {});
                            if (_webrtc.localRenderer.srcObject == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    'Camera/microphone permission needed for video streaming.',
                                  ),
                                  action: SnackBarAction(
                                    label: 'Settings',
                                    onPressed: () => _webrtc.openSettings(),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        child: const Center(
                          child: Tooltip(
                            message: 'Camera inactive. Tap to enable.',
                            child: Icon(
                              Icons.videocam_off_rounded,
                              color: Colors.white38,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),

          // Stream Toggle button (Board vs Opponent cam)
          Positioned(
            left: 10,
            top: 10,
            child: Material(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(10),
              child: IconButton(
                icon: Icon(
                  _showMjpegBoard ? Icons.person_rounded : Icons.radar_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                tooltip: _showMjpegBoard ? 'Show Opponent' : 'Show Board',
                onPressed: () =>
                    setState(() => _showMjpegBoard = !_showMjpegBoard),
              ),
            ),
          ),

          // Hit Zoom Snapshot Card Overlay
          if (state.latestHitZoom != null &&
              state.latestHitZoom!.imageJpeg.isNotEmpty)
            Positioned(
              left: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.primaryCyan),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.memory(
                        Uint8List.fromList(state.latestHitZoom!.imageJpeg),
                        width: 58,
                        height: 58,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Dart ${state.latestHitZoom!.slotIndex + 1}: S${state.latestHitZoom!.sector}',
                      style: AppTheme.monoMetric(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryCyan,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildScoreboardStrip(RemoteMatchInProgress state) {
    final isCricket =
        state.snapshot.config.gameType == GameType.GAME_TYPE_CRICKET;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        children: state.snapshot.players.map((p) {
          final isCurrent = p.playerId == state.snapshot.activePlayerId;
          final isMe = p.playerId == widget.myPlayerId;
          final displayName = p.displayName.isNotEmpty
              ? p.displayName
              : (isMe ? 'You' : 'Opponent');

          return GlassContainer(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            borderColor: isCurrent
                ? AppTheme.primaryCyan.withValues(alpha: 0.8)
                : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isCurrent)
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryCyan,
                          shape: BoxShape.circle,
                        ),
                      ),
                    Text(
                      displayName + (isMe ? ' (You)' : ''),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isCurrent ? AppTheme.primaryCyan : Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${p.currentScore}',
                  style: AppTheme.scoreDisplay(
                    fontSize: 26,
                    color: isCurrent ? Colors.white : Colors.white70,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${p.legsWon}L',
                      style: AppTheme.monoMetric(
                        fontSize: 11,
                        color: AppTheme.accentEmerald,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${p.average.toStringAsFixed(1)} Avg',
                      style: const TextStyle(fontSize: 11, color: Colors.white54),
                    ),
                  ],
                ),
                if (isCricket && p.cricketHits.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 3,
                    children: p.cricketHits.entries.map((entry) {
                      final needed = state.snapshot.config.cricket.neededToOpen > 0
                          ? state.snapshot.config.cricket.neededToOpen
                          : 3;
                      final isClosed = entry.value >= needed;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: isClosed
                              ? AppTheme.accentEmerald.withValues(alpha: 0.2)
                              : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${entry.key == 25 ? 'B' : entry.key}:${entry.value}',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: isClosed ? AppTheme.accentEmerald : Colors.white60,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTurnInputArea(
    BuildContext context,
    RemoteMatchInProgress state,
  ) {
    final isX01 = state.snapshot.config.gameType == GameType.GAME_TYPE_X01;
    final currentThrws = state.myStagedThrows.map((t) => Thrw(
      id: const drift.Value.absent(),
      section: t.sector,
      multiplicity: Multiplicity.values[t.multiplier],
      xCoord: drift.Value(t.coordX),
      yCoord: drift.Value(t.coordY),
    )).toList();

    return SingleChildScrollView(
      child: TurnDialogSelect(
        thrws: currentThrws,
        turnSelect: (_) {
          context.read<RemoteMatchBloc>().add(const CommitTurnEvent());
        },
        syncThrws: (thrws) {
          for (int i = 0; i < 3; i++) {
            if (i < thrws.length) {
              final t = thrws[i];
              context.read<RemoteMatchBloc>().add(
                StageThrowEvent(
                  slotIndex: i,
                  sector: t.section.value,
                  multiplier: t.multiplicity.value,
                  coordX: (t.xCoord.present && t.xCoord.value != null) ? t.xCoord.value! : 0.0,
                  coordY: (t.yCoord.present && t.yCoord.value != null) ? t.yCoord.value! : 0.0,
                ),
              );
            } else if (state.myStagedThrows.any((st) => st.slotIndex == i)) {
              context.read<RemoteMatchBloc>().add(ClearSlotEvent(i));
            }
          }
        },
        hints: (currentList) {
          if (isX01 && state.myScoreState != null) {
            int rem = state.myScoreState!.currentScore;
            for (final t in currentList) {
              rem -= t.simpleScore();
            }
            final hintList = checkouts[rem];
            if (hintList != null && hintList.isNotEmpty) {
              return List.generate(
                3,
                (i) => i < currentList.length
                    ? ""
                    : ((i - currentList.length) < hintList.length
                        ? hintList[i - currentList.length]
                        : ""),
              );
            }
          }
          return ["", "", ""];
        },
        remainingScore: isX01 ? state.myScoreState?.currentScore : null,
        outType: state.snapshot.config.x01.outRule == InOutRule.SINGLE
            ? InOutType.single
            : (state.snapshot.config.x01.outRule == InOutRule.MASTER
                ? InOutType.master
                : InOutType.double),
      ),
    );
  }

  Widget _buildOpponentWaitingArea(
    BuildContext context,
    RemoteMatchInProgress state,
  ) {
    final activePlayer = state.activePlayerScoreState;
    final activeName = activePlayer != null && activePlayer.displayName.isNotEmpty
        ? activePlayer.displayName
        : 'Opponent';

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLiveOpponentThrowStaging(state),
          const SizedBox(height: 16),
          GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTheme.primaryCyan,
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  "$activeName's Turn · Staging Live",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveOpponentThrowStaging(RemoteMatchInProgress state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (idx) {
        final t = state.opponentStagedThrows
            .where((e) => e.slotIndex == idx)
            .firstOrNull;
        String label = '--';
        if (t != null) {
          final prefix = t.multiplier == 2
              ? 'D'
              : (t.multiplier == 3 ? 'T' : (t.multiplier == 0 ? 'M' : ''));
          label = t.sector == 25
              ? (t.multiplier == 2 ? '50' : '25')
              : (t.multiplier == 0 ? 'Miss' : '$prefix${t.sector}');
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6.0),
          child: Container(
            width: 80,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: t != null
                  ? AppTheme.primaryCyan.withValues(alpha: 0.16)
                  : AppTheme.surfaceSlate.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: t != null ? AppTheme.primaryCyan : AppTheme.borderSubtle,
                width: t != null ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Dart ${idx + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    color: t != null ? AppTheme.primaryCyan : Colors.white54,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: AppTheme.monoMetric(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: t != null ? Colors.white : Colors.white38,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  void _showStatsModal(BuildContext context, List<PlayerScoreState> players) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceElevated,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('MATCH STATISTICS', style: AppTheme.sectionLabel()),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...players.map((p) {
                  final isMe = p.playerId == widget.myPlayerId;
                  final name = p.displayName.isNotEmpty
                      ? p.displayName
                      : (isMe ? 'You' : 'Opponent');

                  final dartsList = p.matchThrows.map((t) => Thrw(
                    id: const drift.Value.absent(),
                    section: t.sector,
                    multiplicity: Multiplicity.values[t.multiplier],
                    xCoord: drift.Value(t.coordX),
                    yCoord: drift.Value(t.coordY),
                  )).toList();

                  final List<ThrwStats> statsList = [];
                  for (final t in dartsList) {
                    final existing = statsList
                        .where((s) => s.thrw.section.value == t.section.value && s.thrw.multiplicity == t.multiplicity)
                        .firstOrNull;
                    if (existing != null) {
                      existing.count++;
                    } else {
                      statsList.add(ThrwStats(1, t));
                    }
                  }

                  return GlassContainer(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name + (isMe ? ' (You)' : ''),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildStatBadge(
                              '3-Dart Avg',
                              p.average.toStringAsFixed(1),
                              AppTheme.primaryCyan,
                            ),
                            _buildStatBadge(
                              'First 9',
                              p.firstNineAverage.toStringAsFixed(1),
                              Colors.white70,
                            ),
                            _buildStatBadge(
                              'Checkout',
                              '${p.checkoutPercentage.toStringAsFixed(0)}%',
                              AppTheme.accentEmerald,
                            ),
                            _buildStatBadge('60+', '${p.plus60}', Colors.white60),
                            _buildStatBadge('80+', '${p.plus80}', Colors.white60),
                            _buildStatBadge('100+', '${p.plus100}', Colors.white70),
                            _buildStatBadge('140+', '${p.plus140}', AppTheme.accentAmber),
                            _buildStatBadge('180', '${p.plus180}', AppTheme.accentCoral),
                          ],
                        ),
                        if (dartsList.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Center(
                            child: SizedBox(
                              height: 160,
                              child: HeatMap(statsList, dartsList),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatBadge(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.white60)),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTheme.monoMetric(fontSize: 13, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }

  void _showFinishedDialog(BuildContext context, RemoteMatchFinished state) {
    final isHost = state.finalSnapshot.players.isNotEmpty &&
        state.finalSnapshot.players.first.playerId == widget.myPlayerId;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(state.didIWin ? 'Victory!' : 'Match Finished'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              state.didIWin
                  ? 'You won the match!'
                  : 'Winner: ${state.winnerPlayerId}',
            ),
            const SizedBox(height: 16),
            ...state.finalSnapshot.players.map((p) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(p.displayName.isNotEmpty ? p.displayName : p.playerId),
                    Text('${p.legsWon} Legs · ${p.average.toStringAsFixed(1)} Avg'),
                  ],
                ),
              );
            }),
          ],
        ),
        actions: [
          if (isHost)
            ElevatedButton.icon(
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Rematch in Lobby'),
              onPressed: () {
                context.read<RemoteLobbyBloc>().add(const RematchRequested());
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
            ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Return to Lobby'),
          ),
        ],
      ),
    );
  }
}
