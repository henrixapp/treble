import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/dartboard/dartboard_event.dart';
import '../generated/service.pbgrpc.dart';
import '../bloc/dartboard/dartboard_bloc.dart';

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
    // TODO: implement initState
    _points = this.widget.camera_config.corners;
    print(_points);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Selected Point: ${_selectedIndex ?? 'None'}"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final cameraConfig = CameraConfig(corners: this._points)
            ..camId = this.widget.camera_config.camId;
          BlocProvider.of<DartboardBloc>(
            context,
          ).add(CameraConfigured(cameraConfig));
        },
        child: Icon(Icons.person_add),
        backgroundColor: Colors.green,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final img = Image.memory(this.widget.imageBytes);
          // 1. Determine how the image fits the screen (BoxFit.contain logic)
          double widgetRatio = constraints.maxWidth / constraints.maxHeight;
          double imageRatio = 1280 / 720;

          double drawWidth, drawHeight;
          if (widgetRatio > imageRatio) {
            drawHeight = constraints.maxHeight;
            drawWidth = drawHeight * imageRatio;
          } else {
            drawWidth = constraints.maxWidth;
            drawHeight = drawWidth / imageRatio;
          }
          // Get the current zoom level (1.0 is no zoom, 5.0 is 5x zoom)
          double currentZoom = _controller.value.getMaxScaleOnAxis();
          // 2. Calculate the 'File-to-Widget' scale factor
          double fileToWidgetScale = drawWidth / (1280 ?? 1);
          print(fileToWidgetScale);
          print(drawWidth);
          return InteractiveViewer(
            transformationController: _controller,
            minScale: 0.1,
            maxScale: 50.0,
            child: GestureDetector(
              onTapUp: (details1) {
                final details = _controller.toScene(details1.localPosition);
                print(details);
                // Convert screen tap to the coordinates of the zoomed image
                final coord = Coordinate()
                  ..x = details.dx / fileToWidgetScale
                  ..y = details.dy / fileToWidgetScale;
                print(coord);
                if (_points.length >= names.length) {
                  return;
                }
                final corner = Corner()
                  ..name = names[_points.length]
                  ..imageCoord = coord;

                setState(() {
                  _points.add(corner);
                  _selectedIndex = _points.length - 1; // Select the new point
                });
              },
              child: Stack(
                children: [
                  // 1. The Base Image
                  img,

                  // 2. Map through points to create clickable widgets
                  ..._points.asMap().entries.map((entry) {
                    int idx = entry.key;
                    // We divide the delta by the scale so the point doesn't "fly away" when zoomed in
                    double scale = _controller.value.getMaxScaleOnAxis();
                    print("SCALE $scale");
                    return Positioned(
                      left:
                          entry.value.imageCoord.x * fileToWidgetScale -
                          20 / currentZoom, // Center the 40px hit area
                      top:
                          entry.value.imageCoord.y * fileToWidgetScale -
                          20 / currentZoom,
                      child: GestureDetector(
                        // Update position as the finger moves
                        onPanUpdate: (details) {
                          setState(() {
                            // 1. Get the current scale of the InteractiveViewer
                            // We divide the delta by the scale so the point doesn't "fly away" when zoomed in
                            double scale =
                                //_controller.value.getMaxScaleOnAxis() *
                                fileToWidgetScale;

                            // 2. Update the point by adding the relative movement (delta)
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
                            color: _selectedIndex == idx
                                ? Colors.yellow
                                : Colors.red,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(blurRadius: 4, color: Colors.black26),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              "${entry.value.name.split("side")[1]}",
                              style: new TextStyle(fontSize: 8.0),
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
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text("Label Point #$index")),
          ListTile(
            leading: Icon(Icons.label, color: Colors.blue),
            title: Text("Assign 'Engine Part'"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: Icon(Icons.delete, color: Colors.red),
            title: Text("Remove Point"),
            onTap: () {
              setState(() => _points.removeAt(index));
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
