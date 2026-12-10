import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/dartboard/dartboard_bloc.dart';
import '../bloc/dartboard/dartboard_event.dart';
import '../bloc/dartboard/dartboard_state.dart';
import '../data/repositories/dartboard_repository.dart';
import '../generated/service.pbenum.dart';
import '../generated/service.pb.dart';
import '../theme/app_theme.dart';
import 'board_picker_sheet.dart';
import 'domain_port_input.dart';

class SystemStatusPill extends StatefulWidget {
  const SystemStatusPill({Key? key}) : super(key: key);

  @override
  State<SystemStatusPill> createState() => _SystemStatusPillState();
}

class _SystemStatusPillState extends State<SystemStatusPill> {
  int? _lastHandledPromptId;
  bool _isPickerOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = context.read<DartboardBloc>().state;
      if (state is BoardSelectionRequired) {
        _openStartupPicker(context, state);
      }
    });
  }

  Future<void> _openStartupPicker(
    BuildContext context,
    BoardSelectionRequired state,
  ) async {
    if (_isPickerOpen || _lastHandledPromptId == state.requestId) return;
    _lastHandledPromptId = state.requestId;
    _isPickerOpen = true;
    try {
      await showBoardPickerSheet(
        context,
        bloc: context.read<DartboardBloc>(),
        initialBoards: state.boards,
        startScanning: false,
        isStartupPrompt: true,
      );
    } finally {
      _isPickerOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DartboardBloc, DartboardState>(
      listenWhen: (_, current) => current is BoardSelectionRequired,
      listener: (context, state) {
        if (state is BoardSelectionRequired) {
          _openStartupPicker(context, state);
        }
      },
      builder: (context, state) {
        final info = _resolveStatus(state);
        final hasCalibrationWarning =
            state.systemStatus?.cameraStatuses.any(
              (cam) => cam.calibrationSuspect,
            ) ??
            false;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _showStatusDetails(context, state),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: info.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: info.color.withValues(alpha: 0.45),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: info.color.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: info.color,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: info.color.withValues(alpha: 0.7),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      info.label,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (hasCalibrationWarning) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 14,
                        color: AppTheme.accentAmber,
                      ),
                    ],
                  ],
                ),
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
        color: AppTheme.primaryCyan,
      );
    }

    if (connState == BoardConnectionState.disconnected ||
        connState == BoardConnectionState.error) {
      return const _StatusDisplayInfo(
        label: "Offline",
        color: AppTheme.accentCoral,
      );
    }

    if (status != null) {
      switch (status.state) {
        case SystemStatus_State.IDLE:
          return const _StatusDisplayInfo(
            label: "Ready",
            color: AppTheme.accentEmerald,
          );
        case SystemStatus_State.MOTION_DETECTED:
          return const _StatusDisplayInfo(
            label: "Motion",
            color: AppTheme.accentAmber,
          );
        case SystemStatus_State.PROCESSING_DART:
          return const _StatusDisplayInfo(
            label: "Scoring...",
            color: AppTheme.primaryCyan,
          );
        case SystemStatus_State.OVERMOTION_DETECTED:
          return const _StatusDisplayInfo(
            label: "Movement",
            color: Colors.deepOrangeAccent,
          );
        case SystemStatus_State.TRIANGULATION_FAILED:
          return const _StatusDisplayInfo(
            label: "Triangulation Failed",
            color: AppTheme.accentCoral,
          );
        case SystemStatus_State.CALIBRATING:
          return const _StatusDisplayInfo(
            label: "Calibrating",
            color: AppTheme.primaryCyan,
          );
        case SystemStatus_State.ERROR:
          return const _StatusDisplayInfo(
            label: "Error",
            color: AppTheme.accentCoral,
          );
        default:
          return const _StatusDisplayInfo(
            label: "Connected",
            color: AppTheme.accentEmerald,
          );
      }
    }

    return const _StatusDisplayInfo(
      label: "Connected",
      color: AppTheme.accentEmerald,
    );
  }

  void _showStatusDetails(BuildContext context, DartboardState state) {
    final bloc = BlocProvider.of<DartboardBloc>(context);
    final repo = bloc.repository;
    final status = state.systemStatus;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: AppTheme.borderSubtle, width: 1),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Board Telemetry",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                            color: Colors.white,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: repo.isConnected
                                ? AppTheme.accentEmerald.withValues(alpha: 0.16)
                                : AppTheme.accentCoral.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: repo.isConnected
                                  ? AppTheme.accentEmerald.withValues(alpha: 0.4)
                                  : AppTheme.accentCoral.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            repo.isConnected ? "Connected" : "Disconnected",
                            style: TextStyle(
                              color: repo.isConnected
                                  ? AppTheme.accentEmerald
                                  : AppTheme.accentCoral,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.dns_outlined,
                                size: 16,
                                color: Colors.white54,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  repo.boardName.isNotEmpty
                                      ? "${repo.boardName} (${repo.host}:${repo.port})"
                                      : "Endpoint: ${repo.host.isEmpty ? 'Auto-discovery' : repo.host}:${repo.port}",
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.monoMetric(
                                    fontSize: 13,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (status != null) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(
                                  Icons.speed_rounded,
                                  size: 16,
                                  color: AppTheme.primaryCyan,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "Pipeline throughput: ${status.systemFps.toStringAsFixed(1)} FPS",
                                  style: AppTheme.monoMetric(
                                    fontSize: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (status != null && status.message.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              status.message,
                              style: const TextStyle(
                                color: AppTheme.accentAmber,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (status != null && status.cameraStatuses.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        "Optical sensors",
                        style: AppTheme.sectionLabel(),
                      ),
                      const SizedBox(height: 8),
                      ...status.cameraStatuses.map((cam) {
                        final isSuspect = cam.calibrationSuspect;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isSuspect
                                ? AppTheme.accentAmber.withValues(alpha: 0.08)
                                : Colors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSuspect
                                  ? AppTheme.accentAmber.withValues(alpha: 0.5)
                                  : AppTheme.borderSubtle,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    cam.connected
                                        ? (isSuspect
                                            ? Icons.warning_amber_rounded
                                            : Icons.videocam_rounded)
                                        : Icons.videocam_off_rounded,
                                    color: !cam.connected
                                        ? AppTheme.accentCoral
                                        : isSuspect
                                            ? AppTheme.accentAmber
                                            : AppTheme.accentEmerald,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      "Camera ${cam.camId}",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (isSuspect) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.accentAmber.withValues(
                                          alpha: 0.18,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        "Cal Suspect",
                                        style: AppTheme.monoMetric(
                                          fontSize: 11,
                                          color: AppTheme.accentAmber,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Text(
                                    "${cam.fps.toStringAsFixed(1)} FPS",
                                    style: AppTheme.monoMetric(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  if (cam.droppedFrames > 0) ...[
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.accentAmber.withValues(
                                          alpha: 0.15,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        "Drop ${cam.droppedFrames}",
                                        style: AppTheme.monoMetric(
                                          fontSize: 11,
                                          color: AppTheme.accentAmber,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (isSuspect &&
                                  cam.calibrationWarning.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  cam.calibrationWarning,
                                  style: const TextStyle(
                                    color: AppTheme.accentAmber,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.radar_rounded, size: 18),
                            label: const Text("Scan mDNS"),
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              showBoardPickerSheet(
                                context,
                                bloc: bloc,
                                startScanning: true,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.lan_outlined, size: 18),
                            label: const Text("Manual IP"),
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _showIpDialog(context, bloc);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: const Text("Camera Calibration"),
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
