import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/dartboard/dartboard_bloc.dart';
import '../bloc/dartboard/dartboard_event.dart';
import '../bloc/dartboard/dartboard_state.dart';
import '../components/domain_port_input.dart';
import '../components/image_labeler.dart';

class BoardManagment extends StatefulWidget {
  const BoardManagment({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _BoardManagementState();
  }
}

class _BoardManagementState extends State<BoardManagment> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Board Cameras & Calibration")),
      body: BlocBuilder<DartboardBloc, DartboardState>(
        builder: (context, state) {
          if (state is BoardConfigLoaded ||
              (state is DartboardStatusState && state.config != null)) {
            final config =
                state is BoardConfigLoaded
                    ? state.config
                    : (state as DartboardStatusState).config!;

            if (config.cameraConfigs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("No cameras reported in current board configuration."),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      child: const Text("Refresh Config"),
                      onPressed: () {
                        BlocProvider.of<DartboardBloc>(
                          context,
                        ).add(const LoadBoardConfig());
                      },
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: config.cameraConfigs.length,
              itemBuilder: (context, index) {
                final camConfig = config.cameraConfigs[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: OutlinedButton(
                    child: Text("Get Image for Camera ${camConfig.camId}"),
                    onPressed: () {
                      BlocProvider.of<DartboardBloc>(
                        context,
                      ).add(LoadCameraPicture(camConfig));
                    },
                  ),
                );
              },
            );
          }
          if (state is DartBoardError) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                    const SizedBox(height: 16),
                    DomainPortInput(
                      onSubmit: (domain, port) {
                        BlocProvider.of<DartboardBloc>(
                          context,
                        ).add(ConnectToBoardRequest(domain, port));
                      },
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is CameraImageLoaded) {
            return ClickableLabeler(
              Uint8List.fromList(state.image.image.data),
              state.cameraConfig,
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
