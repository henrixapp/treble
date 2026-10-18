import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../bloc/remote/remote_match_bloc.dart';
import '../../bloc/remote/remote_match_event.dart';
import '../../bloc/remote/remote_match_state.dart';
import '../../components/mjpeg_stream_view.dart';
import '../../data/repositories/dartboard_repository.dart';
import '../../data/repositories/remote_game_repository.dart';
import '../../generated/remote_game.pb.dart';
import '../../services/webrtc_session_manager.dart';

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
      child: _RemoteMatchView(
        myPlayerId: myPlayerId,
      ),
    );
  }
}

class _RemoteMatchView extends StatefulWidget {
  final String myPlayerId;
  const _RemoteMatchView({Key? key, required this.myPlayerId}) : super(key: key);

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
    // If DartboardRepository is available, auto-ingest darts and hit-zoom images
    try {
      final dartboardRepo = context.read<DartboardRepository>();
      _scoreSub = dartboardRepo.streamScores().listen((score) {
        final state = context.read<RemoteMatchBloc>().state;
        if (state is RemoteMatchInProgress && state.isMyTurn) {
          final slotIndex = state.myStagedThrows.length;
          if (slotIndex < 3) {
            context.read<RemoteMatchBloc>().add(StageThrowEvent(
                  slotIndex: slotIndex,
                  sector: score.section.value,
                  multiplier: score.multiplicity.value,
                  coordX: score.coords.x,
                  coordY: score.coords.y,
                ));

            if (score.hasHitZoomJpeg() && score.hitZoomJpeg.isNotEmpty) {
              context.read<RemoteMatchBloc>().add(SendHitZoomEvent(HitZoomData(
                    sector: score.section.value,
                    slotIndex: slotIndex,
                    imageJpeg: score.hitZoomJpeg,
                  )));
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
            icon: Icon(_webrtc.isMuted ? Icons.mic_off : Icons.mic),
            color: _webrtc.isMuted ? Colors.red : Colors.green,
            tooltip: _webrtc.isMuted ? 'Unmute' : 'Mute',
            onPressed: () {
              setState(() {
                _webrtc.toggleMute();
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: BlocConsumer<RemoteMatchBloc, RemoteMatchState>(
        listener: (context, state) {
          if (state is RemoteMatchFinished) {
            _showFinishedDialog(context, state);
          } else if (state is RemoteMatchInProgress) {
            // Start WebRTC session once snapshot is known
            if (!_webrtcStarted && state.snapshot.players.length >= 2) {
              _webrtcStarted = true;
              final isHost = state.snapshot.players.first.playerId == widget.myPlayerId;
              final opp = state.opponentScoreState;
              if (isHost && opp != null) {
                _webrtc.startAsHost(
                  myPlayerId: widget.myPlayerId,
                  opponentPlayerId: opp.playerId,
                );
              }
            }

            // Handle incoming remote WebRTC signal
            if (state.latestWebRtcSignal != null &&
                state.latestWebRtcSignal!.toPlayerId == widget.myPlayerId) {
              _webrtc.handleSignal(
                state.latestWebRtcSignal!,
                myPlayerId: widget.myPlayerId,
              );
            }

            if (state.lastBustPlayerId != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('BUST! Turn ended.'), backgroundColor: Colors.orange),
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
                state.didIWin ? '🏆 YOU WON!' : 'Match Finished',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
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
        _buildActiveFocusVideoArea(context, state),
        _buildScoreboard(state),
        _buildLiveThrowStagingCards(state),
        const Divider(height: 1),
        if (state.isMyTurn)
          Expanded(child: _buildDartKeypad(context, state))
        else
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.hourglass_top, size: 48, color: Colors.blueAccent),
                  const SizedBox(height: 12),
                  Text(
                    "Opponent's Turn",
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  const Text("Watch live throw staging and video stream above"),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActiveFocusVideoArea(BuildContext context, RemoteMatchInProgress state) {
    // URL for local Raspberry Pi MJPEG stream on port 8082
    String mjpegUrl = 'http://127.0.0.1:8082/stream?cam_id=0';
    try {
      final dartboardRepo = context.read<DartboardRepository>();
      final host = dartboardRepo.host;
      if (host.isNotEmpty) {
        mjpegUrl = 'http://$host:8082/stream?cam_id=0';
      }
    } catch (_) {}

    return Container(
      height: 220,
      color: Colors.black87,
      child: Stack(
        children: [
          // Main Video Viewport: Opponent WebRTC Stream or Local Board MJPEG
          Positioned.fill(
            child: _showMjpegBoard
                ? MjpegStreamView(streamUrl: mjpegUrl)
                : (_webrtc.remoteRenderer.srcObject != null
                    ? RTCVideoView(
                        _webrtc.remoteRenderer,
                        objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              state.isMyTurn ? Icons.videocam : Icons.live_tv,
                              color: Colors.white54,
                              size: 40,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.isMyTurn
                                  ? 'Your Turn - Local Camera Active'
                                  : "Waiting for Opponent's Video...",
                              style: const TextStyle(color: Colors.white70),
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
              width: 80,
              height: 106,
              decoration: BoxDecoration(
                color: Colors.black54,
                border: Border.all(color: Colors.white30),
                borderRadius: BorderRadius.circular(6),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: _webrtc.localRenderer.srcObject != null
                    ? RTCVideoView(
                        _webrtc.localRenderer,
                        mirror: true,
                        objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      )
                    : const Center(
                        child: Icon(Icons.person, color: Colors.white54),
                      ),
              ),
            ),
          ),

          // Stream Toggle button (Opponent Cam <-> Local Board MJPEG)
          Positioned(
            left: 12,
            top: 12,
            child: Material(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(20),
              child: IconButton(
                icon: Icon(
                  _showMjpegBoard ? Icons.person : Icons.circle_outlined,
                  color: Colors.white,
                  size: 20,
                ),
                tooltip: _showMjpegBoard ? 'Show Opponent' : 'Show Board',
                onPressed: () => setState(() => _showMjpegBoard = !_showMjpegBoard),
              ),
            ),
          ),

          // Hit Zoom Snapshot Card Overlay with animation
          if (state.latestHitZoom != null && state.latestHitZoom!.imageJpeg.isNotEmpty)
            Positioned(
              left: 12,
              bottom: 12,
              child: AnimatedOpacity(
                opacity: 1.0,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6)],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.memory(
                        Uint8List.fromList(state.latestHitZoom!.imageJpeg),
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Dart ${state.latestHitZoom!.slotIndex + 1}: S${state.latestHitZoom!.sector}',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87),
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

  Widget _buildScoreboard(RemoteMatchInProgress state) {
    final myScore = state.myScoreState;
    final oppScore = state.opponentScoreState;
    final isCricket = state.snapshot.config.gameType == GameType.GAME_TYPE_CRICKET;

    return Container(
      color: Colors.grey.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Leg ${state.snapshot.currentLeg + 1}',
              style: const TextStyle(fontWeight: FontWeight.bold),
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
          children: [
            if (isCurrent)
              const Icon(Icons.arrow_right, color: Colors.green, size: 20),
            Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
        Text(
          '$score',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: isCurrent ? Colors.green.shade800 : Colors.black87,
          ),
        ),
        Text('$legs Legs', style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ],
    );
  }

  Widget _buildLiveThrowStagingCards(RemoteMatchInProgress state) {
    final activeThrows = state.isMyTurn ? state.myStagedThrows : state.opponentStagedThrows;

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: List.generate(3, (idx) {
          final t = activeThrows.where((e) => e.slotIndex == idx).firstOrNull;
          String label = '-';
          if (t != null) {
            final prefix = t.multiplier == 2
                ? 'D'
                : (t.multiplier == 3 ? 'T' : (t.multiplier == 0 ? 'M' : 'S'));
            label = t.sector == 25 ? (t.multiplier == 2 ? 'D-BULL' : 'BULL') : '$prefix${t.sector}';
          }
          return Expanded(
            child: Card(
              color: t != null ? Colors.blue.shade50 : Colors.white,
              shape: RoundedRectangleBorder(
                side: BorderSide(
                  color: t != null ? Colors.blueAccent : Colors.grey.shade300,
                  width: t != null ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: [
                    Text('Dart ${idx + 1}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
          context.read<RemoteMatchBloc>().add(StageThrowEvent(
                slotIndex: currentSlot,
                sector: sector,
                multiplier: mult,
              ));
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
        title: Text(state.didIWin ? '🏆 Victory!' : 'Match Over'),
        content: Text(state.didIWin
            ? 'Congratulations! You won the remote match.'
            : 'Your opponent won the match. Better luck next time!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Back to Lobby'),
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
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        children: [
          Row(
            children: [
              _buildMultiplierButton('Single', 1),
              _buildMultiplierButton('Double (D)', 2),
              _buildMultiplierButton('Treble (T)', 3),
              IconButton(
                icon: const Icon(Icons.backspace_outlined),
                onPressed: widget.onClear,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                childAspectRatio: 1.6,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: 22,
              itemBuilder: (context, idx) {
                if (idx < 20) {
                  final sector = idx + 1;
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => _enterThrow(sector),
                    child: Text('$sector', style: const TextStyle(fontSize: 16)),
                  );
                } else if (idx == 20) {
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _enterThrow(25),
                    child: const Text('BULL'),
                  );
                } else {
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: Colors.grey.shade400,
                    ),
                    onPressed: () {
                      widget.onThrowEntered(0, 0);
                      setState(() => _activeMultiplier = 1);
                    },
                    child: const Text('MISS'),
                  );
                }
              },
            ),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.check_circle_outline),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: widget.onSubmitTurn,
            label: const Text('Submit Turn', style: TextStyle(fontSize: 16)),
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
        padding: const EdgeInsets.symmetric(horizontal: 2.0),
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
