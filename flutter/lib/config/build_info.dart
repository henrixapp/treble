/// Compile-time build metadata injected via `--dart-define`.
class BuildInfo {
  BuildInfo._();

  static const String appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0+1',
  );

  static const String gitCommit = String.fromEnvironment(
    'GIT_COMMIT',
    defaultValue: '',
  );

  static const String buildTime = String.fromEnvironment(
    'BUILD_TIME',
    defaultValue: '',
  );

  static String get summary => formatSummary(
        version: appVersion,
        commit: gitCommit,
        time: buildTime,
      );

  static String formatSummary({
    required String version,
    String commit = '',
    String time = '',
  }) {
    final parts = <String>['v$version'];
    if (commit.isNotEmpty) {
      parts.add(commit);
    }
    if (time.isNotEmpty) {
      parts.add(time);
    }
    return parts.join(' · ');
  }
}
