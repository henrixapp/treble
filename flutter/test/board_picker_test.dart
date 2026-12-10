import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mdns_dart/mdns_dart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treble/bloc/dartboard/dartboard_bloc.dart';
import 'package:treble/bloc/dartboard/dartboard_event.dart';
import 'package:treble/components/system_status_pill.dart';
import 'package:treble/data/repositories/dartboard_repository.dart';
import 'package:treble/data/repositories/settings_repository.dart';
import 'package:treble/generated/service.pb.dart';

class _TestDartboardRepository extends DartboardRepository {
  final SettingsRepository _settings;
  final List<(String host, int port, String? name)> connectCalls = [];

  _TestDartboardRepository(this._settings, {super.mdnsQuery})
      : super(_settings);

  @override
  Future<void> connect(
    String targetHost,
    int targetPort, {
    String? boardName,
  }) async {
    connectCalls.add((targetHost, targetPort, boardName));
    await _settings.setBoardIP(targetHost);
    await _settings.setBoardPort(targetPort);
    await _settings.setBoardName(boardName ?? '');
    clearPendingBoardSelection();
  }

  @override
  Future<BoardConfig> getBoardConfig() async => BoardConfig();

  @override
  Future<ListCamerasResponse> listCameras() async => ListCamerasResponse();
}

class _RecordingDartboardBloc extends DartboardBloc {
  final List<DartboardEvent> recordedEvents = [];

  _RecordingDartboardBloc(super.repository);

  @override
  void add(DartboardEvent event) {
    recordedEvents.add(event);
    super.add(event);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsRepository settingsRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'board_key': '',
      'board_port_key': 50051,
      'board_name_key': '',
    });
    final prefs = await SharedPreferences.getInstance();
    settingsRepo = SettingsRepository(prefs);
  });

  testWidgets('startup multi-board discovery opens picker and connects to chosen board', (tester) async {
    final repo = _TestDartboardRepository(
      settingsRepo,
      mdnsQuery: (_) async => Stream.fromIterable([
        ServiceEntry(
          name: 'Living Room._grpc._tcp.local.',
          host: 'pi-living.local.',
          addrsV4: [InternetAddress('192.168.1.10')],
          port: 50051,
          infoFields: ['app=treble', 'name=Living Room', 'version=0.1.0'],
        ),
        ServiceEntry(
          name: 'TrebleMockBoard._grpc._tcp.local.',
          host: 'devbox.local.',
          addrsV4: [InternetAddress('192.168.1.20')],
          port: 50052,
          infoFields: ['app=treble', 'name=TrebleMockBoard', 'mock=true'],
        ),
      ]),
    );
    addTearDown(repo.dispose);

    final bloc = _RecordingDartboardBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            actions: [
              BlocProvider<DartboardBloc>.value(
                value: bloc,
                child: const SystemStatusPill(),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.runAsync(() async {
      await repo.autoReconnect(discoveryWindow: const Duration(milliseconds: 20));
    });
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Select Board Server'), findsOneWidget);
    expect(find.text('Living Room'), findsOneWidget);
    expect(find.text('TrebleMockBoard'), findsOneWidget);
    expect(find.text('Mock Board'), findsOneWidget);

    await tester.tap(find.text('Living Room'));
    await tester.pumpAndSettle();

    final connectEvents = bloc.recordedEvents
        .whereType<ConnectToBoardRequest>()
        .toList();
    expect(connectEvents, hasLength(1));
    expect(connectEvents.first.domain, equals('192.168.1.10'));
    expect(connectEvents.first.port, equals(50051));
    expect(connectEvents.first.boardName, equals('Living Room'));
    expect(repo.connectCalls, hasLength(1));
    expect(settingsRepo.BoardName(), equals('Living Room'));
  });

  testWidgets('tapping Scan mDNS opens live picker bypassing saved IP', (tester) async {
    await settingsRepo.setBoardIP('192.168.1.10');
    await settingsRepo.setBoardName('Living Room');

    final repo = _TestDartboardRepository(
      settingsRepo,
      mdnsQuery: (_) async => Stream.fromIterable([
        ServiceEntry(
          name: 'Living Room._grpc._tcp.local.',
          host: 'pi-living.local.',
          addrsV4: [InternetAddress('192.168.1.10')],
          port: 50051,
          infoFields: ['app=treble', 'name=Living Room'],
        ),
        ServiceEntry(
          name: 'Garage._grpc._tcp.local.',
          host: 'pi-garage.local.',
          addrsV4: [InternetAddress('192.168.1.30')],
          port: 50051,
          infoFields: ['app=treble', 'name=Garage'],
        ),
      ]),
    );
    addTearDown(repo.dispose);

    final bloc = _RecordingDartboardBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            actions: [
              BlocProvider<DartboardBloc>.value(
                value: bloc,
                child: const SystemStatusPill(),
              ),
            ],
          ),
        ),
      ),
    );

    // Open status bottom sheet
    await tester.tap(find.text('Offline'));
    await tester.pumpAndSettle();
    expect(find.text('Scan mDNS'), findsOneWidget);

    // Open Board Server picker via Scan mDNS
    await tester.tap(find.text('Scan mDNS'));
    await tester.pumpAndSettle();

    expect(find.text('Select Board Server'), findsOneWidget);
    expect(find.text('Living Room'), findsOneWidget);
    expect(find.text('Garage'), findsOneWidget);

    await tester.tap(find.text('Garage'));
    await tester.pumpAndSettle();

    final connectEvents = bloc.recordedEvents
        .whereType<ConnectToBoardRequest>()
        .toList();
    expect(connectEvents, hasLength(1));
    expect(connectEvents.first.domain, equals('192.168.1.30'));
    expect(connectEvents.first.boardName, equals('Garage'));
    expect(settingsRepo.BoardName(), equals('Garage'));
  });
}
