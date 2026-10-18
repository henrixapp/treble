import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/dartboard/dartboard_bloc.dart';
import '../bloc/dartboard/dartboard_event.dart';
import '../bloc/dartboard/dartboard_state.dart';
import '../components/domain_port_input.dart';
import '../components/glass_container.dart';
import '../components/image_labeler.dart';
import '../theme/app_theme.dart';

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
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: BlocBuilder<DartboardBloc, DartboardState>(
            builder: (context, state) {
              if (state is BoardConfigLoaded ||
                  (state is DartboardStatusState && state.config != null)) {
                final config = state is BoardConfigLoaded
                    ? state.config
                    : (state as DartboardStatusState).config!;

                if (config.cameraConfigs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: GlassContainer(
                        width: 380,
                        height: 210,
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.videocam_off_outlined,
                              size: 38,
                              color: Colors.white38,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "No cameras reported in board config",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text("Refresh Config"),
                              onPressed: () {
                                BlocProvider.of<DartboardBloc>(
                                  context,
                                ).add(const LoadBoardConfig());
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: config.cameraConfigs.length,
                  itemBuilder: (context, index) {
                    final camConfig = config.cameraConfigs[index];
                    return GlassContainer(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryCyan.withValues(
                                alpha: 0.14,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppTheme.primaryCyan.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_enhance_outlined,
                              color: AppTheme.primaryCyan,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Camera Sensor ${camConfig.camId}",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "${camConfig.corners.length} calibration anchors configured",
                                  style: AppTheme.monoMetric(
                                    fontSize: 12,
                                    color: Colors.white54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            icon: const Icon(
                              Icons.crop_free_rounded,
                              size: 16,
                            ),
                            label: const Text("Calibrate"),
                            onPressed: () {
                              BlocProvider.of<DartboardBloc>(
                                context,
                              ).add(LoadCameraPicture(camConfig));
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              }

              if (state is DartBoardError) {
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: GlassContainer(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: AppTheme.accentCoral.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.sensors_off_rounded,
                                color: AppTheme.accentCoral,
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "Board Server Unreachable",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              state.message,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 20),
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
        ),
      ),
    );
  }
}
