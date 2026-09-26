import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/dartboard/dartboard_bloc.dart';
import '../bloc/dartboard/dartboard_event.dart';
import '../bloc/dartboard/dartboard_state.dart';
import '../data/repositories/dartboard_repository.dart';
import '../generated/service.pbenum.dart';
import '../generated/service.pb.dart';
import 'domain_port_input.dart';

class SystemStatusPill extends StatelessWidget {
  const SystemStatusPill({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DartboardBloc, DartboardState>(
      builder: (context, state) {
        final info = _resolveStatus(state);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _showStatusDetails(context, state),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: info.color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: info.color.withValues(alpha: 0.7),
                  width: 1.2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: info.color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: info.color.withValues(alpha: 0.6),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    info.label,
                    style: TextStyle(
                      color: info.color,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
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

  _StatusDisplayInfo _resolveStatus(DartboardState state) {
    final connState = state.connectionState;
    final status = state.systemStatus;

    if (connState == BoardConnectionState.connecting) {
      return _StatusDisplayInfo(
        label: "Connecting...",
        color: Colors.lightBlueAccent,
      );
    }

    if (connState == BoardConnectionState.disconnected ||
        connState == BoardConnectionState.error) {
      return _StatusDisplayInfo(
        label: "Offline",
        color: Colors.redAccent,
      );
    }

    if (status != null) {
      switch (status.state) {
        case SystemStatus_State.IDLE:
          return _StatusDisplayInfo(
            label: "Ready",
            color: Colors.greenAccent,
          );
        case SystemStatus_State.MOTION_DETECTED:
          return _StatusDisplayInfo(
            label: "Motion",
            color: Colors.amberAccent,
          );
        case SystemStatus_State.PROCESSING_DART:
          return _StatusDisplayInfo(
            label: "Scoring...",
            color: Colors.cyanAccent,
          );
        case SystemStatus_State.OVERMOTION_DETECTED:
          return _StatusDisplayInfo(
            label: "Movement",
            color: Colors.deepOrangeAccent,
          );
        case SystemStatus_State.CALIBRATING:
          return _StatusDisplayInfo(
            label: "Calibrating",
            color: Colors.purpleAccent,
          );
        case SystemStatus_State.ERROR:
          return _StatusDisplayInfo(
            label: "Error",
            color: Colors.redAccent,
          );
        default:
          return _StatusDisplayInfo(
            label: "Connected",
            color: Colors.greenAccent,
          );
      }
    }

    return _StatusDisplayInfo(
      label: "Connected",
      color: Colors.greenAccent,
    );
  }

  void _showStatusDetails(BuildContext context, DartboardState state) {
    final bloc = BlocProvider.of<DartboardBloc>(context);
    final repo = bloc.repository;
    final status = state.systemStatus;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Board Status",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: repo.isConnected
                                ? Colors.green.withValues(alpha: 0.2)
                                : Colors.red.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            repo.isConnected ? "CONNECTED" : "DISCONNECTED",
                            style: TextStyle(
                              color: repo.isConnected
                                  ? Colors.greenAccent
                                  : Colors.redAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Server: ${repo.host.isEmpty ? 'Not set' : repo.host}:${repo.port}",
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    if (status != null && status.message.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        status.message,
                        style: const TextStyle(
                          color: Colors.amberAccent,
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    if (status != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.speed, size: 18, color: Colors.white70),
                          const SizedBox(width: 6),
                          Text(
                            "System FPS: ${status.systemFps.toStringAsFixed(1)}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (status.cameraStatuses.isNotEmpty) ...[
                        const Text(
                          "Cameras:",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...status.cameraStatuses.map((cam) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  cam.connected
                                      ? Icons.videocam
                                      : Icons.videocam_off,
                                  color: cam.connected
                                      ? Colors.greenAccent
                                      : Colors.redAccent,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    cam.camId,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Text(
                                  "${cam.fps.toStringAsFixed(1)} FPS",
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                                if (cam.droppedFrames > 0) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    "Drop: ${cam.droppedFrames}",
                                    style: const TextStyle(
                                      color: Colors.orangeAccent,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ],
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text("Scan (mDNS)"),
                            onPressed: () {
                              bloc.add(const TriggerAutoReconnect());
                              Navigator.pop(sheetContext);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.settings_ethernet, size: 18),
                            label: const Text("Set IP"),
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _showIpDialog(context, bloc);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.camera_alt, size: 18),
                      label: const Text("Board Calibration & Cameras"),
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        Navigator.pushNamed(context, '/boardManagement');
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showIpDialog(BuildContext context, DartboardBloc bloc) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Connect to TrebleServer"),
          content: DomainPortInput(
            onSubmit: (domain, port) {
              bloc.add(ConnectToBoardRequest(domain, port));
              Navigator.pop(dialogContext);
            },
          ),
        );
      },
    );
  }
}

class _StatusDisplayInfo {
  final String label;
  final Color color;
  const _StatusDisplayInfo({required this.label, required this.color});
}
