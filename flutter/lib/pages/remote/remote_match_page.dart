import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:drift/drift.dart' as drift;
import '../../bloc/remote/remote_lobby_bloc.dart';
import '../../bloc/remote/remote_lobby_event.dart';
import '../../bloc/remote/remote_match_bloc.dart';
import '../../bloc/remote/remote_match_event.dart';
import '../../bloc/remote/remote_match_state.dart';
import '../../components/dartboard.dart';
import '../../components/glass_container.dart';
import '../../components/heatmap.dart';
import '../../components/mjpeg_stream_view.dart';
import '../../components/treble_app_bar_title.dart';
import '../../components/turn_select_dialog.dart';
import '../../data/repositories/dartboard_repository.dart';
import '../../data/repositories/remote_game_repository.dart';
import '../../data/turn_feedback_tracker.dart';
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
      )..add(StartRemoteMatch(
          matchId: matchId,
          myPlayerId: myPlayerId,
          config: config,
        )),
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
  final TurnFeedbackTracker _feedbackTracker = TurnFeedbackTracker();
  bool _webrtcStarted = false;
  bool _showLiveStreamPanel = false;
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
            _feedbackTracker.recordCameraScore(slotIndex, score);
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

  void _submitRemoteTurnFeedback(RemoteMatchInProgress state) {
    if (_feedbackTracker.isEmpty) return;
    try {
      final dartboardRepo = context.read<DartboardRepository>();
      final slots = state.myStagedThrows
          .map(
            (t) => (
              section: t.sector,
              multiplicity: Multiplicity.values[t.multiplier],
            ),
          )
          .toList();
      final outcomes = _feedbackTracker.buildOutcomes(slots);
      _feedbackTracker.clear();
      unawaited(dartboardRepo.submitTurnFeedback(outcomes));
    } catch (_) {
      _feedbackTracker.clear();
    }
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
            _submitRemoteTurnFeedback(state);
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

  String _formatDartThrow(DartThrow? t, {int? fallbackSector}) {
    if (t == null) {
      if (fallbackSector != null) {
        return fallbackSector == 25
            ? 'Bull'
            : (fallbackSector == 0 ? 'Miss' : 'S$fallbackSector');
      }
      return '--';
    }
    if (t.multiplier == 0 || t.sector == 0) return 'Miss';
    if (t.sector == 25) return t.multiplier == 2 ? '50' : '25';
    final prefix = t.multiplier == 2 ? 'D' : (t.multiplier == 3 ? 'T' : '');
    return '$prefix${t.sector}';
  }

  int _dartThrowPoints(DartThrow t) {
    if (t.multiplier == 0 || t.sector == 0) return 0;
    return t.sector * t.multiplier;
  }

  Future<void> _confirmAndLeaveRemoteMatch(
    BuildContext context, {
    required bool goHome,
  }) async {
    final isInProgress =
        context.read<RemoteMatchBloc>().state is RemoteMatchInProgress;
    if (!isInProgress) {
      if (goHome) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        Navigator.of(context).pop();
      }
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave remote match?'),
        content: const Text(
          'Leaving this match early may forfeit your current game progress.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentCoral,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Leave Match'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      if (goHome) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isInProgress = context.select<RemoteMatchBloc, bool>(
      (b) => b.state is RemoteMatchInProgress,
    );

    return PopScope(
      canPop: !isInProgress,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isInProgress) {
          _confirmAndLeaveRemoteMatch(context, goHome: false);
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: TrebleAppBarTitle(
          onTap: () => _confirmAndLeaveRemoteMatch(context, goHome: true),
          titleWidget: Column(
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
            onPressed: () => _confirmAndLeaveRemoteMatch(context, goHome: false),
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
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        if (state.disconnectedPlayerId != null)
          Container(
            width: double.infinity,
            color: AppTheme.accentCoral,
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
            child: const Text(
              'Opponent disconnected — waiting 60s Grace Window...',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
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
              style: const TextStyle(
                color: Color(0xFF061018),
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        _buildScoreboardStrip(state),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isTwoColumn = constraints.maxWidth >= 700;
                  if (isTwoColumn) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 1,
                            child: _buildLeftBoardColumn(
                              context,
                              state,
                              isCompact: false,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 1,
                            child: _buildRightControlsColumn(
                              context,
                              state,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(10, 4, 10, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildLeftBoardColumn(
                          context,
                          state,
                          isCompact: true,
                        ),
                        const SizedBox(height: 12),
                        _buildRightControlsColumn(
                          context,
                          state,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeftBoardColumn(
    BuildContext context,
    RemoteMatchInProgress state, {
    required bool isCompact,
  }) {
    if (isCompact) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 340,
            child: _buildDartboardCard(context, state),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 190,
            child: _buildBottomVisualPanel(context, state),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 6,
          child: _buildDartboardCard(context, state),
        ),
        const SizedBox(height: 10),
        Expanded(
          flex: 4,
          child: _buildBottomVisualPanel(context, state),
        ),
      ],
    );
  }

  Widget _buildDartboardCard(
    BuildContext context,
    RemoteMatchInProgress state,
  ) {
    final activeThrows =
        state.isMyTurn ? state.myStagedThrows : state.opponentStagedThrows;
    final activePlayer = state.activePlayerScoreState;
    final activeName =
        activePlayer != null && activePlayer.displayName.isNotEmpty
            ? activePlayer.displayName
            : (state.isMyTurn ? 'You' : 'Opponent');

    final Map<String, Color> sectorHighlights = {};
    final List<Thrw> pinThrows = [];

    for (final t in activeThrows) {
      if (t.sector > 0 && t.multiplier > 0) {
        sectorHighlights['${t.sector}_${t.multiplier}'] =
            AppTheme.primaryCyan.withValues(alpha: 0.55);
      }
      final hasCoords = t.coordX != 0.0 || t.coordY != 0.0 || t.sector == 25;
      if (hasCoords) {
        pinThrows.add(
          Thrw(
            id: const drift.Value.absent(),
            section: t.sector,
            multiplicity: Multiplicity.values[t.multiplier.clamp(0, 3)],
            xCoord: drift.Value(t.coordX),
            yCoord: drift.Value(t.coordY),
          ),
        );
      }
    }

    return GlassContainer(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: state.isMyTurn
                          ? AppTheme.primaryCyan
                          : AppTheme.accentAmber,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    state.isMyTurn
                        ? 'YOUR TURN · DARTBOARD'
                        : "${activeName.toUpperCase()}'S TURN · DARTBOARD",
                    style: AppTheme.sectionLabel(
                      fontSize: 11,
                      color: state.isMyTurn
                          ? AppTheme.primaryCyan
                          : Colors.white70,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Text(
                  '${activeThrows.length}/3 Hits',
                  style: AppTheme.monoMetric(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxBoardWidth = constraints.maxWidth * 0.56;
                final availableSide = min(
                  maxBoardWidth,
                  constraints.maxHeight,
                );
                final boardSize = (availableSide - 8.0).clamp(120.0, 340.0);
                final boardScale = 57800.0 / (boardSize * 0.92);

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: _buildCurrentPlayerNextToBoard(
                        context,
                        state,
                        activePlayer,
                        activeName,
                        activeThrows,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 6,
                      child: Center(
                        child: SizedBox(
                          width: boardSize,
                          height: boardSize,
                          child: CustomPaint(
                            size: Size(boardSize, boardSize),
                            foregroundPainter: LinePainter(
                              sectorHighlights,
                              boardScale,
                              pinThrows,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPlayerNextToBoard(
    BuildContext context,
    RemoteMatchInProgress state,
    RemotePlayerState? activePlayer,
    String activeName,
    List<DartThrow> activeThrows,
  ) {
    final isMe = state.isMyTurn;
    final accentColor = isMe ? AppTheme.primaryCyan : AppTheme.accentAmber;
    final currentScore = activePlayer?.currentScore ?? 0;
    final turnStagedScore = activeThrows.fold<int>(
      0,
      (sum, t) => sum + _dartThrowPoints(t),
    );
    final isX01 = state.snapshot.config.gameMode.toLowerCase() != 'cricket';
    final liveRemaining = isX01
        ? (currentScore - turnStagedScore).clamp(0, currentScore)
        : currentScore + turnStagedScore;
    final legsWon = activePlayer?.legsWon ?? 0;
    final avg = activePlayer != null
        ? activePlayer.average.toStringAsFixed(1)
        : '0.0';
    final checkoutPct = activePlayer != null
        ? '${activePlayer.checkoutPercentage.toStringAsFixed(0)}%'
        : '0%';

    final initials = activeName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.bgDeep.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Video of the current player above name and score
            SizedBox(
              height: 115,
              child: _buildCurrentPlayerVideoBox(context, state, activeName),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.5),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials.isNotEmpty ? initials : '?',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: accentColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activeName + (isMe ? ' (You)' : ''),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          letterSpacing: -0.3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Current thrower',
                        style: TextStyle(
                          color: accentColor.withValues(alpha: 0.9),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${activeThrows.isNotEmpty && isX01 ? liveRemaining : currentScore}',
                    style: AppTheme.scoreDisplay(
                      fontSize: 32,
                      color: Colors.white,
                    ),
                  ),
                  if (activeThrows.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        isX01
                            ? 'Start: $currentScore (-$turnStagedScore)'
                            : 'Turn: +$turnStagedScore',
                        style: AppTheme.monoMetric(
                          fontSize: 11,
                          color: accentColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                _buildStatBadge('Legs', '${legsWon}L', AppTheme.accentEmerald),
                _buildStatBadge('3-Dart Avg', avg, AppTheme.primaryCyan),
                _buildStatBadge('Checkout', checkoutPct, Colors.white70),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPlayerVideoBox(
    BuildContext context,
    RemoteMatchInProgress state,
    String activeName,
  ) {
    String mjpegUrl = 'http://127.0.0.1:8082/stream?cam_id=0';
    try {
      final dartboardRepo = context.read<DartboardRepository>();
      final host = dartboardRepo.host;
      if (host.isNotEmpty) {
        mjpegUrl = 'http://$host:8082/stream?cam_id=0';
      }
    } catch (_) {}

    final isMe = state.isMyTurn;
    final hasLocalVideo = _webrtc.localRenderer.srcObject != null;
    final hasRemoteVideo = _webrtc.remoteRenderer.srcObject != null;

    Widget videoContent;
    if (_showMjpegBoard) {
      videoContent = MjpegStreamView(streamUrl: mjpegUrl);
    } else if (isMe) {
      if (hasLocalVideo) {
        videoContent = RTCVideoView(
          _webrtc.localRenderer,
          mirror: true,
          objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
        );
      } else {
        videoContent = Material(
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.videocam_off_rounded,
                    color: Colors.white38,
                    size: 24,
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tap to enable camera',
                    style: TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    } else {
      if (hasRemoteVideo) {
        videoContent = RTCVideoView(
          _webrtc.remoteRenderer,
          objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
        );
      } else {
        videoContent = Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.live_tv_rounded,
                color: Colors.white38,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                "$activeName's Video",
                style: const TextStyle(color: Colors.white54, fontSize: 10),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceSlate,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          videoContent,
          Positioned(
            right: 6,
            top: 6,
            child: Material(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () =>
                    setState(() => _showMjpegBoard = !_showMjpegBoard),
                child: Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: Tooltip(
                    message: _showMjpegBoard ? 'Show Player Cam' : 'Show Board Cam',
                    child: Icon(
                      _showMjpegBoard
                          ? Icons.person_rounded
                          : Icons.radar_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomVisualPanel(
    BuildContext context,
    RemoteMatchInProgress state,
  ) {
    return GlassContainer(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _showLiveStreamPanel
                        ? Icons.videocam_rounded
                        : Icons.center_focus_strong_rounded,
                    size: 16,
                    color: AppTheme.primaryCyan,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _showLiveStreamPanel
                        ? 'LIVE CAMERA STREAM'
                        : 'TURN HIT ZOOMS (CLICK TO ENLARGE)',
                    style: AppTheme.sectionLabel(fontSize: 11),
                  ),
                ],
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: AppTheme.borderSubtle),
                  ),
                ),
                icon: Icon(
                  _showLiveStreamPanel
                      ? Icons.photo_library_outlined
                      : Icons.videocam_outlined,
                  size: 15,
                  color: AppTheme.primaryCyan,
                ),
                label: Text(
                  _showLiveStreamPanel ? 'Hit Zooms' : 'Live Video',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                onPressed: () {
                  setState(() {
                    _showLiveStreamPanel = !_showLiveStreamPanel;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _showLiveStreamPanel
                ? _buildActiveFocusVideoArea(context, state)
                : _buildTurnHitZoomRow(context, state),
          ),
        ],
      ),
    );
  }

  Widget _buildTurnHitZoomRow(
    BuildContext context,
    RemoteMatchInProgress state,
  ) {
    final activeThrows =
        state.isMyTurn ? state.myStagedThrows : state.opponentStagedThrows;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(3, (slotIdx) {
        final zoom = state.turnHitZooms[slotIdx];
        final stagedThrow = activeThrows
            .where((t) => t.slotIndex == slotIdx)
            .firstOrNull;
        final hasImage = zoom != null && zoom.imageJpeg.isNotEmpty;
        final label = _formatDartThrow(
          stagedThrow,
          fallbackSector: zoom?.sector,
        );

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: slotIdx == 0 ? 0 : 4,
              right: slotIdx == 2 ? 0 : 4,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: hasImage
                    ? () => _showHitZoomEnlargedDialog(
                          context,
                          zoom,
                          stagedThrow,
                          slotIdx,
                        )
                    : null,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.bgDeep.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: hasImage
                          ? AppTheme.primaryCyan.withValues(alpha: 0.7)
                          : (stagedThrow != null
                              ? Colors.white24
                              : AppTheme.borderSubtle),
                      width: hasImage ? 1.4 : 1.0,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (hasImage)
                        Image.memory(
                          Uint8List.fromList(zoom.imageJpeg),
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                        )
                      else
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                stagedThrow != null
                                    ? Icons.ads_click_rounded
                                    : Icons.crop_free_rounded,
                                color: Colors.white24,
                                size: 24,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                stagedThrow != null ? label : 'No Hit Image',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: stagedThrow != null
                                      ? FontWeight.w700
                                      : FontWeight.normal,
                                  color: stagedThrow != null
                                      ? Colors.white70
                                      : Colors.white38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      // Top-left Dart badge
                      Positioned(
                        left: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.68),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Dart ${slotIdx + 1}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                      if (hasImage)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.zoom_in_rounded,
                              size: 14,
                              color: AppTheme.primaryCyan,
                            ),
                          ),
                        ),
                      // Bottom score strip
                      if (hasImage || stagedThrow != null)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 6,
                            ),
                            color: Colors.black.withValues(alpha: 0.72),
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              style: AppTheme.monoMetric(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryCyan,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  void _showHitZoomEnlargedDialog(
    BuildContext context,
    HitZoomData zoom,
    DartThrow? stagedThrow,
    int slotIdx,
  ) {
    final label = _formatDartThrow(stagedThrow, fallbackSector: zoom.sector);
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: AppTheme.surfaceElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppTheme.primaryCyan, width: 1.5),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.center_focus_strong_rounded,
                            color: AppTheme.primaryCyan,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Dart ${slotIdx + 1} · $label',
                            style: AppTheme.monoMetric(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AspectRatio(
                      aspectRatio: 1.0,
                      child: InteractiveViewer(
                        minScale: 1.0,
                        maxScale: 4.0,
                        child: Image.memory(
                          Uint8List.fromList(zoom.imageJpeg),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
      decoration: BoxDecoration(
        color: AppTheme.bgDeep,
        borderRadius: BorderRadius.circular(12),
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
                                size: 28,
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
            right: 8,
            top: 8,
            child: Container(
              width: 64,
              height: 82,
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
            left: 8,
            top: 8,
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
        ],
      ),
    );
  }

  int _getCricketNeeded(GameConfig config) {
    if (config.settingsJson.isNotEmpty) {
      try {
        final s = jsonDecode(config.settingsJson);
        if (s is Map && s['needed_to_open'] != null) {
          return (s['needed_to_open'] as num).toInt();
        }
      } catch (_) {}
    }
    return 3;
  }

  InOutType _getOutType(GameConfig config) {
    if (config.settingsJson.isNotEmpty) {
      try {
        final s = jsonDecode(config.settingsJson);
        if (s is Map) {
          final rule =
              (s['out_rule'] ?? s['outType'])?.toString().toLowerCase();
          if (rule == 'single') return InOutType.single;
          if (rule == 'master') return InOutType.master;
        }
      } catch (_) {}
    }
    return InOutType.double;
  }

  Widget _buildScoreboardStrip(RemoteMatchInProgress state) {
    final isCricket =
        state.snapshot.config.gameMode.toLowerCase() == 'cricket';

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
                      final needed = _getCricketNeeded(state.snapshot.config);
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

  Widget _buildRightControlsColumn(
    BuildContext context,
    RemoteMatchInProgress state,
  ) {
    return GlassContainer(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: state.isMyTurn
          ? _buildTurnInputArea(context, state)
          : _buildOpponentWaitingArea(context, state),
    );
  }

  Widget _buildTurnInputArea(
    BuildContext context,
    RemoteMatchInProgress state,
  ) {
    final isX01 = state.snapshot.config.gameMode.toLowerCase() != 'cricket';
    final currentThrws = state.myStagedThrows.map((t) => Thrw(
      id: const drift.Value.absent(),
      section: t.sector,
      multiplicity: Multiplicity.values[t.multiplier],
      xCoord: drift.Value(t.coordX),
      yCoord: drift.Value(t.coordY),
    )).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: TurnDialogSelect(
            width: constraints.maxWidth,
            showBoardToggle: false,
            thrws: currentThrws,
            turnSelect: (_) {
              _submitRemoteTurnFeedback(state);
              context.read<RemoteMatchBloc>().add(const CommitTurnEvent());
            },
            syncThrws: (thrws) {
              _feedbackTracker.onSlotsUpdated(
                thrws
                    .map(
                      (t) => (
                        section: t.section.value,
                        multiplicity: t.multiplicity,
                      ),
                    )
                    .toList(),
              );
              for (int i = 0; i < 3; i++) {
                if (i < thrws.length) {
                  final t = thrws[i];
                  context.read<RemoteMatchBloc>().add(
                    StageThrowEvent(
                      slotIndex: i,
                      sector: t.section.value,
                      multiplier: t.multiplicity.value,
                      coordX: (t.xCoord.present && t.xCoord.value != null)
                          ? t.xCoord.value!
                          : 0.0,
                      coordY: (t.yCoord.present && t.yCoord.value != null)
                          ? t.yCoord.value!
                          : 0.0,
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
            outType: _getOutType(state.snapshot.config),
          ),
        );
      },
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
    final opponentTurnScore = state.opponentStagedThrows.fold<int>(
      0,
      (sum, t) => sum + _dartThrowPoints(t),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Text(
                    "Turn Score: $opponentTurnScore",
                    style: AppTheme.monoMetric(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.primaryCyan,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "$activeName Throwing...",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryCyan,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _buildLiveOpponentThrowStaging(state),
          const SizedBox(height: 24),
          Expanded(
            child: Center(
              child: GlassContainer(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.sensors_rounded,
                      color: AppTheme.primaryCyan,
                      size: 32,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "$activeName's Turn · Live Staging",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Watch hits appear live on the dartboard and hit zoom panel.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveOpponentThrowStaging(RemoteMatchInProgress state) {
    return Row(
      children: List.generate(3, (idx) {
        final t = state.opponentStagedThrows
            .where((e) => e.slotIndex == idx)
            .firstOrNull;
        final label = _formatDartThrow(t);
        final pts = t != null ? _dartThrowPoints(t) : 0;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              decoration: BoxDecoration(
                color: t != null
                    ? AppTheme.primaryCyan.withValues(alpha: 0.16)
                    : AppTheme.surfaceSlate.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: t != null ? AppTheme.primaryCyan : AppTheme.borderSubtle,
                  width: t != null ? 1.8 : 1.0,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Dart ${idx + 1}',
                    style: TextStyle(
                      fontSize: 11,
                      color: t != null ? AppTheme.primaryCyan : Colors.white54,
                      fontWeight: t != null ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: AppTheme.monoMetric(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: t != null ? Colors.white : Colors.white38,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t != null ? '$pts pts' : 'waiting',
                    style: AppTheme.monoMetric(
                      fontSize: 10,
                      color: t != null ? Colors.white70 : Colors.white24,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  void _showStatsModal(BuildContext context, List<RemotePlayerState> players) {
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
                    final idx = statsList.indexWhere(
                      (s) => s.thrw.section.value == t.section.value && s.thrw.multiplicity == t.multiplicity,
                    );
                    if (idx != -1) {
                      final existing = statsList[idx];
                      statsList[idx] = ThrwStats(existing.count + 1, existing.thrw);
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
