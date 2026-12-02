// This is a generated file - do not edit.
//
// Generated from remote_game.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use registerRequestDescriptor instead')
const RegisterRequest$json = {
  '1': 'RegisterRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
    {'1': 'password', '3': 3, '4': 1, '5': 9, '10': 'password'},
    {'1': 'display_name', '3': 4, '4': 1, '5': 9, '10': 'displayName'},
  ],
};

/// Descriptor for `RegisterRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List registerRequestDescriptor = $convert.base64Decode(
    'Cg9SZWdpc3RlclJlcXVlc3QSGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1lEhQKBWVtYWlsGA'
    'IgASgJUgVlbWFpbBIaCghwYXNzd29yZBgDIAEoCVIIcGFzc3dvcmQSIQoMZGlzcGxheV9uYW1l'
    'GAQgASgJUgtkaXNwbGF5TmFtZQ==');

@$core.Deprecated('Use loginRequestDescriptor instead')
const LoginRequest$json = {
  '1': 'LoginRequest',
  '2': [
    {'1': 'username_or_email', '3': 1, '4': 1, '5': 9, '10': 'usernameOrEmail'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
  ],
};

/// Descriptor for `LoginRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginRequestDescriptor = $convert.base64Decode(
    'CgxMb2dpblJlcXVlc3QSKgoRdXNlcm5hbWVfb3JfZW1haWwYASABKAlSD3VzZXJuYW1lT3JFbW'
    'FpbBIaCghwYXNzd29yZBgCIAEoCVIIcGFzc3dvcmQ=');

@$core.Deprecated('Use federatedLoginRequestDescriptor instead')
const FederatedLoginRequest$json = {
  '1': 'FederatedLoginRequest',
  '2': [
    {
      '1': 'provider',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.app.henrix.treble.remote.FederatedLoginRequest.Provider',
      '10': 'provider'
    },
    {'1': 'id_token', '3': 2, '4': 1, '5': 9, '10': 'idToken'},
    {'1': 'display_name', '3': 3, '4': 1, '5': 9, '10': 'displayName'},
  ],
  '4': [FederatedLoginRequest_Provider$json],
};

@$core.Deprecated('Use federatedLoginRequestDescriptor instead')
const FederatedLoginRequest_Provider$json = {
  '1': 'Provider',
  '2': [
    {'1': 'GOOGLE', '2': 0},
    {'1': 'APPLE', '2': 1},
    {'1': 'CUSTOM', '2': 2},
  ],
};

/// Descriptor for `FederatedLoginRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List federatedLoginRequestDescriptor = $convert.base64Decode(
    'ChVGZWRlcmF0ZWRMb2dpblJlcXVlc3QSVAoIcHJvdmlkZXIYASABKA4yOC5hcHAuaGVucml4Ln'
    'RyZWJsZS5yZW1vdGUuRmVkZXJhdGVkTG9naW5SZXF1ZXN0LlByb3ZpZGVyUghwcm92aWRlchIZ'
    'CghpZF90b2tlbhgCIAEoCVIHaWRUb2tlbhIhCgxkaXNwbGF5X25hbWUYAyABKAlSC2Rpc3BsYX'
    'lOYW1lIi0KCFByb3ZpZGVyEgoKBkdPT0dMRRAAEgkKBUFQUExFEAESCgoGQ1VTVE9NEAI=');

@$core.Deprecated('Use authResponseDescriptor instead')
const AuthResponse$json = {
  '1': 'AuthResponse',
  '2': [
    {'1': 'token', '3': 1, '4': 1, '5': 9, '10': 'token'},
    {
      '1': 'profile',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.PlayerProfile',
      '10': 'profile'
    },
  ],
};

/// Descriptor for `AuthResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List authResponseDescriptor = $convert.base64Decode(
    'CgxBdXRoUmVzcG9uc2USFAoFdG9rZW4YASABKAlSBXRva2VuEkEKB3Byb2ZpbGUYAiABKAsyJy'
    '5hcHAuaGVucml4LnRyZWJsZS5yZW1vdGUuUGxheWVyUHJvZmlsZVIHcHJvZmlsZQ==');

@$core.Deprecated('Use playerProfileDescriptor instead')
const PlayerProfile$json = {
  '1': 'PlayerProfile',
  '2': [
    {'1': 'player_id', '3': 1, '4': 1, '5': 9, '10': 'playerId'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'display_name', '3': 3, '4': 1, '5': 9, '10': 'displayName'},
    {'1': 'average', '3': 4, '4': 1, '5': 2, '10': 'average'},
    {
      '1': 'checkout_percentage',
      '3': 5,
      '4': 1,
      '5': 2,
      '10': 'checkoutPercentage'
    },
    {'1': 'matches_played', '3': 6, '4': 1, '5': 5, '10': 'matchesPlayed'},
    {'1': 'matches_won', '3': 7, '4': 1, '5': 5, '10': 'matchesWon'},
  ],
};

/// Descriptor for `PlayerProfile`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List playerProfileDescriptor = $convert.base64Decode(
    'Cg1QbGF5ZXJQcm9maWxlEhsKCXBsYXllcl9pZBgBIAEoCVIIcGxheWVySWQSGgoIdXNlcm5hbW'
    'UYAiABKAlSCHVzZXJuYW1lEiEKDGRpc3BsYXlfbmFtZRgDIAEoCVILZGlzcGxheU5hbWUSGAoH'
    'YXZlcmFnZRgEIAEoAlIHYXZlcmFnZRIvChNjaGVja291dF9wZXJjZW50YWdlGAUgASgCUhJjaG'
    'Vja291dFBlcmNlbnRhZ2USJQoObWF0Y2hlc19wbGF5ZWQYBiABKAVSDW1hdGNoZXNQbGF5ZWQS'
    'HwoLbWF0Y2hlc193b24YByABKAVSCm1hdGNoZXNXb24=');

@$core.Deprecated('Use getProfileRequestDescriptor instead')
const GetProfileRequest$json = {
  '1': 'GetProfileRequest',
  '2': [
    {'1': 'player_id', '3': 1, '4': 1, '5': 9, '10': 'playerId'},
  ],
};

/// Descriptor for `GetProfileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getProfileRequestDescriptor = $convert.base64Decode(
    'ChFHZXRQcm9maWxlUmVxdWVzdBIbCglwbGF5ZXJfaWQYASABKAlSCHBsYXllcklk');

@$core.Deprecated('Use gameConfigDescriptor instead')
const GameConfig$json = {
  '1': 'GameConfig',
  '2': [
    {'1': 'game_mode', '3': 1, '4': 1, '5': 9, '10': 'gameMode'},
    {'1': 'ruleset_version', '3': 2, '4': 1, '5': 9, '10': 'rulesetVersion'},
    {'1': 'settings_json', '3': 3, '4': 1, '5': 9, '10': 'settingsJson'},
    {'1': 'display_name', '3': 4, '4': 1, '5': 9, '10': 'displayName'},
  ],
};

/// Descriptor for `GameConfig`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gameConfigDescriptor = $convert.base64Decode(
    'CgpHYW1lQ29uZmlnEhsKCWdhbWVfbW9kZRgBIAEoCVIIZ2FtZU1vZGUSJwoPcnVsZXNldF92ZX'
    'JzaW9uGAIgASgJUg5ydWxlc2V0VmVyc2lvbhIjCg1zZXR0aW5nc19qc29uGAMgASgJUgxzZXR0'
    'aW5nc0pzb24SIQoMZGlzcGxheV9uYW1lGAQgASgJUgtkaXNwbGF5TmFtZQ==');

@$core.Deprecated('Use createLobbyRequestDescriptor instead')
const CreateLobbyRequest$json = {
  '1': 'CreateLobbyRequest',
  '2': [
    {
      '1': 'config',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.GameConfig',
      '10': 'config'
    },
  ],
};

/// Descriptor for `CreateLobbyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createLobbyRequestDescriptor = $convert.base64Decode(
    'ChJDcmVhdGVMb2JieVJlcXVlc3QSPAoGY29uZmlnGAEgASgLMiQuYXBwLmhlbnJpeC50cmVibG'
    'UucmVtb3RlLkdhbWVDb25maWdSBmNvbmZpZw==');

@$core.Deprecated('Use joinLobbyRequestDescriptor instead')
const JoinLobbyRequest$json = {
  '1': 'JoinLobbyRequest',
  '2': [
    {'1': 'match_code', '3': 1, '4': 1, '5': 9, '10': 'matchCode'},
  ],
};

/// Descriptor for `JoinLobbyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List joinLobbyRequestDescriptor = $convert.base64Decode(
    'ChBKb2luTG9iYnlSZXF1ZXN0Eh0KCm1hdGNoX2NvZGUYASABKAlSCW1hdGNoQ29kZQ==');

@$core.Deprecated('Use lobbyParticipantDescriptor instead')
const LobbyParticipant$json = {
  '1': 'LobbyParticipant',
  '2': [
    {'1': 'player_id', '3': 1, '4': 1, '5': 9, '10': 'playerId'},
    {'1': 'display_name', '3': 2, '4': 1, '5': 9, '10': 'displayName'},
    {'1': 'is_ready', '3': 3, '4': 1, '5': 8, '10': 'isReady'},
    {'1': 'is_host', '3': 4, '4': 1, '5': 8, '10': 'isHost'},
  ],
};

/// Descriptor for `LobbyParticipant`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lobbyParticipantDescriptor = $convert.base64Decode(
    'ChBMb2JieVBhcnRpY2lwYW50EhsKCXBsYXllcl9pZBgBIAEoCVIIcGxheWVySWQSIQoMZGlzcG'
    'xheV9uYW1lGAIgASgJUgtkaXNwbGF5TmFtZRIZCghpc19yZWFkeRgDIAEoCFIHaXNSZWFkeRIX'
    'Cgdpc19ob3N0GAQgASgIUgZpc0hvc3Q=');

@$core.Deprecated('Use lobbyStateDescriptor instead')
const LobbyState$json = {
  '1': 'LobbyState',
  '2': [
    {'1': 'match_code', '3': 1, '4': 1, '5': 9, '10': 'matchCode'},
    {
      '1': 'config',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.GameConfig',
      '10': 'config'
    },
    {
      '1': 'participants',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.remote.LobbyParticipant',
      '10': 'participants'
    },
    {'1': 'game_started', '3': 4, '4': 1, '5': 8, '10': 'gameStarted'},
    {'1': 'match_id', '3': 5, '4': 1, '5': 9, '10': 'matchId'},
    {'1': 'is_closed', '3': 6, '4': 1, '5': 8, '10': 'isClosed'},
  ],
};

/// Descriptor for `LobbyState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lobbyStateDescriptor = $convert.base64Decode(
    'CgpMb2JieVN0YXRlEh0KCm1hdGNoX2NvZGUYASABKAlSCW1hdGNoQ29kZRI8CgZjb25maWcYAi'
    'ABKAsyJC5hcHAuaGVucml4LnRyZWJsZS5yZW1vdGUuR2FtZUNvbmZpZ1IGY29uZmlnEk4KDHBh'
    'cnRpY2lwYW50cxgDIAMoCzIqLmFwcC5oZW5yaXgudHJlYmxlLnJlbW90ZS5Mb2JieVBhcnRpY2'
    'lwYW50UgxwYXJ0aWNpcGFudHMSIQoMZ2FtZV9zdGFydGVkGAQgASgIUgtnYW1lU3RhcnRlZBIZ'
    'CghtYXRjaF9pZBgFIAEoCVIHbWF0Y2hJZBIbCglpc19jbG9zZWQYBiABKAhSCGlzQ2xvc2Vk');

@$core.Deprecated('Use dartThrowDescriptor instead')
const DartThrow$json = {
  '1': 'DartThrow',
  '2': [
    {'1': 'slot_index', '3': 1, '4': 1, '5': 5, '10': 'slotIndex'},
    {'1': 'sector', '3': 2, '4': 1, '5': 5, '10': 'sector'},
    {'1': 'multiplier', '3': 3, '4': 1, '5': 5, '10': 'multiplier'},
    {'1': 'coord_x', '3': 4, '4': 1, '5': 1, '10': 'coordX'},
    {'1': 'coord_y', '3': 5, '4': 1, '5': 1, '10': 'coordY'},
    {'1': 'score_value', '3': 6, '4': 1, '5': 5, '10': 'scoreValue'},
  ],
};

/// Descriptor for `DartThrow`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dartThrowDescriptor = $convert.base64Decode(
    'CglEYXJ0VGhyb3cSHQoKc2xvdF9pbmRleBgBIAEoBVIJc2xvdEluZGV4EhYKBnNlY3RvchgCIA'
    'EoBVIGc2VjdG9yEh4KCm11bHRpcGxpZXIYAyABKAVSCm11bHRpcGxpZXISFwoHY29vcmRfeBgE'
    'IAEoAVIGY29vcmRYEhcKB2Nvb3JkX3kYBSABKAFSBmNvb3JkWRIfCgtzY29yZV92YWx1ZRgGIA'
    'EoBVIKc2NvcmVWYWx1ZQ==');

@$core.Deprecated('Use turnCommitDescriptor instead')
const TurnCommit$json = {
  '1': 'TurnCommit',
  '2': [
    {'1': 'turn_index', '3': 1, '4': 1, '5': 5, '10': 'turnIndex'},
    {'1': 'player_id', '3': 2, '4': 1, '5': 9, '10': 'playerId'},
    {
      '1': 'throws',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.remote.DartThrow',
      '10': 'throws'
    },
    {'1': 'state_hash', '3': 4, '4': 1, '5': 9, '10': 'stateHash'},
    {'1': 'leg_index', '3': 5, '4': 1, '5': 5, '10': 'legIndex'},
  ],
};

/// Descriptor for `TurnCommit`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List turnCommitDescriptor = $convert.base64Decode(
    'CgpUdXJuQ29tbWl0Eh0KCnR1cm5faW5kZXgYASABKAVSCXR1cm5JbmRleBIbCglwbGF5ZXJfaW'
    'QYAiABKAlSCHBsYXllcklkEjsKBnRocm93cxgDIAMoCzIjLmFwcC5oZW5yaXgudHJlYmxlLnJl'
    'bW90ZS5EYXJ0VGhyb3dSBnRocm93cxIdCgpzdGF0ZV9oYXNoGAQgASgJUglzdGF0ZUhhc2gSGw'
    'oJbGVnX2luZGV4GAUgASgFUghsZWdJbmRleA==');

@$core.Deprecated('Use turnBroadcastDescriptor instead')
const TurnBroadcast$json = {
  '1': 'TurnBroadcast',
  '2': [
    {'1': 'turn_index', '3': 1, '4': 1, '5': 5, '10': 'turnIndex'},
    {'1': 'player_id', '3': 2, '4': 1, '5': 9, '10': 'playerId'},
    {
      '1': 'throws',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.remote.DartThrow',
      '10': 'throws'
    },
    {'1': 'state_hash', '3': 4, '4': 1, '5': 9, '10': 'stateHash'},
    {'1': 'leg_index', '3': 5, '4': 1, '5': 5, '10': 'legIndex'},
    {'1': 'timestamp_ms', '3': 6, '4': 1, '5': 3, '10': 'timestampMs'},
  ],
};

/// Descriptor for `TurnBroadcast`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List turnBroadcastDescriptor = $convert.base64Decode(
    'Cg1UdXJuQnJvYWRjYXN0Eh0KCnR1cm5faW5kZXgYASABKAVSCXR1cm5JbmRleBIbCglwbGF5ZX'
    'JfaWQYAiABKAlSCHBsYXllcklkEjsKBnRocm93cxgDIAMoCzIjLmFwcC5oZW5yaXgudHJlYmxl'
    'LnJlbW90ZS5EYXJ0VGhyb3dSBnRocm93cxIdCgpzdGF0ZV9oYXNoGAQgASgJUglzdGF0ZUhhc2'
    'gSGwoJbGVnX2luZGV4GAUgASgFUghsZWdJbmRleBIhCgx0aW1lc3RhbXBfbXMYBiABKANSC3Rp'
    'bWVzdGFtcE1z');

@$core.Deprecated('Use hostRecoverySnapshotDescriptor instead')
const HostRecoverySnapshot$json = {
  '1': 'HostRecoverySnapshot',
  '2': [
    {'1': 'turn_index', '3': 1, '4': 1, '5': 5, '10': 'turnIndex'},
    {'1': 'state_json', '3': 2, '4': 1, '5': 9, '10': 'stateJson'},
    {'1': 'state_hash', '3': 3, '4': 1, '5': 9, '10': 'stateHash'},
  ],
};

/// Descriptor for `HostRecoverySnapshot`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostRecoverySnapshotDescriptor = $convert.base64Decode(
    'ChRIb3N0UmVjb3ZlcnlTbmFwc2hvdBIdCgp0dXJuX2luZGV4GAEgASgFUgl0dXJuSW5kZXgSHQ'
    'oKc3RhdGVfanNvbhgCIAEoCVIJc3RhdGVKc29uEh0KCnN0YXRlX2hhc2gYAyABKAlSCXN0YXRl'
    'SGFzaA==');

@$core.Deprecated('Use playerMatchStatsDescriptor instead')
const PlayerMatchStats$json = {
  '1': 'PlayerMatchStats',
  '2': [
    {'1': 'player_id', '3': 1, '4': 1, '5': 9, '10': 'playerId'},
    {'1': 'average', '3': 2, '4': 1, '5': 2, '10': 'average'},
    {
      '1': 'first_nine_average',
      '3': 3,
      '4': 1,
      '5': 2,
      '10': 'firstNineAverage'
    },
    {
      '1': 'checkout_percentage',
      '3': 4,
      '4': 1,
      '5': 2,
      '10': 'checkoutPercentage'
    },
    {'1': 'plus_60', '3': 5, '4': 1, '5': 5, '10': 'plus60'},
    {'1': 'plus_80', '3': 6, '4': 1, '5': 5, '10': 'plus80'},
    {'1': 'plus_100', '3': 7, '4': 1, '5': 5, '10': 'plus100'},
    {'1': 'plus_140', '3': 8, '4': 1, '5': 5, '10': 'plus140'},
    {'1': 'plus_180', '3': 9, '4': 1, '5': 5, '10': 'plus180'},
    {'1': 'total_points', '3': 10, '4': 1, '5': 3, '10': 'totalPoints'},
    {'1': 'total_throws', '3': 11, '4': 1, '5': 5, '10': 'totalThrows'},
    {'1': 'stats_json', '3': 12, '4': 1, '5': 9, '10': 'statsJson'},
  ],
};

/// Descriptor for `PlayerMatchStats`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List playerMatchStatsDescriptor = $convert.base64Decode(
    'ChBQbGF5ZXJNYXRjaFN0YXRzEhsKCXBsYXllcl9pZBgBIAEoCVIIcGxheWVySWQSGAoHYXZlcm'
    'FnZRgCIAEoAlIHYXZlcmFnZRIsChJmaXJzdF9uaW5lX2F2ZXJhZ2UYAyABKAJSEGZpcnN0Tmlu'
    'ZUF2ZXJhZ2USLwoTY2hlY2tvdXRfcGVyY2VudGFnZRgEIAEoAlISY2hlY2tvdXRQZXJjZW50YW'
    'dlEhcKB3BsdXNfNjAYBSABKAVSBnBsdXM2MBIXCgdwbHVzXzgwGAYgASgFUgZwbHVzODASGQoI'
    'cGx1c18xMDAYByABKAVSB3BsdXMxMDASGQoIcGx1c18xNDAYCCABKAVSB3BsdXMxNDASGQoIcG'
    'x1c18xODAYCSABKAVSB3BsdXMxODASIQoMdG90YWxfcG9pbnRzGAogASgDUgt0b3RhbFBvaW50'
    'cxIhCgx0b3RhbF90aHJvd3MYCyABKAVSC3RvdGFsVGhyb3dzEh0KCnN0YXRzX2pzb24YDCABKA'
    'lSCXN0YXRzSnNvbg==');

@$core.Deprecated('Use finishMatchRequestDescriptor instead')
const FinishMatchRequest$json = {
  '1': 'FinishMatchRequest',
  '2': [
    {'1': 'winner_player_id', '3': 1, '4': 1, '5': 9, '10': 'winnerPlayerId'},
    {
      '1': 'player_stats',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.remote.PlayerMatchStats',
      '10': 'playerStats'
    },
    {
      '1': 'match_summary_json',
      '3': 3,
      '4': 1,
      '5': 9,
      '10': 'matchSummaryJson'
    },
  ],
};

/// Descriptor for `FinishMatchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List finishMatchRequestDescriptor = $convert.base64Decode(
    'ChJGaW5pc2hNYXRjaFJlcXVlc3QSKAoQd2lubmVyX3BsYXllcl9pZBgBIAEoCVIOd2lubmVyUG'
    'xheWVySWQSTQoMcGxheWVyX3N0YXRzGAIgAygLMiouYXBwLmhlbnJpeC50cmVibGUucmVtb3Rl'
    'LlBsYXllck1hdGNoU3RhdHNSC3BsYXllclN0YXRzEiwKEm1hdGNoX3N1bW1hcnlfanNvbhgDIA'
    'EoCVIQbWF0Y2hTdW1tYXJ5SnNvbg==');

@$core.Deprecated('Use matchFinishedEventDescriptor instead')
const MatchFinishedEvent$json = {
  '1': 'MatchFinishedEvent',
  '2': [
    {'1': 'winner_player_id', '3': 1, '4': 1, '5': 9, '10': 'winnerPlayerId'},
    {
      '1': 'player_stats',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.remote.PlayerMatchStats',
      '10': 'playerStats'
    },
  ],
};

/// Descriptor for `MatchFinishedEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List matchFinishedEventDescriptor = $convert.base64Decode(
    'ChJNYXRjaEZpbmlzaGVkRXZlbnQSKAoQd2lubmVyX3BsYXllcl9pZBgBIAEoCVIOd2lubmVyUG'
    'xheWVySWQSTQoMcGxheWVyX3N0YXRzGAIgAygLMiouYXBwLmhlbnJpeC50cmVibGUucmVtb3Rl'
    'LlBsYXllck1hdGNoU3RhdHNSC3BsYXllclN0YXRz');

@$core.Deprecated('Use replayTurnsResponseDescriptor instead')
const ReplayTurnsResponse$json = {
  '1': 'ReplayTurnsResponse',
  '2': [
    {
      '1': 'config',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.GameConfig',
      '10': 'config'
    },
    {
      '1': 'turns',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.remote.TurnBroadcast',
      '10': 'turns'
    },
    {'1': 'player_ids', '3': 3, '4': 3, '5': 9, '10': 'playerIds'},
  ],
};

/// Descriptor for `ReplayTurnsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List replayTurnsResponseDescriptor = $convert.base64Decode(
    'ChNSZXBsYXlUdXJuc1Jlc3BvbnNlEjwKBmNvbmZpZxgBIAEoCzIkLmFwcC5oZW5yaXgudHJlYm'
    'xlLnJlbW90ZS5HYW1lQ29uZmlnUgZjb25maWcSPQoFdHVybnMYAiADKAsyJy5hcHAuaGVucml4'
    'LnRyZWJsZS5yZW1vdGUuVHVybkJyb2FkY2FzdFIFdHVybnMSHQoKcGxheWVyX2lkcxgDIAMoCV'
    'IJcGxheWVySWRz');

@$core.Deprecated('Use webRtcSignalDescriptor instead')
const WebRtcSignal$json = {
  '1': 'WebRtcSignal',
  '2': [
    {'1': 'from_player_id', '3': 1, '4': 1, '5': 9, '10': 'fromPlayerId'},
    {'1': 'to_player_id', '3': 2, '4': 1, '5': 9, '10': 'toPlayerId'},
    {'1': 'sdp_offer', '3': 3, '4': 1, '5': 9, '9': 0, '10': 'sdpOffer'},
    {'1': 'sdp_answer', '3': 4, '4': 1, '5': 9, '9': 0, '10': 'sdpAnswer'},
    {
      '1': 'ice_candidate',
      '3': 5,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'iceCandidate'
    },
  ],
  '8': [
    {'1': 'signal'},
  ],
};

/// Descriptor for `WebRtcSignal`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List webRtcSignalDescriptor = $convert.base64Decode(
    'CgxXZWJSdGNTaWduYWwSJAoOZnJvbV9wbGF5ZXJfaWQYASABKAlSDGZyb21QbGF5ZXJJZBIgCg'
    'x0b19wbGF5ZXJfaWQYAiABKAlSCnRvUGxheWVySWQSHQoJc2RwX29mZmVyGAMgASgJSABSCHNk'
    'cE9mZmVyEh8KCnNkcF9hbnN3ZXIYBCABKAlIAFIJc2RwQW5zd2VyEiUKDWljZV9jYW5kaWRhdG'
    'UYBSABKAlIAFIMaWNlQ2FuZGlkYXRlQggKBnNpZ25hbA==');

@$core.Deprecated('Use hitZoomDataDescriptor instead')
const HitZoomData$json = {
  '1': 'HitZoomData',
  '2': [
    {'1': 'sector', '3': 1, '4': 1, '5': 5, '10': 'sector'},
    {'1': 'slot_index', '3': 2, '4': 1, '5': 5, '10': 'slotIndex'},
    {'1': 'image_jpeg', '3': 3, '4': 1, '5': 12, '10': 'imageJpeg'},
  ],
};

/// Descriptor for `HitZoomData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hitZoomDataDescriptor = $convert.base64Decode(
    'CgtIaXRab29tRGF0YRIWCgZzZWN0b3IYASABKAVSBnNlY3RvchIdCgpzbG90X2luZGV4GAIgAS'
    'gFUglzbG90SW5kZXgSHQoKaW1hZ2VfanBlZxgDIAEoDFIJaW1hZ2VKcGVn');

@$core.Deprecated('Use clientMatchEventDescriptor instead')
const ClientMatchEvent$json = {
  '1': 'ClientMatchEvent',
  '2': [
    {'1': 'match_id', '3': 1, '4': 1, '5': 9, '10': 'matchId'},
    {'1': 'join_token', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'joinToken'},
    {
      '1': 'stage_throw',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.DartThrow',
      '9': 0,
      '10': 'stageThrow'
    },
    {'1': 'clear_slot', '3': 4, '4': 1, '5': 5, '9': 0, '10': 'clearSlot'},
    {
      '1': 'commit_turn',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.TurnCommit',
      '9': 0,
      '10': 'commitTurn'
    },
    {
      '1': 'recovery_snapshot',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.HostRecoverySnapshot',
      '9': 0,
      '10': 'recoverySnapshot'
    },
    {
      '1': 'finish_match',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.FinishMatchRequest',
      '9': 0,
      '10': 'finishMatch'
    },
    {
      '1': 'webrtc_signal',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.WebRtcSignal',
      '9': 0,
      '10': 'webrtcSignal'
    },
    {
      '1': 'hit_zoom',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.HitZoomData',
      '9': 0,
      '10': 'hitZoom'
    },
    {
      '1': 'ping_timestamp_ms',
      '3': 10,
      '4': 1,
      '5': 3,
      '9': 0,
      '10': 'pingTimestampMs'
    },
  ],
  '8': [
    {'1': 'event'},
  ],
};

/// Descriptor for `ClientMatchEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clientMatchEventDescriptor = $convert.base64Decode(
    'ChBDbGllbnRNYXRjaEV2ZW50EhkKCG1hdGNoX2lkGAEgASgJUgdtYXRjaElkEh8KCmpvaW5fdG'
    '9rZW4YAiABKAlIAFIJam9pblRva2VuEkYKC3N0YWdlX3Rocm93GAMgASgLMiMuYXBwLmhlbnJp'
    'eC50cmVibGUucmVtb3RlLkRhcnRUaHJvd0gAUgpzdGFnZVRocm93Eh8KCmNsZWFyX3Nsb3QYBC'
    'ABKAVIAFIJY2xlYXJTbG90EkcKC2NvbW1pdF90dXJuGAUgASgLMiQuYXBwLmhlbnJpeC50cmVi'
    'bGUucmVtb3RlLlR1cm5Db21taXRIAFIKY29tbWl0VHVybhJdChFyZWNvdmVyeV9zbmFwc2hvdB'
    'gGIAEoCzIuLmFwcC5oZW5yaXgudHJlYmxlLnJlbW90ZS5Ib3N0UmVjb3ZlcnlTbmFwc2hvdEgA'
    'UhByZWNvdmVyeVNuYXBzaG90ElEKDGZpbmlzaF9tYXRjaBgHIAEoCzIsLmFwcC5oZW5yaXgudH'
    'JlYmxlLnJlbW90ZS5GaW5pc2hNYXRjaFJlcXVlc3RIAFILZmluaXNoTWF0Y2gSTQoNd2VicnRj'
    'X3NpZ25hbBgIIAEoCzImLmFwcC5oZW5yaXgudHJlYmxlLnJlbW90ZS5XZWJSdGNTaWduYWxIAF'
    'IMd2VicnRjU2lnbmFsEkIKCGhpdF96b29tGAkgASgLMiUuYXBwLmhlbnJpeC50cmVibGUucmVt'
    'b3RlLkhpdFpvb21EYXRhSABSB2hpdFpvb20SLAoRcGluZ190aW1lc3RhbXBfbXMYCiABKANIAF'
    'IPcGluZ1RpbWVzdGFtcE1zQgcKBWV2ZW50');

@$core.Deprecated('Use serverMatchEventDescriptor instead')
const ServerMatchEvent$json = {
  '1': 'ServerMatchEvent',
  '2': [
    {
      '1': 'replay_turns',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.ReplayTurnsResponse',
      '9': 0,
      '10': 'replayTurns'
    },
    {
      '1': 'throw_staged',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.DartThrow',
      '9': 0,
      '10': 'throwStaged'
    },
    {'1': 'slot_cleared', '3': 3, '4': 1, '5': 5, '9': 0, '10': 'slotCleared'},
    {
      '1': 'turn_committed',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.TurnBroadcast',
      '9': 0,
      '10': 'turnCommitted'
    },
    {
      '1': 'recovery_snapshot',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.HostRecoverySnapshot',
      '9': 0,
      '10': 'recoverySnapshot'
    },
    {
      '1': 'match_finished',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.MatchFinishedEvent',
      '9': 0,
      '10': 'matchFinished'
    },
    {
      '1': 'webrtc_signal',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.WebRtcSignal',
      '9': 0,
      '10': 'webrtcSignal'
    },
    {
      '1': 'hit_zoom',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.HitZoomData',
      '9': 0,
      '10': 'hitZoom'
    },
    {
      '1': 'player_disconnected',
      '3': 9,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'playerDisconnected'
    },
    {
      '1': 'player_reconnected',
      '3': 10,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'playerReconnected'
    },
    {
      '1': 'pong_timestamp_ms',
      '3': 11,
      '4': 1,
      '5': 3,
      '9': 0,
      '10': 'pongTimestampMs'
    },
    {
      '1': 'error_message',
      '3': 12,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'errorMessage'
    },
  ],
  '8': [
    {'1': 'event'},
  ],
};

/// Descriptor for `ServerMatchEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverMatchEventDescriptor = $convert.base64Decode(
    'ChBTZXJ2ZXJNYXRjaEV2ZW50ElIKDHJlcGxheV90dXJucxgBIAEoCzItLmFwcC5oZW5yaXgudH'
    'JlYmxlLnJlbW90ZS5SZXBsYXlUdXJuc1Jlc3BvbnNlSABSC3JlcGxheVR1cm5zEkgKDHRocm93'
    'X3N0YWdlZBgCIAEoCzIjLmFwcC5oZW5yaXgudHJlYmxlLnJlbW90ZS5EYXJ0VGhyb3dIAFILdG'
    'hyb3dTdGFnZWQSIwoMc2xvdF9jbGVhcmVkGAMgASgFSABSC3Nsb3RDbGVhcmVkElAKDnR1cm5f'
    'Y29tbWl0dGVkGAQgASgLMicuYXBwLmhlbnJpeC50cmVibGUucmVtb3RlLlR1cm5Ccm9hZGNhc3'
    'RIAFINdHVybkNvbW1pdHRlZBJdChFyZWNvdmVyeV9zbmFwc2hvdBgFIAEoCzIuLmFwcC5oZW5y'
    'aXgudHJlYmxlLnJlbW90ZS5Ib3N0UmVjb3ZlcnlTbmFwc2hvdEgAUhByZWNvdmVyeVNuYXBzaG'
    '90ElUKDm1hdGNoX2ZpbmlzaGVkGAYgASgLMiwuYXBwLmhlbnJpeC50cmVibGUucmVtb3RlLk1h'
    'dGNoRmluaXNoZWRFdmVudEgAUg1tYXRjaEZpbmlzaGVkEk0KDXdlYnJ0Y19zaWduYWwYByABKA'
    'syJi5hcHAuaGVucml4LnRyZWJsZS5yZW1vdGUuV2ViUnRjU2lnbmFsSABSDHdlYnJ0Y1NpZ25h'
    'bBJCCghoaXRfem9vbRgIIAEoCzIlLmFwcC5oZW5yaXgudHJlYmxlLnJlbW90ZS5IaXRab29tRG'
    'F0YUgAUgdoaXRab29tEjEKE3BsYXllcl9kaXNjb25uZWN0ZWQYCSABKAlIAFIScGxheWVyRGlz'
    'Y29ubmVjdGVkEi8KEnBsYXllcl9yZWNvbm5lY3RlZBgKIAEoCUgAUhFwbGF5ZXJSZWNvbm5lY3'
    'RlZBIsChFwb25nX3RpbWVzdGFtcF9tcxgLIAEoA0gAUg9wb25nVGltZXN0YW1wTXMSJQoNZXJy'
    'b3JfbWVzc2FnZRgMIAEoCUgAUgxlcnJvck1lc3NhZ2VCBwoFZXZlbnQ=');
