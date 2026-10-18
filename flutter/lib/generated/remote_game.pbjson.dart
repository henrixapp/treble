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

@$core.Deprecated('Use gameTypeDescriptor instead')
const GameType$json = {
  '1': 'GameType',
  '2': [
    {'1': 'GAME_TYPE_X01', '2': 0},
    {'1': 'GAME_TYPE_CRICKET', '2': 1},
  ],
};

/// Descriptor for `GameType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List gameTypeDescriptor = $convert.base64Decode(
    'CghHYW1lVHlwZRIRCg1HQU1FX1RZUEVfWDAxEAASFQoRR0FNRV9UWVBFX0NSSUNLRVQQAQ==');

@$core.Deprecated('Use inOutRuleDescriptor instead')
const InOutRule$json = {
  '1': 'InOutRule',
  '2': [
    {'1': 'SINGLE', '2': 0},
    {'1': 'DOUBLE', '2': 1},
    {'1': 'MASTER', '2': 2},
  ],
};

/// Descriptor for `InOutRule`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List inOutRuleDescriptor = $convert.base64Decode(
    'CglJbk91dFJ1bGUSCgoGU0lOR0xFEAASCgoGRE9VQkxFEAESCgoGTUFTVEVSEAI=');

@$core.Deprecated('Use startPlayerRuleDescriptor instead')
const StartPlayerRule$json = {
  '1': 'StartPlayerRule',
  '2': [
    {'1': 'RANDOM', '2': 0},
    {'1': 'LOSER_STARTS', '2': 1},
    {'1': 'FIXED_ORDER', '2': 2},
  ],
};

/// Descriptor for `StartPlayerRule`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List startPlayerRuleDescriptor = $convert.base64Decode(
    'Cg9TdGFydFBsYXllclJ1bGUSCgoGUkFORE9NEAASEAoMTE9TRVJfU1RBUlRTEAESDwoLRklYRU'
    'RfT1JERVIQAg==');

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
    'ChVGZWRlcmF0ZWRMb2dpblJlcXVlc3QSVAoIcHJvdmlkZXIYASABKA4yOC5hcHAuaGVucml4Lm'
    'RhcnRvbi5yZW1vdGUuRmVkZXJhdGVkTG9naW5SZXF1ZXN0LlByb3ZpZGVyUghwcm92aWRlchIZ'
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
    '5hcHAuaGVucml4LmRhcnRvbi5yZW1vdGUuUGxheWVyUHJvZmlsZVIHcHJvZmlsZQ==');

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

@$core.Deprecated('Use x01ConfigDescriptor instead')
const X01Config$json = {
  '1': 'X01Config',
  '2': [
    {'1': 'starting_score', '3': 1, '4': 1, '5': 5, '10': 'startingScore'},
    {
      '1': 'in_rule',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.app.henrix.treble.remote.InOutRule',
      '10': 'inRule'
    },
    {
      '1': 'out_rule',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.app.henrix.treble.remote.InOutRule',
      '10': 'outRule'
    },
    {'1': 'legs_to_win', '3': 4, '4': 1, '5': 5, '10': 'legsToWin'},
    {'1': 'sets_to_win', '3': 5, '4': 1, '5': 5, '10': 'setsToWin'},
  ],
};

/// Descriptor for `X01Config`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List x01ConfigDescriptor = $convert.base64Decode(
    'CglYMDFDb25maWcSJQoOc3RhcnRpbmdfc2NvcmUYASABKAVSDXN0YXJ0aW5nU2NvcmUSPAoHaW'
    '5fcnVsZRgCIAEoDjIjLmFwcC5oZW5yaXguZGFydG9uLnJlbW90ZS5Jbk91dFJ1bGVSBmluUnVs'
    'ZRI+CghvdXRfcnVsZRgDIAEoDjIjLmFwcC5oZW5yaXguZGFydG9uLnJlbW90ZS5Jbk91dFJ1bG'
    'VSB291dFJ1bGUSHgoLbGVnc190b193aW4YBCABKAVSCWxlZ3NUb1dpbhIeCgtzZXRzX3RvX3dp'
    'bhgFIAEoBVIJc2V0c1RvV2lu');

@$core.Deprecated('Use cricketConfigDescriptor instead')
const CricketConfig$json = {
  '1': 'CricketConfig',
  '2': [
    {'1': 'targets', '3': 1, '4': 3, '5': 5, '10': 'targets'},
    {'1': 'needed_to_open', '3': 2, '4': 1, '5': 5, '10': 'neededToOpen'},
    {
      '1': 'start_player',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.app.henrix.treble.remote.StartPlayerRule',
      '10': 'startPlayer'
    },
    {'1': 'legs_to_win', '3': 4, '4': 1, '5': 5, '10': 'legsToWin'},
  ],
};

/// Descriptor for `CricketConfig`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cricketConfigDescriptor = $convert.base64Decode(
    'Cg1Dcmlja2V0Q29uZmlnEhgKB3RhcmdldHMYASADKAVSB3RhcmdldHMSJAoObmVlZGVkX3RvX2'
    '9wZW4YAiABKAVSDG5lZWRlZFRvT3BlbhJMCgxzdGFydF9wbGF5ZXIYAyABKA4yKS5hcHAuaGVu'
    'cml4LmRhcnRvbi5yZW1vdGUuU3RhcnRQbGF5ZXJSdWxlUgtzdGFydFBsYXllchIeCgtsZWdzX3'
    'RvX3dpbhgEIAEoBVIJbGVnc1RvV2lu');

@$core.Deprecated('Use gameConfigDescriptor instead')
const GameConfig$json = {
  '1': 'GameConfig',
  '2': [
    {
      '1': 'game_type',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.app.henrix.treble.remote.GameType',
      '10': 'gameType'
    },
    {
      '1': 'x01',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.X01Config',
      '9': 0,
      '10': 'x01'
    },
    {
      '1': 'cricket',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.CricketConfig',
      '9': 0,
      '10': 'cricket'
    },
  ],
  '8': [
    {'1': 'config'},
  ],
};

/// Descriptor for `GameConfig`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gameConfigDescriptor = $convert.base64Decode(
    'CgpHYW1lQ29uZmlnEj8KCWdhbWVfdHlwZRgBIAEoDjIiLmFwcC5oZW5yaXguZGFydG9uLnJlbW'
    '90ZS5HYW1lVHlwZVIIZ2FtZVR5cGUSNwoDeDAxGAIgASgLMiMuYXBwLmhlbnJpeC5kYXJ0b24u'
    'cmVtb3RlLlgwMUNvbmZpZ0gAUgN4MDESQwoHY3JpY2tldBgDIAEoCzInLmFwcC5oZW5yaXguZG'
    'FydG9uLnJlbW90ZS5Dcmlja2V0Q29uZmlnSABSB2NyaWNrZXRCCAoGY29uZmln');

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
    'ChJDcmVhdGVMb2JieVJlcXVlc3QSPAoGY29uZmlnGAEgASgLMiQuYXBwLmhlbnJpeC5kYXJ0b2'
    '4ucmVtb3RlLkdhbWVDb25maWdSBmNvbmZpZw==');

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
    'ABKAsyJC5hcHAuaGVucml4LmRhcnRvbi5yZW1vdGUuR2FtZUNvbmZpZ1IGY29uZmlnEk4KDHBh'
    'cnRpY2lwYW50cxgDIAMoCzIqLmFwcC5oZW5yaXguZGFydG9uLnJlbW90ZS5Mb2JieVBhcnRpY2'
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
  ],
};

/// Descriptor for `DartThrow`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dartThrowDescriptor = $convert.base64Decode(
    'CglEYXJ0VGhyb3cSHQoKc2xvdF9pbmRleBgBIAEoBVIJc2xvdEluZGV4EhYKBnNlY3RvchgCIA'
    'EoBVIGc2VjdG9yEh4KCm11bHRpcGxpZXIYAyABKAVSCm11bHRpcGxpZXISFwoHY29vcmRfeBgE'
    'IAEoAVIGY29vcmRYEhcKB2Nvb3JkX3kYBSABKAFSBmNvb3JkWQ==');

@$core.Deprecated('Use playerScoreStateDescriptor instead')
const PlayerScoreState$json = {
  '1': 'PlayerScoreState',
  '2': [
    {'1': 'player_id', '3': 1, '4': 1, '5': 9, '10': 'playerId'},
    {'1': 'current_score', '3': 2, '4': 1, '5': 5, '10': 'currentScore'},
    {'1': 'legs_won', '3': 3, '4': 1, '5': 5, '10': 'legsWon'},
    {'1': 'sets_won', '3': 4, '4': 1, '5': 5, '10': 'setsWon'},
    {
      '1': 'cricket_hits',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.remote.PlayerScoreState.CricketHitsEntry',
      '10': 'cricketHits'
    },
    {
      '1': 'current_turn_throws',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.remote.DartThrow',
      '10': 'currentTurnThrows'
    },
    {'1': 'is_turn', '3': 7, '4': 1, '5': 8, '10': 'isTurn'},
    {'1': 'display_name', '3': 8, '4': 1, '5': 9, '10': 'displayName'},
    {'1': 'average', '3': 9, '4': 1, '5': 2, '10': 'average'},
    {
      '1': 'first_nine_average',
      '3': 10,
      '4': 1,
      '5': 2,
      '10': 'firstNineAverage'
    },
    {
      '1': 'checkout_percentage',
      '3': 11,
      '4': 1,
      '5': 2,
      '10': 'checkoutPercentage'
    },
    {'1': 'plus_60', '3': 12, '4': 1, '5': 5, '10': 'plus60'},
    {'1': 'plus_80', '3': 13, '4': 1, '5': 5, '10': 'plus80'},
    {'1': 'plus_100', '3': 14, '4': 1, '5': 5, '10': 'plus100'},
    {'1': 'plus_140', '3': 15, '4': 1, '5': 5, '10': 'plus140'},
    {'1': 'plus_180', '3': 16, '4': 1, '5': 5, '10': 'plus180'},
    {
      '1': 'match_throws',
      '3': 17,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.remote.DartThrow',
      '10': 'matchThrows'
    },
  ],
  '3': [PlayerScoreState_CricketHitsEntry$json],
};

@$core.Deprecated('Use playerScoreStateDescriptor instead')
const PlayerScoreState_CricketHitsEntry$json = {
  '1': 'CricketHitsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 5, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 5, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `PlayerScoreState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List playerScoreStateDescriptor = $convert.base64Decode(
    'ChBQbGF5ZXJTY29yZVN0YXRlEhsKCXBsYXllcl9pZBgBIAEoCVIIcGxheWVySWQSIwoNY3Vycm'
    'VudF9zY29yZRgCIAEoBVIMY3VycmVudFNjb3JlEhkKCGxlZ3Nfd29uGAMgASgFUgdsZWdzV29u'
    'EhkKCHNldHNfd29uGAQgASgFUgdzZXRzV29uEl4KDGNyaWNrZXRfaGl0cxgFIAMoCzI7LmFwcC'
    '5oZW5yaXguZGFydG9uLnJlbW90ZS5QbGF5ZXJTY29yZVN0YXRlLkNyaWNrZXRIaXRzRW50cnlS'
    'C2NyaWNrZXRIaXRzElMKE2N1cnJlbnRfdHVybl90aHJvd3MYBiADKAsyIy5hcHAuaGVucml4Lm'
    'RhcnRvbi5yZW1vdGUuRGFydFRocm93UhFjdXJyZW50VHVyblRocm93cxIXCgdpc190dXJuGAcg'
    'ASgIUgZpc1R1cm4SIQoMZGlzcGxheV9uYW1lGAggASgJUgtkaXNwbGF5TmFtZRIYCgdhdmVyYW'
    'dlGAkgASgCUgdhdmVyYWdlEiwKEmZpcnN0X25pbmVfYXZlcmFnZRgKIAEoAlIQZmlyc3ROaW5l'
    'QXZlcmFnZRIvChNjaGVja291dF9wZXJjZW50YWdlGAsgASgCUhJjaGVja291dFBlcmNlbnRhZ2'
    'USFwoHcGx1c182MBgMIAEoBVIGcGx1czYwEhcKB3BsdXNfODAYDSABKAVSBnBsdXM4MBIZCghw'
    'bHVzXzEwMBgOIAEoBVIHcGx1czEwMBIZCghwbHVzXzE0MBgPIAEoBVIHcGx1czE0MBIZCghwbH'
    'VzXzE4MBgQIAEoBVIHcGx1czE4MBJGCgxtYXRjaF90aHJvd3MYESADKAsyIy5hcHAuaGVucml4'
    'LmRhcnRvbi5yZW1vdGUuRGFydFRocm93UgttYXRjaFRocm93cxo+ChBDcmlja2V0SGl0c0VudH'
    'J5EhAKA2tleRgBIAEoBVIDa2V5EhQKBXZhbHVlGAIgASgFUgV2YWx1ZToCOAE=');

@$core.Deprecated('Use matchSnapshotDescriptor instead')
const MatchSnapshot$json = {
  '1': 'MatchSnapshot',
  '2': [
    {'1': 'match_id', '3': 1, '4': 1, '5': 9, '10': 'matchId'},
    {'1': 'match_code', '3': 2, '4': 1, '5': 9, '10': 'matchCode'},
    {
      '1': 'config',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.GameConfig',
      '10': 'config'
    },
    {'1': 'active_player_id', '3': 4, '4': 1, '5': 9, '10': 'activePlayerId'},
    {
      '1': 'players',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.remote.PlayerScoreState',
      '10': 'players'
    },
    {'1': 'current_leg', '3': 6, '4': 1, '5': 5, '10': 'currentLeg'},
    {'1': 'current_set', '3': 7, '4': 1, '5': 5, '10': 'currentSet'},
    {'1': 'is_finished', '3': 8, '4': 1, '5': 8, '10': 'isFinished'},
    {'1': 'winner_player_id', '3': 9, '4': 1, '5': 9, '10': 'winnerPlayerId'},
  ],
};

/// Descriptor for `MatchSnapshot`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List matchSnapshotDescriptor = $convert.base64Decode(
    'Cg1NYXRjaFNuYXBzaG90EhkKCG1hdGNoX2lkGAEgASgJUgdtYXRjaElkEh0KCm1hdGNoX2NvZG'
    'UYAiABKAlSCW1hdGNoQ29kZRI8CgZjb25maWcYAyABKAsyJC5hcHAuaGVucml4LmRhcnRvbi5y'
    'ZW1vdGUuR2FtZUNvbmZpZ1IGY29uZmlnEigKEGFjdGl2ZV9wbGF5ZXJfaWQYBCABKAlSDmFjdG'
    'l2ZVBsYXllcklkEkQKB3BsYXllcnMYBSADKAsyKi5hcHAuaGVucml4LmRhcnRvbi5yZW1vdGUu'
    'UGxheWVyU2NvcmVTdGF0ZVIHcGxheWVycxIfCgtjdXJyZW50X2xlZxgGIAEoBVIKY3VycmVudE'
    'xlZxIfCgtjdXJyZW50X3NldBgHIAEoBVIKY3VycmVudFNldBIfCgtpc19maW5pc2hlZBgIIAEo'
    'CFIKaXNGaW5pc2hlZBIoChB3aW5uZXJfcGxheWVyX2lkGAkgASgJUg53aW5uZXJQbGF5ZXJJZA'
    '==');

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
    {'1': 'commit_turn', '3': 5, '4': 1, '5': 8, '9': 0, '10': 'commitTurn'},
    {
      '1': 'webrtc_signal',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.WebRtcSignal',
      '9': 0,
      '10': 'webrtcSignal'
    },
    {
      '1': 'hit_zoom',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.HitZoomData',
      '9': 0,
      '10': 'hitZoom'
    },
    {
      '1': 'ping_timestamp_ms',
      '3': 8,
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
    'eC5kYXJ0b24ucmVtb3RlLkRhcnRUaHJvd0gAUgpzdGFnZVRocm93Eh8KCmNsZWFyX3Nsb3QYBC'
    'ABKAVIAFIJY2xlYXJTbG90EiEKC2NvbW1pdF90dXJuGAUgASgISABSCmNvbW1pdFR1cm4STQoN'
    'd2VicnRjX3NpZ25hbBgGIAEoCzImLmFwcC5oZW5yaXguZGFydG9uLnJlbW90ZS5XZWJSdGNTaW'
    'duYWxIAFIMd2VicnRjU2lnbmFsEkIKCGhpdF96b29tGAcgASgLMiUuYXBwLmhlbnJpeC5kYXJ0'
    'b24ucmVtb3RlLkhpdFpvb21EYXRhSABSB2hpdFpvb20SLAoRcGluZ190aW1lc3RhbXBfbXMYCC'
    'ABKANIAFIPcGluZ1RpbWVzdGFtcE1zQgcKBWV2ZW50');

@$core.Deprecated('Use serverMatchEventDescriptor instead')
const ServerMatchEvent$json = {
  '1': 'ServerMatchEvent',
  '2': [
    {
      '1': 'snapshot',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.remote.MatchSnapshot',
      '9': 0,
      '10': 'snapshot'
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
      '6': '.app.henrix.treble.remote.MatchSnapshot',
      '9': 0,
      '10': 'turnCommitted'
    },
    {
      '1': 'bust_occurred',
      '3': 5,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'bustOccurred'
    },
    {'1': 'leg_won', '3': 6, '4': 1, '5': 9, '9': 0, '10': 'legWon'},
    {'1': 'match_won', '3': 7, '4': 1, '5': 9, '9': 0, '10': 'matchWon'},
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
      '1': 'player_disconnected',
      '3': 10,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'playerDisconnected'
    },
    {
      '1': 'player_reconnected',
      '3': 11,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'playerReconnected'
    },
    {
      '1': 'pong_timestamp_ms',
      '3': 12,
      '4': 1,
      '5': 3,
      '9': 0,
      '10': 'pongTimestampMs'
    },
    {
      '1': 'error_message',
      '3': 13,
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
    'ChBTZXJ2ZXJNYXRjaEV2ZW50EkUKCHNuYXBzaG90GAEgASgLMicuYXBwLmhlbnJpeC5kYXJ0b2'
    '4ucmVtb3RlLk1hdGNoU25hcHNob3RIAFIIc25hcHNob3QSSAoMdGhyb3dfc3RhZ2VkGAIgASgL'
    'MiMuYXBwLmhlbnJpeC5kYXJ0b24ucmVtb3RlLkRhcnRUaHJvd0gAUgt0aHJvd1N0YWdlZBIjCg'
    'xzbG90X2NsZWFyZWQYAyABKAVIAFILc2xvdENsZWFyZWQSUAoOdHVybl9jb21taXR0ZWQYBCAB'
    'KAsyJy5hcHAuaGVucml4LmRhcnRvbi5yZW1vdGUuTWF0Y2hTbmFwc2hvdEgAUg10dXJuQ29tbW'
    'l0dGVkEiUKDWJ1c3Rfb2NjdXJyZWQYBSABKAlIAFIMYnVzdE9jY3VycmVkEhkKB2xlZ193b24Y'
    'BiABKAlIAFIGbGVnV29uEh0KCW1hdGNoX3dvbhgHIAEoCUgAUghtYXRjaFdvbhJNCg13ZWJydG'
    'Nfc2lnbmFsGAggASgLMiYuYXBwLmhlbnJpeC5kYXJ0b24ucmVtb3RlLldlYlJ0Y1NpZ25hbEgA'
    'Ugx3ZWJydGNTaWduYWwSQgoIaGl0X3pvb20YCSABKAsyJS5hcHAuaGVucml4LmRhcnRvbi5yZW'
    '1vdGUuSGl0Wm9vbURhdGFIAFIHaGl0Wm9vbRIxChNwbGF5ZXJfZGlzY29ubmVjdGVkGAogASgJ'
    'SABSEnBsYXllckRpc2Nvbm5lY3RlZBIvChJwbGF5ZXJfcmVjb25uZWN0ZWQYCyABKAlIAFIRcG'
    'xheWVyUmVjb25uZWN0ZWQSLAoRcG9uZ190aW1lc3RhbXBfbXMYDCABKANIAFIPcG9uZ1RpbWVz'
    'dGFtcE1zEiUKDWVycm9yX21lc3NhZ2UYDSABKAlIAFIMZXJyb3JNZXNzYWdlQgcKBWV2ZW50');
