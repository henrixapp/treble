import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart' as grpc;
import 'package:mdns_dart/mdns_dart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treble/data/repositories/dartboard_repository.dart';
import 'package:treble/data/repositories/settings_repository.dart';
import 'package:treble/generated/service.pbgrpc.dart';

class _StubTrebleService extends TrebleServiceBase {
  @override
  Future<BoardConfig> getBoardConfig(
    grpc.ServiceCall call,
    GetBoardConfigMessage request,
  ) async {
    return BoardConfig();
  }

  @override
  Stream<SingleDartScore> streamScores(
    grpc.ServiceCall call,
    ConnectRequest request,
  ) {
    return const Stream.empty();
  }

  @override
  Stream<SystemStatus> streamSystemStatus(
    grpc.ServiceCall call,
    ConnectRequest request,
  ) {
    return Stream.value(SystemStatus(state: SystemStatus_State.IDLE));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ServiceEntry _entry({
  required String name,
  String ip = '127.0.0.1',
  int port = 50051,
  List<String> infoFields = const [],
}) {
  return ServiceEntry(
    name: name,
    host: 'board.local.',
    addrsV4: [InternetAddress(ip)],
    port: port,
    info: infoFields.isNotEmpty ? infoFields.first : '',
    infoFields: infoFields,
  );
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

  group('DartboardRepository', () {
    test('initial state is disconnected', () {
      final repo = DartboardRepository(settingsRepo);
      expect(repo.connectionState, equals(BoardConnectionState.disconnected));
      expect(repo.isConnected, isFalse);
      repo.dispose();
    });

    test('connectionState stream emits connecting then error when unreachable', () async {
      final repo = DartboardRepository(settingsRepo);
      final states = <BoardConnectionState>[];
      final sub = repo.connectionStateStream.listen(states.add);

      try {
        await repo.connect('127.0.0.1', 65432);
      } catch (_) {
        // Expected network connection failure
      }
      await Future<void>.delayed(Duration.zero);

      expect(repo.connectionState, equals(BoardConnectionState.error));
      expect(states, contains(BoardConnectionState.connecting));
      expect(states, contains(BoardConnectionState.error));

      await sub.cancel();
      repo.dispose();
    });

    test('parseServiceEntry supports custom names tagged with app=treble', () {
      final parsed = DartboardRepository.parseServiceEntry(
        _entry(
          name: 'Living Room._grpc._tcp.local.',
          ip: '192.168.1.25',
          port: 50051,
          infoFields: ['version=0.1.0', 'app=treble', 'name=Living Room'],
        ),
      );
      expect(parsed, isNotNull);
      expect(parsed!.name, equals('Living Room'));
      expect(parsed.host, equals('192.168.1.25'));
      expect(parsed.port, equals(50051));
      expect(parsed.isMock, isFalse);
      expect(parsed.version, equals('0.1.0'));
    });

    test('parseServiceEntry filters unrelated _grpc._tcp services', () {
      final parsed = DartboardRepository.parseServiceEntry(
        _entry(
          name: 'PrinterService._grpc._tcp.local.',
          ip: '192.168.1.99',
          port: 9000,
          infoFields: ['app=other'],
        ),
      );
      expect(parsed, isNull);
    });

    test('parseServiceEntry supports legacy TrebleServer without app TXT', () {
      final parsed = DartboardRepository.parseServiceEntry(
        _entry(
          name: 'TrebleMockBoard._grpc._tcp.local.',
          ip: '192.168.1.50',
          port: 50052,
          infoFields: ['version=0.1.0', 'mock=true'],
        ),
      );
      expect(parsed, isNotNull);
      expect(parsed!.name, equals('TrebleMockBoard'));
      expect(parsed.isMock, isTrue);
    });

    test('scanBoards deduplicates repeated mDNS packets for the same board', () async {
      final repo = DartboardRepository(
        settingsRepo,
        mdnsQuery: (_) async => Stream.fromIterable([
          _entry(
            name: 'Living Room._grpc._tcp.local.',
            ip: '192.168.1.10',
            port: 50051,
            infoFields: ['app=treble', 'name=Living Room'],
          ),
          _entry(
            name: 'Living Room._grpc._tcp.local.',
            ip: '192.168.1.10',
            port: 50051,
            infoFields: ['app=treble', 'name=Living Room'],
          ),
          _entry(
            name: 'Garage._grpc._tcp.local.',
            ip: '192.168.1.11',
            port: 50051,
            infoFields: ['app=treble', 'name=Garage'],
          ),
        ]),
      );

      final found = await repo.scanBoards().toList();
      expect(found.map((b) => b.name).toList(), equals(['Living Room', 'Garage']));
      repo.dispose();
    });

    test('autoReconnect on startup prompts instead of picking when 2+ boards exist', () async {
      final repo = DartboardRepository(
        settingsRepo,
        mdnsQuery: (_) async => Stream.fromIterable([
          _entry(
            name: 'Living Room._grpc._tcp.local.',
            ip: '192.168.1.10',
            port: 50051,
            infoFields: ['app=treble', 'name=Living Room'],
          ),
          _entry(
            name: 'TrebleMockBoard._grpc._tcp.local.',
            ip: '192.168.1.11',
            port: 50052,
            infoFields: ['app=treble', 'name=TrebleMockBoard', 'mock=true'],
          ),
        ]),
      );

      final prompts = <List<DiscoveredBoard>>[];
      final sub = repo.boardSelectionRequests.listen(prompts.add);

      final ok = await repo.autoReconnect(
        discoveryWindow: const Duration(milliseconds: 50),
      );
      await Future<void>.delayed(Duration.zero);

      expect(ok, isFalse);
      expect(repo.isConnected, isFalse);
      expect(repo.connectionState, equals(BoardConnectionState.disconnected));
      expect(prompts, hasLength(1));
      expect(prompts.first.map((b) => b.name), equals(['Living Room', 'TrebleMockBoard']));
      expect(repo.pendingBoardSelection, hasLength(2));

      await sub.cancel();
      repo.dispose();
    });

    test('autoReconnect auto-connects when exactly 1 board is discovered', () async {
      final server = grpc.Server.create(services: [_StubTrebleService()]);
      await server.serve(address: InternetAddress.loopbackIPv4, port: 0);

      final repo = DartboardRepository(
        settingsRepo,
        mdnsQuery: (_) async => Stream.fromIterable([
          _entry(
            name: 'Living Room._grpc._tcp.local.',
            ip: '127.0.0.1',
            port: server.port!,
            infoFields: ['app=treble', 'name=Living Room'],
          ),
        ]),
      );

      final ok = await repo.autoReconnect(
        discoveryWindow: const Duration(milliseconds: 50),
      );
      expect(ok, isTrue);
      expect(repo.isConnected, isTrue);
      expect(settingsRepo.BoardIP(), equals('127.0.0.1'));
      expect(settingsRepo.BoardPort(), equals(server.port));
      expect(settingsRepo.BoardName(), equals('Living Room'));

      repo.dispose();
      await server.shutdown();
    });

    test('autoReconnect recovers saved BoardName at a new DHCP IP', () async {
      final server = grpc.Server.create(services: [_StubTrebleService()]);
      await server.serve(address: InternetAddress.loopbackIPv4, port: 0);

      await settingsRepo.setBoardIP('127.0.0.1');
      await settingsRepo.setBoardPort(65430); // Old unreachable port/IP
      await settingsRepo.setBoardName('Living Room');

      final repo = DartboardRepository(
        settingsRepo,
        mdnsQuery: (_) async => Stream.fromIterable([
          _entry(
            name: 'Garage._grpc._tcp.local.',
            ip: '127.0.0.1',
            port: 65431,
            infoFields: ['app=treble', 'name=Garage'],
          ),
          _entry(
            name: 'Living Room._grpc._tcp.local.',
            ip: '127.0.0.1',
            port: server.port!,
            infoFields: ['app=treble', 'name=Living Room'],
          ),
        ]),
      );

      final ok = await repo.autoReconnect(
        promptOnMultiple: false,
        discoveryWindow: const Duration(milliseconds: 50),
      );
      expect(ok, isTrue);
      expect(repo.isConnected, isTrue);
      expect(settingsRepo.BoardPort(), equals(server.port));
      expect(settingsRepo.BoardName(), equals('Living Room'));

      repo.dispose();
      await server.shutdown();
    });

    test('mid-game reconnect never silently switches to a different board', () async {
      final otherServer = grpc.Server.create(services: [_StubTrebleService()]);
      await otherServer.serve(address: InternetAddress.loopbackIPv4, port: 0);

      await settingsRepo.setBoardIP('127.0.0.1');
      await settingsRepo.setBoardPort(65430); // Saved Living Room offline
      await settingsRepo.setBoardName('Living Room');

      final repo = DartboardRepository(
        settingsRepo,
        mdnsQuery: (_) async => Stream.fromIterable([
          _entry(
            name: 'Garage._grpc._tcp.local.',
            ip: '127.0.0.1',
            port: otherServer.port!,
            infoFields: ['app=treble', 'name=Garage'],
          ),
        ]),
      );

      final prompts = <List<DiscoveredBoard>>[];
      final sub = repo.boardSelectionRequests.listen(prompts.add);

      final ok = await repo.autoReconnect(
        promptOnMultiple: false,
        discoveryWindow: const Duration(milliseconds: 50),
      );
      await Future<void>.delayed(Duration.zero);

      expect(ok, isFalse);
      expect(repo.isConnected, isFalse);
      expect(settingsRepo.BoardName(), equals('Living Room'));
      expect(prompts, isEmpty);

      await sub.cancel();
      repo.dispose();
      await otherServer.shutdown();
    });
  });
}
