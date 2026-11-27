import 'package:treble/config/build_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BuildInfo.formatSummary', () {
    test('returns version only when commit and time are empty', () {
      expect(BuildInfo.formatSummary(version: '1.0.0+1'), 'v1.0.0+1');
    });

    test('includes commit and build time when provided', () {
      expect(
        BuildInfo.formatSummary(
          version: '1.2.0+5',
          commit: 'a1b2c3d',
          time: '2026-11-27',
        ),
        'v1.2.0+5 · a1b2c3d · 2026-11-27',
      );
    });
  });
}
