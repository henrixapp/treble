import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/dartboard/dartboard_bloc.dart';
import '../bloc/dartboard/dartboard_event.dart';
import '../components/treble_app_bar_title.dart';
import '../generated/service.pbgrpc.dart';
import '../theme/app_theme.dart';

enum RingFilter { outside, treble, all }

const List<String> outsideCornerNames = [
  "outside1to20",
  "outside20to5",
  "outside5to12",
  "outside12to9",
  "outside9to14",
  "outside14to11",
  "outside11to8",
  "outside8to16",
  "outside16to7",
  "outside7to19",
  "outside19to3",
  "outside3to17",
  "outside17to2",
  "outside2to15",
  "outside15to10",
  "outside10to6",
  "outside6to13",
  "outside13to4",
  "outside4to18",
  "outside18to1",
];

const List<String> trebleCornerNames = [
  "treble1to20",
  "treble20to5",
  "treble5to12",
  "treble12to9",
  "treble9to14",
  "treble14to11",
  "treble11to8",
  "treble8to16",
  "treble16to7",
  "treble7to19",
  "treble19to3",
  "treble3to17",
  "treble17to2",
  "treble2to15",
  "treble15to10",
  "treble10to6",
  "treble6to13",
  "treble13to4",
  "treble4to18",
  "treble18to1",
];

final List<String> allCornerNames = [
  ...outsideCornerNames,
  ...trebleCornerNames,
];

class ClickableLabeler extends StatefulWidget {
  final CameraConfig cameraConfig;
  final Uint8List? initialImageBytes;

  const ClickableLabeler({
    super.key,
    required this.cameraConfig,
    this.initialImageBytes,
  });

  @override
  State<ClickableLabeler> createState() => _ClickableLabelerState();
}

class _ClickableLabelerState extends State<ClickableLabeler> {
  final TransformationController _controller = TransformationController();
  final Map<String, Offset> _placedCorners = {};

  Uint8List? _imageBytes;
  double _imageWidth = 1280;
  double _imageHeight = 720;

  RingFilter _ringFilter = RingFilter.outside;
  String _activeCorner = outsideCornerNames.first;
  CalibrationWireframe? _wireframe;

  bool _loadingImage = false;
  bool _autoDetecting = false;
  bool _saving = false;
  Timer? _wireframeDebounce;

  List<String> get _visibleCornerNames {
    switch (_ringFilter) {
      case RingFilter.outside:
        return outsideCornerNames;
      case RingFilter.treble:
        return trebleCornerNames;
      case RingFilter.all:
        return allCornerNames;
    }
  }

  int get _calibratedCount =>
      _visibleCornerNames.where(_placedCorners.containsKey).length;

  @override
  void initState() {
    super.initState();
    for (final c in widget.cameraConfig.corners) {
      if (allCornerNames.contains(c.name)) {
        _placedCorners[c.name] = Offset(c.imageCoord.x, c.imageCoord.y);
      }
    }
    if (_placedCorners.keys.any((name) => name.startsWith('treble'))) {
      _ringFilter = RingFilter.all;
    }
    _activeCorner = _nextUnplacedCorner(after: null) ?? _visibleCornerNames.first;

    if (widget.initialImageBytes != null) {
      _setImageBytes(widget.initialImageBytes!);
    } else {
      _reloadImage();
    }
    _scheduleWireframeUpdate(immediate: true);
  }

  @override
  void dispose() {
    _wireframeDebounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _setImageBytes(Uint8List bytes) {
    _imageBytes = bytes;
    ui.decodeImageFromList(bytes, (ui.Image img) {
      if (!mounted) return;
      setState(() {
        _imageWidth = img.width.toDouble();
        _imageHeight = img.height.toDouble();
      });
      img.dispose();
    });
  }

  Future<void> _reloadImage() async {
    setState(() => _loadingImage = true);
    try {
      final repo = context.read<DartboardBloc>().repository;
      final camImg = await repo.getCameraImage(widget.cameraConfig.camId);
      if (!mounted) return;
      final bytes = Uint8List.fromList(camImg.image.data);
      setState(() {
        _loadingImage = false;
      });
      _setImageBytes(bytes);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingImage = false);
      _showSnackBar('Failed to load camera image: $e', isError: true);
    }
  }

  List<Corner> _getPlacedCornerList() {
    final result = <Corner>[];
    for (final name in allCornerNames) {
      final pos = _placedCorners[name];
      if (pos != null) {
        result.add(
          Corner()
            ..name = name
            ..imageCoord = (Coordinate()
              ..x = pos.dx
              ..y = pos.dy),
        );
      }
    }
    return result;
  }

  void _scheduleWireframeUpdate({bool immediate = false}) {
    _wireframeDebounce?.cancel();
    if (immediate) {
      _fetchWireframe();
    } else {
      _wireframeDebounce = Timer(
        const Duration(milliseconds: 150),
        _fetchWireframe,
      );
    }
  }

  Future<void> _fetchWireframe() async {
    if (!mounted) return;
    try {
      final repo = context.read<DartboardBloc>().repository;
      final wf = await repo.getCalibrationWireframe(
        CameraConfig(corners: _getPlacedCornerList())
          ..camId = widget.cameraConfig.camId,
      );
      if (!mounted) return;
      setState(() => _wireframe = wf);
    } catch (_) {
      // Wireframe is best-effort visual feedback
    }
  }

  Future<void> _handleAutoDetect() async {
    setState(() => _autoDetecting = true);
    try {
      final repo = context.read<DartboardBloc>().repository;
      final detected = await repo.autoDetectCorners(widget.cameraConfig.camId);
      if (!mounted) return;

      if (detected.corners.isNotEmpty) {
        setState(() {
          _placedCorners.clear();
          for (final c in detected.corners) {
            if (allCornerNames.contains(c.name)) {
              _placedCorners[c.name] = Offset(c.imageCoord.x, c.imageCoord.y);
            }
          }
          if (detected.corners.any((c) => c.name.startsWith('treble'))) {
            _ringFilter = RingFilter.all;
          }
          _activeCorner =
              _nextUnplacedCorner(after: null) ?? _visibleCornerNames.first;
        });
        _scheduleWireframeUpdate(immediate: true);
        _showSnackBar(
          'Auto-detected ${detected.corners.length} corners. Review & save when ready.',
        );
      } else {
        _showSnackBar(
          'Could not auto-detect corners on current frame',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Auto-detection failed: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _autoDetecting = false);
      }
    }
  }

  void _rotateCornerLabels(int steps) {
    final n = outsideCornerNames.length;
    final updated = <String, Offset>{};
    for (final ring in [outsideCornerNames, trebleCornerNames]) {
      for (int i = 0; i < n; i++) {
        final srcIdx = ((i + steps) % n + n) % n;
        final srcName = ring[srcIdx];
        final dstName = ring[i];
        final coord = _placedCorners[srcName];
        if (coord != null) {
          updated[dstName] = coord;
        }
      }
    }
    setState(() {
      _placedCorners
        ..clear()
        ..addAll(updated);
    });
    _scheduleWireframeUpdate(immediate: true);
  }

  void _setRingFilter(RingFilter mode) {
    setState(() {
      _ringFilter = mode;
      final names = _visibleCornerNames;
      if (!names.contains(_activeCorner)) {
        if (mode == RingFilter.treble && _activeCorner.startsWith('outside')) {
          _activeCorner = _activeCorner.replaceFirst('outside', 'treble');
        } else if (mode == RingFilter.outside &&
            _activeCorner.startsWith('treble')) {
          _activeCorner = _activeCorner.replaceFirst('treble', 'outside');
        } else {
          _activeCorner = names.first;
        }
      }
    });
  }

  String? _nextUnplacedCorner({required String? after}) {
    final names = _visibleCornerNames;
    if (names.isEmpty) return null;
    final startIdx = after != null ? names.indexOf(after) : -1;
    for (int offset = 1; offset <= names.length; offset++) {
      final candidate = names[(startIdx + offset) % names.length];
      if (!_placedCorners.containsKey(candidate)) {
        return candidate;
      }
    }
    return names[(startIdx + 1) % names.length];
  }

  Future<void> _handleSave() async {
    setState(() => _saving = true);
    try {
      final bloc = context.read<DartboardBloc>();
      final cameraConfig = CameraConfig(corners: _getPlacedCornerList())
        ..camId = widget.cameraConfig.camId;
      final status = await bloc.repository.setBoardConfig(
        BoardConfig(cameraConfigs: [cameraConfig]),
      );
      if (!mounted) return;
      if (status.status == StatusType.SUCCESS) {
        bloc.add(const LoadBoardConfig());
        Navigator.of(context).pop(true);
      } else {
        setState(() => _saving = false);
        _showSnackBar(
          status.statusText.isNotEmpty
              ? status.statusText
              : 'Failed to save calibration',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showSnackBar('Failed to save calibration: $e', isError: true);
    }
  }

  void _showSnackBar(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: isError ? AppTheme.accentCoral : AppTheme.surfaceElevated,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _shortLabel(String cornerName) {
    if (cornerName.startsWith('outside')) {
      return cornerName.substring('outside'.length);
    }
    if (cornerName.startsWith('treble')) {
      return 'T${cornerName.substring('treble'.length)}';
    }
    return cornerName;
  }

  @override
  Widget build(BuildContext context) {
    final totalVisible = _visibleCornerNames.length;
    final isTrebleActive = _activeCorner.startsWith('treble');

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TrebleAppBarTitle(
          titleWidget: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Cam ${widget.cameraConfig.camId}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryCyan.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.primaryCyan.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      '$_calibratedCount / $totalVisible',
                      style: AppTheme.monoMetric(
                        fontSize: 11,
                        color: AppTheme.primaryCyan,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                'Active: ${_shortLabel(_activeCorner)} (${isTrebleActive ? "Treble" : "Outside"})',
                style: AppTheme.monoMetric(
                  fontSize: 11,
                  color: Colors.white60,
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset Zoom',
            icon: const Icon(Icons.fit_screen_rounded),
            onPressed: () {
              _controller.value = Matrix4.identity();
            },
          ),
          IconButton(
            tooltip: 'Reload Feed',
            icon: _loadingImage
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
            onPressed: _loadingImage ? null : _reloadImage,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilledButton.icon(
              onPressed: _saving ? null : _handleSave,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF061018),
                      ),
                    )
                  : const Icon(Icons.save_outlined, size: 18),
              label: const Text(
                'Save',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryCyan,
                foregroundColor: const Color(0xFF061018),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
      body: _imageBytes == null
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final widgetRatio =
                    constraints.maxWidth / constraints.maxHeight;
                final imageRatio = _imageWidth / _imageHeight;

                final double drawWidth = widgetRatio > imageRatio
                    ? constraints.maxHeight * imageRatio
                    : constraints.maxWidth;
                final double drawHeight = drawWidth / imageRatio;
                final double fileToWidgetScale = drawWidth / _imageWidth;

                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final currentZoom = _controller.value.getMaxScaleOnAxis();
                    final markerDiameter = (30.0 / currentZoom).clamp(6.0, 36.0);

                    return InteractiveViewer(
                      transformationController: _controller,
                      minScale: 0.5,
                      maxScale: 50.0,
                      child: Center(
                        child: SizedBox(
                          width: drawWidth,
                          height: drawHeight,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapUp: (details) {
                              final imgX =
                                  details.localPosition.dx / fileToWidgetScale;
                              final imgY =
                                  details.localPosition.dy / fileToWidgetScale;
                              setState(() {
                                _placedCorners[_activeCorner] =
                                    Offset(imgX, imgY);
                                _activeCorner = _nextUnplacedCorner(
                                      after: _activeCorner,
                                    ) ??
                                    _activeCorner;
                              });
                              _scheduleWireframeUpdate();
                            },
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned.fill(
                                  child: Image.memory(
                                    _imageBytes!,
                                    fit: BoxFit.fill,
                                    gaplessPlayback: true,
                                  ),
                                ),
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: CustomPaint(
                                      painter: _WireframePainter(
                                        wireframe: _wireframe,
                                        placedCorners: _placedCorners,
                                        scale: fileToWidgetScale,
                                        zoom: currentZoom,
                                      ),
                                    ),
                                  ),
                                ),
                                ..._visibleCornerNames
                                    .where(_placedCorners.containsKey)
                                    .map((name) {
                                  final coord = _placedCorners[name]!;
                                  final isSelected = _activeCorner == name;
                                  final isTreble = name.startsWith('treble');
                                  final baseColor = isSelected
                                      ? AppTheme.primaryCyan
                                      : (isTreble
                                          ? const Color(0xFF10B981)
                                          : AppTheme.accentCoral);

                                  return Positioned(
                                    left: coord.dx * fileToWidgetScale -
                                        markerDiameter / 2,
                                    top: coord.dy * fileToWidgetScale -
                                        markerDiameter / 2,
                                    child: GestureDetector(
                                      onPanUpdate: (details) {
                                        setState(() {
                                          _activeCorner = name;
                                          final prev = _placedCorners[name]!;
                                          _placedCorners[name] = Offset(
                                            (prev.dx +
                                                    details.delta.dx /
                                                        fileToWidgetScale)
                                                .clamp(0.0, _imageWidth),
                                            (prev.dy +
                                                    details.delta.dy /
                                                        fileToWidgetScale)
                                                .clamp(0.0, _imageHeight),
                                          );
                                        });
                                        _scheduleWireframeUpdate();
                                      },
                                      onTap: () {
                                        setState(() => _activeCorner = name);
                                        _showLabelPicker(name);
                                      },
                                      child: Container(
                                        width: markerDiameter,
                                        height: markerDiameter,
                                        decoration: BoxDecoration(
                                          color: baseColor.withValues(
                                            alpha: 0.88,
                                          ),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: (1.5 / currentZoom)
                                                .clamp(0.5, 2.0),
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              blurRadius: 4,
                                              color: Colors.black54,
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Text(
                                            _shortLabel(name),
                                            style: TextStyle(
                                              fontSize: (7.5 / currentZoom)
                                                  .clamp(2.5, 10.0),
                                              fontWeight: FontWeight.w800,
                                              color: isSelected
                                                  ? const Color(0xFF061018)
                                                  : Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surfaceElevated,
        border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              // Auto-Detect button
              ElevatedButton.icon(
                onPressed: _autoDetecting ? null : _handleAutoDetect,
                icon: _autoDetecting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_fix_high_rounded, size: 18),
                label: Text(_autoDetecting ? 'Detecting...' : 'Auto-Detect'),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      AppTheme.primaryCyan.withValues(alpha: 0.16),
                  foregroundColor: AppTheme.primaryCyan,
                  side: BorderSide(
                    color: AppTheme.primaryCyan.withValues(alpha: 0.45),
                  ),
                ),
              ),

              // Rotate CCW / CW
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: _placedCorners.isEmpty
                        ? null
                        : () => _rotateCornerLabels(-1),
                    icon: const Icon(Icons.rotate_left_rounded, size: 18),
                    label: const Text('CCW'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  OutlinedButton.icon(
                    onPressed: _placedCorners.isEmpty
                        ? null
                        : () => _rotateCornerLabels(1),
                    icon: const Icon(Icons.rotate_right_rounded, size: 18),
                    label: const Text('CW'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ),

              // Ring Filter
              SegmentedButton<RingFilter>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: RingFilter.outside,
                    label: Text('Outside', style: TextStyle(fontSize: 12)),
                  ),
                  ButtonSegment(
                    value: RingFilter.treble,
                    label: Text('Treble', style: TextStyle(fontSize: 12)),
                  ),
                  ButtonSegment(
                    value: RingFilter.all,
                    label: Text('All', style: TextStyle(fontSize: 12)),
                  ),
                ],
                selected: {_ringFilter},
                onSelectionChanged: (selection) {
                  _setRingFilter(selection.first);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLabelPicker(String cornerName) {
    final pos = _placedCorners[cornerName];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppTheme.borderSubtle),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  cornerName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: pos != null
                    ? Text(
                        'x: ${pos.dx.toStringAsFixed(1)}, y: ${pos.dy.toStringAsFixed(1)}',
                        style: AppTheme.monoMetric(
                          fontSize: 12,
                          color: AppTheme.primaryCyan,
                        ),
                      )
                    : null,
              ),
              ListTile(
                leading: const Icon(
                  Icons.my_location_rounded,
                  color: AppTheme.primaryCyan,
                ),
                title: const Text('Set as Active Corner'),
                onTap: () {
                  setState(() => _activeCorner = cornerName);
                  Navigator.pop(sheetContext);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.accentCoral,
                ),
                title: const Text(
                  'Remove Anchor Point',
                  style: TextStyle(color: AppTheme.accentCoral),
                ),
                onTap: () {
                  setState(() {
                    _placedCorners.remove(cornerName);
                    _activeCorner = cornerName;
                  });
                  Navigator.pop(sheetContext);
                  _scheduleWireframeUpdate(immediate: true);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WireframePainter extends CustomPainter {
  final CalibrationWireframe? wireframe;
  final Map<String, Offset> placedCorners;
  final double scale;
  final double zoom;

  _WireframePainter({
    required this.wireframe,
    required this.placedCorners,
    required this.scale,
    required this.zoom,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final wf = wireframe;
    if (wf != null && wf.valid) {
      // 1. Radial lines
      if (wf.radialLines.isNotEmpty) {
        final radialPaint = Paint()
          ..color = AppTheme.primaryCyan.withValues(alpha: 0.45)
          ..strokeWidth = (1.25 / zoom).clamp(0.5, 2.0)
          ..style = PaintingStyle.stroke;
        for (final line in wf.radialLines) {
          canvas.drawLine(
            Offset(line.a.x * scale, line.a.y * scale),
            Offset(line.b.x * scale, line.b.y * scale),
            radialPaint,
          );
        }
      }

      // 2. Outer double ring
      if (wf.outerRing.length > 1) {
        final outerPath = Path()
          ..moveTo(
            wf.outerRing.first.x * scale,
            wf.outerRing.first.y * scale,
          );
        for (int i = 1; i < wf.outerRing.length; i++) {
          outerPath.lineTo(
            wf.outerRing[i].x * scale,
            wf.outerRing[i].y * scale,
          );
        }
        outerPath.close();

        canvas.drawPath(
          outerPath,
          Paint()
            ..color = AppTheme.primaryCyan.withValues(alpha: 0.05)
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(
          outerPath,
          Paint()
            ..color = AppTheme.primaryCyan
            ..strokeWidth = (2.0 / zoom).clamp(0.8, 3.0)
            ..style = PaintingStyle.stroke,
        );
      }

      // 3. Treble ring (outer + inner)
      if (wf.trebleOuterRing.length > 1 && wf.trebleInnerRing.length > 1) {
        final bandPath = Path()
          ..fillType = PathFillType.evenOdd
          ..moveTo(
            wf.trebleOuterRing.first.x * scale,
            wf.trebleOuterRing.first.y * scale,
          );
        for (int i = 1; i < wf.trebleOuterRing.length; i++) {
          bandPath.lineTo(
            wf.trebleOuterRing[i].x * scale,
            wf.trebleOuterRing[i].y * scale,
          );
        }
        bandPath.close();

        bandPath.moveTo(
          wf.trebleInnerRing.last.x * scale,
          wf.trebleInnerRing.last.y * scale,
        );
        for (int i = wf.trebleInnerRing.length - 2; i >= 0; i--) {
          bandPath.lineTo(
            wf.trebleInnerRing[i].x * scale,
            wf.trebleInnerRing[i].y * scale,
          );
        }
        bandPath.close();

        const emerald = Color(0xFF10B981);
        canvas.drawPath(
          bandPath,
          Paint()
            ..color = emerald.withValues(alpha: 0.12)
            ..style = PaintingStyle.fill,
        );

        final trebleStroke = Paint()
          ..color = emerald
          ..strokeWidth = (1.5 / zoom).clamp(0.6, 2.5)
          ..style = PaintingStyle.stroke;

        final outerTreble = Path()
          ..moveTo(
            wf.trebleOuterRing.first.x * scale,
            wf.trebleOuterRing.first.y * scale,
          );
        for (int i = 1; i < wf.trebleOuterRing.length; i++) {
          outerTreble.lineTo(
            wf.trebleOuterRing[i].x * scale,
            wf.trebleOuterRing[i].y * scale,
          );
        }
        outerTreble.close();
        canvas.drawPath(outerTreble, trebleStroke);

        final innerTreble = Path()
          ..moveTo(
            wf.trebleInnerRing.first.x * scale,
            wf.trebleInnerRing.first.y * scale,
          );
        for (int i = 1; i < wf.trebleInnerRing.length; i++) {
          innerTreble.lineTo(
            wf.trebleInnerRing[i].x * scale,
            wf.trebleInnerRing[i].y * scale,
          );
        }
        innerTreble.close();
        canvas.drawPath(innerTreble, trebleStroke);
      }
      return;
    }

    // Fallback: polygon connecting placed outside corners
    final points = <Offset>[];
    for (final name in outsideCornerNames) {
      final pos = placedCorners[name];
      if (pos != null) {
        points.add(Offset(pos.dx * scale, pos.dy * scale));
      }
    }
    if (points.length >= 2) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      if (points.length >= 3) {
        path.close();
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = AppTheme.primaryCyan.withValues(alpha: 0.5)
          ..strokeWidth = (1.5 / zoom).clamp(0.7, 2.5)
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WireframePainter oldDelegate) => true;
}
