import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treble/bloc/dartboard/dartboard_bloc.dart';
import 'package:treble/components/image_labeler.dart';
import 'package:treble/data/repositories/dartboard_repository.dart';
import 'package:treble/data/repositories/settings_repository.dart';
import 'package:treble/generated/service.pb.dart';
import 'package:treble/pages/board_managment.dart';

// 1x1 transparent PNG
final Uint8List _kSamplePng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

class _FakeDartboardRepository extends DartboardRepository {
  BoardConfig boardConfigResponse = BoardConfig(
    cameraConfigs: [
      CameraConfig(
        camId: 'cam-1',
        corners: [
          Corner(
            name: 'outside1to20',
            imageCoord: Coordinate(x: 100, y: 100),
          ),
        ],
      ),
    ],
  );

  ListCamerasResponse listCamerasResponse = ListCamerasResponse(
    cameras: [
      CameraInfo(camId: 'cam-1', devPath: '/dev/video0'),
      CameraInfo(camId: 'cam-2', devPath: '/dev/video2'),
    ],
  );

  CameraConfig autoDetectResponse = CameraConfig(
    camId: 'cam-1',
    corners: [
      Corner(name: 'outside1to20', imageCoord: Coordinate(x: 10, y: 20)),
      Corner(name: 'outside20to5', imageCoord: Coordinate(x: 30, y: 40)),
      Corner(name: 'treble1to20', imageCoord: Coordinate(x: 15, y: 25)),
    ],
  );

  BoardConfig? lastSavedConfig;
  int wireframeCalls = 0;

  _FakeDartboardRepository(super.settingsRepository);

  @override
  bool get isConnected => true;

  @override
  BoardConnectionState get connectionState => BoardConnectionState.connected;

  @override
  Future<BoardConfig> getBoardConfig() async => boardConfigResponse;

  @override
  Future<ListCamerasResponse> listCameras() async => listCamerasResponse;

  @override
  Future<CameraConfig> autoDetectCorners(String camId) async =>
      autoDetectResponse;

  @override
  Future<CalibrationWireframe> getCalibrationWireframe(
    CameraConfig config,
  ) async {
    wireframeCalls++;
    return CalibrationWireframe(valid: config.corners.length >= 2);
  }

  @override
  Future<CameraImage> getCameraImage(String id) async {
    return CameraImage(
      camId: id,
      image: Picture(data: _kSamplePng),
    );
  }

  @override
  Future<ConfigStatus> setBoardConfig(BoardConfig cfg) async {
    lastSavedConfig = cfg;
    return ConfigStatus(status: StatusType.SUCCESS, statusText: 'Saved');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeDartboardRepository fakeRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'board_key': '127.0.0.1',
      'board_port_key': 50051,
    });
    final prefs = await SharedPreferences.getInstance();
    fakeRepo = _FakeDartboardRepository(SettingsRepository(prefs));
  });

  tearDown(() {
    fakeRepo.dispose();
  });

  testWidgets('BoardManagment merges ListCameras with BoardConfig', (
    tester,
  ) async {
    final bloc = DartboardBloc(fakeRepo);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: bloc,
          child: const BoardManagment(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Camera Sensor cam-1'), findsOneWidget);
    expect(find.text('/dev/video0'), findsOneWidget);
    expect(find.text('1 calibration anchors configured'), findsOneWidget);

    expect(find.text('Camera Sensor cam-2'), findsOneWidget);
    expect(find.text('/dev/video2'), findsOneWidget);
    expect(find.text('0 calibration anchors configured'), findsOneWidget);
  });

  testWidgets(
    'ClickableLabeler supports Auto-Detect, Rotate CW/CCW, Ring Filter, and Save',
    (tester) async {
      final bloc = DartboardBloc(fakeRepo);
      addTearDown(bloc.close);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: bloc,
            child: ClickableLabeler(
              cameraConfig: CameraConfig(camId: 'cam-1'),
              initialImageBytes: _kSamplePng,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initially in Outside mode with 0/20 corners
      expect(find.text('0 / 20'), findsOneWidget);

      // Switch to All -> 0 / 40
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('0 / 40'), findsOneWidget);

      // Run Auto-Detect -> populates 3 corners (including treble -> switches to All)
      await tester.tap(find.text('Auto-Detect'));
      await tester.pumpAndSettle();
      expect(find.text('3 / 40'), findsOneWidget);
      expect(fakeRepo.wireframeCalls, greaterThanOrEqualTo(2));

      // Rotate CW and Save -> verify outside20to5 received outside1to20's coords?
      // Rotate CW (-1 vs +1): srcIdx = (i + 1) % 20, so dst[19] = src[0] (18to1 gets 1to20)
      // Rotate CCW (-1): srcIdx = (i - 1) % 20, so dst[1] = src[0] (20to5 gets 1to20)
      await tester.tap(find.text('CW'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final saved = fakeRepo.lastSavedConfig;
      expect(saved, isNotNull);
      final savedCorners = saved!.cameraConfigs.first.corners;
      expect(savedCorners.length, equals(3));
      final rotated18to1 = savedCorners.firstWhere(
        (c) => c.name == 'outside18to1',
      );
      expect(rotated18to1.imageCoord.x, equals(10));
      expect(rotated18to1.imageCoord.y, equals(20));
    },
  );
}
