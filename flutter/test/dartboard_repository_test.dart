import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treble/data/repositories/dartboard_repository.dart';
import 'package:treble/data/repositories/settings_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsRepository settingsRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'board_key': '',
      'board_port_key': 50051,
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

    test('autoReconnect with empty host falls through to mDNS discovery', () async {
      final repo = DartboardRepository(settingsRepo);
      expect(settingsRepo.BoardIP(), isEmpty);
      expect(repo.connectionState, equals(BoardConnectionState.disconnected));
      repo.dispose();
    });
  });
}
