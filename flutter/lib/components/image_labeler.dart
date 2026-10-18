import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/dartboard/dartboard_event.dart';
import '../generated/service.pbgrpc.dart';
import '../bloc/dartboard/dartboard_bloc.dart';
import '../theme/app_theme.dart';

class ClickableLabeler extends StatefulWidget {
  final Uint8List imageBytes;
  final CameraConfig camera_config;
  const ClickableLabeler(this.imageBytes, this.camera_config);

  @override
  _ClickableLabelerState createState() => _ClickableLabelerState();
}

class _ClickableLabelerState extends State<ClickableLabeler> {
  final TransformationController _controller = TransformationController();
  final List<String> names = [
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
  List<Corner> _points = [];
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _points = widget.camera_config.corners;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex != null
              ? "Anchor #${_selectedIndex! + 1}: ${_points[_selectedIndex!].name}"
              : "Tap board intersections (${_points.length}/${names.length})",
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final cameraConfig = CameraConfig(corners: _points)
            ..camId = widget.camera_config.camId;
          BlocProvider.of<DartboardBloc>(
            context,
          ).add(CameraConfigured(cameraConfig));
        },
        icon: const Icon(Icons.save_outlined),
        label: const Text(
          "Save Calibration",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: AppTheme.primaryCyan,
        foregroundColor: const Color(0xFF061018),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final img = Image.memory(widget.imageBytes);
          double widgetRatio = constraints.maxWidth / constraints.maxHeight;
          double imageRatio = 1280 / 720;

          double drawWidth;
          if (widgetRatio > imageRatio) {
            double drawHeight = constraints.maxHeight;
            drawWidth = drawHeight * imageRatio;
          } else {
            drawWidth = constraints.maxWidth;
          }
          double currentZoom = _controller.value.getMaxScaleOnAxis();
          double fileToWidgetScale = drawWidth / 1280;

          return InteractiveViewer(
            transformationController: _controller,
            minScale: 0.1,
            maxScale: 50.0,
            child: GestureDetector(
              onTapUp: (details1) {
                final details = _controller.toScene(details1.localPosition);
                final coord = Coordinate()
                  ..x = details.dx / fileToWidgetScale
                  ..y = details.dy / fileToWidgetScale;
                if (_points.length >= names.length) {
                  return;
                }
                final corner = Corner()
                  ..name = names[_points.length]
                  ..imageCoord = coord;

                setState(() {
                  _points.add(corner);
                  _selectedIndex = _points.length - 1;
                });
              },
              child: Stack(
                children: [
                  img,
                  ..._points.asMap().entries.map((entry) {
                    int idx = entry.key;
                    final isSelected = _selectedIndex == idx;
                    return Positioned(
                      left:
                          entry.value.imageCoord.x * fileToWidgetScale -
                          20 / currentZoom,
                      top:
                          entry.value.imageCoord.y * fileToWidgetScale -
                          20 / currentZoom,
                      child: GestureDetector(
                        onPanUpdate: (details) {
                          setState(() {
                            double scale = fileToWidgetScale;
                            _points[idx].imageCoord.x +=
                                (details.delta.dx / scale);
                            _points[idx].imageCoord.y +=
                                (details.delta.dy / scale);
                          });
                        },
                        onTap: () {
                          setState(() => _selectedIndex = idx);
                          _showLabelPicker(idx);
                        },
                        child: Container(
                          width: 40 / currentZoom,
                          height: 40 / currentZoom,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primaryCyan.withValues(alpha: 0.85)
                                : AppTheme.accentCoral.withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                            boxShadow: const [
                              BoxShadow(blurRadius: 6, color: Colors.black54),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              entry.value.name.split("side").last,
                              style: TextStyle(
                                fontSize: 8.0,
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
                  }).toList(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showLabelPicker(int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppTheme.borderSubtle),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  "Calibration Anchor #${index + 1}",
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  _points[index].name,
                  style: AppTheme.monoMetric(
                    fontSize: 12,
                    color: AppTheme.primaryCyan,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.accentCoral,
                ),
                title: const Text(
                  "Remove Anchor Point",
                  style: TextStyle(color: AppTheme.accentCoral),
                ),
                onTap: () {
                  setState(() {
                    _points.removeAt(index);
                    _selectedIndex = null;
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
