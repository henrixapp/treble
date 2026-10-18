import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../bloc/remote/remote_match_bloc.dart';
import '../../bloc/remote/remote_match_event.dart';
import '../../bloc/remote/remote_match_state.dart';
import '../../components/glass_container.dart';
import '../../components/mjpeg_stream_view.dart';
import '../../data/repositories/dartboard_repository.dart';
import '../../data/repositories/remote_game_repository.dart';
import '../../generated/remote_game.pb.dart';
import '../../services/webrtc_session_manager.dart';
import '../../theme/app_theme.dart';

class RemoteMatchPage extends StatelessWidget {
  final String matchId;
  final String myPlayerId;
  final GameConfig config;

  const RemoteMatchPage({
    Key? key,
    required this.matchId,
    required this.myPlayerId,
    required this.config,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RemoteMatchBloc(
        repository: context.read<RemoteGameRepository>(),
      )..add(StartRemoteMatch(matchId: matchId, myPlayerId: myPlayerId)),
      child: _RemoteMatchView(myPlayerId: myPlayerId),
    );
  }
}

class _RemoteMatchView extends StatefulWidget {
  final String myPlayerId;
  const _RemoteMatchView({Key? key, required this.myPlayerId})
    : super(key: key);

  @override
  State<_RemoteMatchView> createState() => _RemoteMatchViewState();
}

class _RemoteMatchViewState extends State<_RemoteMatchView> {
  final WebRtcSessionManager _webrtc = WebRtcSessionManager();
  bool _webrtcStarted = false;
  bool _showMjpegBoard = false;
  StreamSubscription? _scoreSub;

  @override
  void initState() {
    super.initState();
    _initWebRtc();
    _listenToLocalBoardScores();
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

  @override
  void dispose() {
    _scoreSub?.cancel();
    _webrtc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Remote Match'),
        actions: [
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
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: BlocConsumer<RemoteMatchBloc, RemoteMatchState>(
        listener: (context, state) {
          if (state is RemoteMatchFinished) {
            _showFinishedDialog(context, state);
          } else if (state is RemoteMatchInProgress) {
            if (!_webrtcStarted && state.snapshot.players.length >= 2) {
              _webrtcStarted = true;
              final isHost =
                  state.snapshot.players.first.playerId == widget.myPlayerId;
              final opp = state.opponentScoreState;
              if (isHost && opp != null) {
                _webrtc.startAsHost(
                  myPlayerId: widget.myPlayerId,
                  opponentPlayerId: opp.playerId,
                );
              }
            }

            if (state.latestWebRtcSignal != null &&
                state.latestWebRtcSignal!.toPlayerId == widget.myPlayerId) {
              _webrtc.handleSignal(
                state.latestWebRtcSignal!,
                myPlayerId: widget.myPlayerId,
              );
            }

            if (state.lastBustPlayerId != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Bust! Turn ended.'),
                  backgroundColor: AppTheme.accentCoral,
                ),
              );
            }
          }
        },
        builder: (context, state) {
          if (state is RemoteMatchConnecting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is RemoteMatchError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          if (state is RemoteMatchInProgress) {
            return _buildMatchLayout(context, state);
          }
          if (state is RemoteMatchFinished) {
            return Center(
              child: Text(
                state.didIWin ? 'Match Won' : 'Match Finished',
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
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: Column(
          children: [
            _buildActiveFocusVideoArea(context, state),
            _buildScoreboard(state),
            _buildLiveThrowStagingCards(state),
            if (state.isMyTurn)
              Expanded(child: _buildDartKeypad(context, state))
            else
              Expanded(
                child: Center(
                  child: GlassContainer(
                    width: 340,
                    height: 150,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.sensors_rounded,
                          size: 36,
                          color: AppTheme.primaryCyan,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Opponent's Turn",
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Watch live throw staging and video feed above",
                          style: TextStyle(color: Colors.white54, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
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

    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.bgDeep,
        borderRadius: BorderRadius.circular(18),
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
                                size: 36,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                state.isMyTurn
                                    ? 'Your Turn · Local Camera Active'
                                    : "Waiting for Opponent's Video Stream...",
                                style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        )),
          ),

          // Picture-in-picture Viewport: Local Player Cam
          Positioned(
            right: 12,
            top: 12,
            child: Container(
              width: 78,
              height: 102,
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
                  : const Center(
                      child: Icon(Icons.person_outline, color: Colors.white38),
                    ),
            ),
          ),

          // Stream Toggle button
          Positioned(
            left: 12,
            top: 12,
            child: Material(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(12),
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
              left: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.primaryCyan),
                  boxShadow: const [
                    BoxShadow(color: Colors.black54, blurRadius: 8),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.memory(
                        Uint8List.fromList(state.latestHitZoom!.imageJpeg),
                        width: 68,
                        height: 68,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 4),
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

  Widget _buildScoreboard(RemoteMatchInProgress state) {
    final myScore = state.myScoreState;
    final oppScore = state.opponentScoreState;
    final isCricket =
        state.snapshot.config.gameType == GameType.GAME_TYPE_CRICKET;

    return GlassContainer(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildPlayerScoreTile(
            title: 'YOU',
            score: myScore?.currentScore ?? 0,
            legs: myScore?.legsWon ?? 0,
            isCurrent: state.isMyTurn,
            isCricket: isCricket,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primaryCyan.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppTheme.primaryCyan.withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              'Leg ${state.snapshot.currentLeg + 1}',
              style: AppTheme.monoMetric(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryCyan,
              ),
            ),
          ),
          _buildPlayerScoreTile(
            title: 'OPPONENT',
            score: oppScore?.currentScore ?? 0,
            legs: oppScore?.legsWon ?? 0,
            isCurrent: !state.isMyTurn,
            isCricket: isCricket,
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerScoreTile({
    required String title,
    required int score,
    required int legs,
    required bool isCurrent,
    required bool isCricket,
  }) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isCurrent)
              Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.only(right: 6),
                decoration: const BoxDecoration(
                  color: AppTheme.primaryCyan,
                  shape: BoxShape.circle,
                ),
              ),
            Text(
              title,
              style: AppTheme.sectionLabel(
                fontSize: 11,
                color: isCurrent ? AppTheme.primaryCyan : Colors.white54,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$score',
          style: AppTheme.scoreDisplay(
            fontSize: 28,
            color: isCurrent ? Colors.white : Colors.white70,
          ),
        ),
        Text(
          '$legs Legs',
          style: AppTheme.monoMetric(
            fontSize: 11,
            color: AppTheme.accentEmerald,
          ),
        ),
      ],
    );
  }

  Widget _buildLiveThrowStagingCards(RemoteMatchInProgress state) {
    final activeThrows = state.isMyTurn
        ? state.myStagedThrows
        : state.opponentStagedThrows;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Row(
        children: List.generate(3, (idx) {
          final t = activeThrows.where((e) => e.slotIndex == idx).firstOrNull;
          String label = '--';
          if (t != null) {
            final prefix = t.multiplier == 2
                ? 'D'
                : (t.multiplier == 3 ? 'T' : (t.multiplier == 0 ? 'M' : ''));
            label = t.sector == 25
                ? (t.multiplier == 2 ? '50' : '25')
                : (t.multiplier == 0 ? 'Miss' : '$prefix${t.sector}');
          }
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: t != null
                      ? AppTheme.primaryCyan.withValues(alpha: 0.14)
                      : AppTheme.surfaceSlate.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: t != null
                        ? AppTheme.primaryCyan
                        : AppTheme.borderSubtle,
                    width: t != null ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'Dart ${idx + 1}',
                      style: TextStyle(
                        fontSize: 11,
                        color: t != null
                            ? AppTheme.primaryCyan
                            : Colors.white54,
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
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDartKeypad(BuildContext context, RemoteMatchInProgress state) {
    return _KeypadWidget(
      onThrowEntered: (sector, mult) {
        final currentSlot = state.myStagedThrows.length;
        if (currentSlot < 3) {
          context.read<RemoteMatchBloc>().add(
            StageThrowEvent(
              slotIndex: currentSlot,
              sector: sector,
              multiplier: mult,
            ),
          );
        }
      },
      onClear: () {
        if (state.myStagedThrows.isNotEmpty) {
          final lastSlot = state.myStagedThrows.last.slotIndex;
          context.read<RemoteMatchBloc>().add(ClearSlotEvent(lastSlot));
        }
      },
      onSubmitTurn: () {
        context.read<RemoteMatchBloc>().add(const CommitTurnEvent());
      },
    );
  }

  void _showFinishedDialog(BuildContext context, RemoteMatchFinished state) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(state.didIWin ? 'Victory' : 'Match Complete'),
        content: Text(
          state.didIWin
              ? 'You closed out the remote match.'
              : 'Your opponent won this match.',
        ),
        actions: [
          ElevatedButton(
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

class _KeypadWidget extends StatefulWidget {
  final void Function(int sector, int multiplier) onThrowEntered;
  final VoidCallback onClear;
  final VoidCallback onSubmitTurn;

  const _KeypadWidget({
    Key? key,
    required this.onThrowEntered,
    required this.onClear,
    required this.onSubmitTurn,
  }) : super(key: key);

  @override
  State<_KeypadWidget> createState() => _KeypadWidgetState();
}

class _KeypadWidgetState extends State<_KeypadWidget> {
  int _activeMultiplier = 1;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Column(
        children: [
          Row(
            children: [
              _buildMultiplierButton('Single', 1),
              _buildMultiplierButton('Double (D)', 2),
              _buildMultiplierButton('Treble (T)', 3),
              IconButton(
                icon: const Icon(Icons.backspace_outlined, size: 20),
                onPressed: widget.onClear,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                childAspectRatio: 1.65,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
              ),
              itemCount: 22,
              itemBuilder: (context, idx) {
                if (idx < 20) {
                  final sector = idx + 1;
                  return OutlinedButton(
                    style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => _enterThrow(sector),
                    child: Text(
                      '$sector',
                      style: AppTheme.monoMetric(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                } else if (idx == 20) {
                  return OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: AppTheme.boardRed.withValues(
                        alpha: 0.18,
                      ),
                      side: BorderSide(
                        color: AppTheme.boardRed.withValues(alpha: 0.5),
                      ),
                    ),
                    onPressed: () => _enterThrow(25),
                    child: Text(
                      'BULL',
                      style: AppTheme.monoMetric(
                        fontSize: 12,
                        color: AppTheme.accentCoral,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  );
                } else {
                  return OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: Colors.white.withValues(alpha: 0.04),
                    ),
                    onPressed: () {
                      widget.onThrowEntered(0, 0);
                      setState(() => _activeMultiplier = 1);
                    },
                    child: Text(
                      'MISS',
                      style: AppTheme.monoMetric(
                        fontSize: 12,
                        color: Colors.white54,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                }
              },
            ),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.arrow_forward_rounded),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
            ),
            onPressed: widget.onSubmitTurn,
            label: const Text('Submit Turn'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildMultiplierButton(String label, int mult) {
    final isSelected = _activeMultiplier == mult;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3.0),
        child: ChoiceChip(
          label: Text(label, style: const TextStyle(fontSize: 12)),
          selected: isSelected,
          onSelected: (sel) {
            if (sel) setState(() => _activeMultiplier = mult);
          },
        ),
      ),
    );
  }

  void _enterThrow(int sector) {
    widget.onThrowEntered(sector, _activeMultiplier);
    setState(() => _activeMultiplier = 1);
  }
}
