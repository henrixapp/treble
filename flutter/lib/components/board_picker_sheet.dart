import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../bloc/dartboard/dartboard_bloc.dart';
import '../bloc/dartboard/dartboard_event.dart';
import '../data/repositories/dartboard_repository.dart';
import '../theme/app_theme.dart';
import 'domain_port_input.dart';

/// Shows a modal bottom sheet allowing the user to pick a discovered Board Server.
Future<void> showBoardPickerSheet(
  BuildContext context, {
  required DartboardBloc bloc,
  List<DiscoveredBoard> initialBoards = const [],
  bool startScanning = true,
  bool isStartupPrompt = false,
}) async {
  var selectedOrHandled = false;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppTheme.surfaceElevated,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: AppTheme.borderSubtle),
    ),
    builder: (sheetContext) {
      return BoardPickerSheet(
        bloc: bloc,
        initialBoards: initialBoards,
        startScanning: startScanning,
        isStartupPrompt: isStartupPrompt,
        onBoardSelected: (board) {
          selectedOrHandled = true;
          bloc.add(
            ConnectToBoardRequest(
              board.host,
              board.port,
              boardName: board.name,
            ),
          );
          Navigator.pop(sheetContext);
        },
        onManualIp: () {
          selectedOrHandled = true;
          Navigator.pop(sheetContext);
          _showManualIpDialog(context, bloc);
        },
        onContinueOffline: () {
          selectedOrHandled = true;
          bloc.add(const DismissBoardSelection());
          Navigator.pop(sheetContext);
        },
      );
    },
  );
  if (!selectedOrHandled && isStartupPrompt) {
    bloc.add(const DismissBoardSelection());
  }
}

void _showManualIpDialog(BuildContext context, DartboardBloc bloc) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Connect to Board Server'),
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

class BoardPickerSheet extends StatefulWidget {
  final DartboardBloc bloc;
  final List<DiscoveredBoard> initialBoards;
  final bool startScanning;
  final bool isStartupPrompt;
  final ValueChanged<DiscoveredBoard> onBoardSelected;
  final VoidCallback onManualIp;
  final VoidCallback onContinueOffline;

  const BoardPickerSheet({
    super.key,
    required this.bloc,
    this.initialBoards = const [],
    this.startScanning = true,
    this.isStartupPrompt = false,
    required this.onBoardSelected,
    required this.onManualIp,
    required this.onContinueOffline,
  });

  @override
  State<BoardPickerSheet> createState() => _BoardPickerSheetState();
}

class _BoardPickerSheetState extends State<BoardPickerSheet> {
  final List<DiscoveredBoard> _boards = [];
  StreamSubscription<DiscoveredBoard>? _scanSub;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _mergeBoards(widget.initialBoards);
    if (widget.startScanning) {
      _startScan();
    }
  }

  void _mergeBoards(Iterable<DiscoveredBoard> incoming) {
    for (final board in incoming) {
      final key = board.id.toLowerCase();
      final idx = _boards.indexWhere((b) => b.id.toLowerCase() == key);
      if (idx >= 0) {
        _boards[idx] = board;
      } else {
        _boards.add(board);
      }
    }
  }

  void _startScan() {
    _scanSub?.cancel();
    setState(() {
      _boards.clear();
      _isScanning = true;
    });

    _scanSub = widget.bloc.repository
        .scanBoards(timeout: const Duration(seconds: 5))
        .listen(
          (board) {
            if (!mounted) return;
            setState(() {
              _mergeBoards([board]);
            });
          },
          onError: (_) {
            if (!mounted) return;
            setState(() {
              _isScanning = false;
            });
          },
          onDone: () {
            if (!mounted) return;
            setState(() {
              _isScanning = false;
            });
          },
        );
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = widget.bloc.repository;
    final maxListHeight = MediaQuery.of(context).size.height * 0.42;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryCyan.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.radar_rounded,
                    color: AppTheme.primaryCyan,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select Board Server',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isScanning
                            ? 'Scanning local network via mDNS...'
                            : widget.isStartupPrompt
                                ? 'Multiple boards detected on your network'
                                : 'Choose a board to connect',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white54),
                  tooltip: 'Close',
                  onPressed: widget.isStartupPrompt
                      ? widget.onContinueOffline
                      : () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isScanning)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  minHeight: 3,
                  color: AppTheme.primaryCyan,
                  backgroundColor: Colors.white10,
                ),
              )
            else
              const Divider(height: 3, thickness: 1, color: AppTheme.borderSubtle),
            const SizedBox(height: 14),
            if (_boards.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Column(
                  children: [
                    Icon(
                      _isScanning
                          ? Icons.wifi_tethering_rounded
                          : Icons.sensors_off_rounded,
                      color: Colors.white54,
                      size: 28,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isScanning
                          ? 'Listening for Board Servers...'
                          : 'No Board Servers found on the local network.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxListHeight),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _boards.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final board = _boards[index];
                    final isCurrent = repo.isConnected &&
                        repo.host == board.host &&
                        repo.port == board.port;

                    return Material(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => widget.onBoardSelected(board),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isCurrent
                                  ? AppTheme.accentEmerald.withValues(alpha: 0.5)
                                  : AppTheme.borderSubtle,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                board.isMock
                                    ? Icons.science_outlined
                                    : Icons.developer_board_rounded,
                                color: isCurrent
                                    ? AppTheme.accentEmerald
                                    : AppTheme.primaryCyan,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            board.name,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        if (board.isMock) ...[
                                          const SizedBox(width: 8),
                                          _BadgePill(
                                            label: 'Mock Board',
                                            color: AppTheme.accentAmber,
                                          ),
                                        ],
                                        if (isCurrent) ...[
                                          const SizedBox(width: 8),
                                          _BadgePill(
                                            label: 'Connected',
                                            color: AppTheme.accentEmerald,
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      board.version.isNotEmpty
                                          ? '${board.host}:${board.port} · v${board.version}'
                                          : '${board.host}:${board.port}',
                                      style: AppTheme.monoMetric(
                                        fontSize: 12,
                                        color: Colors.white60,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(_isScanning ? 'Scanning...' : 'Rescan'),
                    onPressed: _isScanning ? null : _startScan,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.lan_outlined, size: 18),
                    label: const Text('Manual IP'),
                    onPressed: widget.onManualIp,
                  ),
                ),
              ],
            ),
            if (widget.isStartupPrompt) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: widget.onContinueOffline,
                child: const Text(
                  'Continue offline (manual scoring)',
                  style: TextStyle(color: Colors.white60),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  final String label;
  final Color color;

  const _BadgePill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
